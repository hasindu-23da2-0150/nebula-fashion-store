import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String phone;
  final String address;
  final String? profileImage;
  final DateTime? lastLogin;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.address,
    this.profileImage,
    this.lastLogin,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'address': address,
      'profileImage': profileImage,
      'lastLogin': lastLogin != null ? Timestamp.fromDate(lastLogin!) : null,
    };
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      profileImage: data['profileImage'],
      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate(),
    );
  }
}

class AuthProvider extends ChangeNotifier {
  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = true;

  // Real-time listener on the user's Firestore document.
  StreamSubscription<DocumentSnapshot>? _userDocSubscription;

  // Cart integration callbacks registered from main.dart.
  Future<void> Function(String userId)? _onUserLogin;
  Future<void> Function()? _onUserLogout;

  User? get user => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _init();
  }

  /// Register cart load/unload callbacks. Call once from main.dart after both
  /// providers are created, before runApp().
  void registerCartCallbacks({
    required Future<void> Function(String userId) onLogin,
    required Future<void> Function() onLogout,
  }) {
    _onUserLogin = onLogin;
    _onUserLogout = onLogout;
  }

  void _init() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      _firebaseUser = user;

      if (user != null) {
        await _setupUserAndListener(user);
        if (_onUserLogin != null) {
          await _onUserLogin!(user.uid);
        }
      } else {
        await _userDocSubscription?.cancel();
        _userDocSubscription = null;
        _userModel = null;
        if (_onUserLogout != null) {
          await _onUserLogout!();
        }
      }

      _isLoading = false;
      notifyListeners();
    });
  }

  // Creates the user document if missing, writes the current lastLogin timestamp, then opens a real-time Firestore listener.
  Future<void> _setupUserAndListener(User user) async {
    final uid = user.uid;
    final docRef = FirebaseFirestore.instance.collection('users').doc(uid);

    await _userDocSubscription?.cancel();
    _userDocSubscription = null;

    final doc = await docRef.get();
    if (!doc.exists) {
      final newUser = UserModel(
        uid: uid,
        email: user.email ?? '',
        name: user.displayName ?? user.email?.split('@').first ?? 'User',
        phone: '',
        address: '',
      );
      await docRef.set(newUser.toJson());
      await FirebaseFirestore.instance.collection('carts').doc(uid).set({
        'items': [],
      });
      _userModel = newUser;
      print('📝 Created missing user document for ${user.email}');
    }

    await docRef.update({'lastLogin': FieldValue.serverTimestamp()});

    _userDocSubscription = docRef.snapshots().listen(
      (snapshot) {
        if (!snapshot.exists) return;
        _userModel = UserModel.fromFirestore(snapshot);
        notifyListeners();
      },
      onError: (e) {
        if (e.toString().contains('permission-denied')) return;
        print('⚠️ User doc listener error: $e');
      },
    );
  }

  Future<String?> register(String email, String password, String name) async {
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      final userId = credential.user!.uid;

      final newUser = UserModel(
        uid: userId,
        email: email,
        name: name,
        phone: '',
        address: '',
      );
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .set(newUser.toJson());
      await FirebaseFirestore.instance.collection('carts').doc(userId).set({
        'items': [],
      });
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'This email is already registered. Please use a different email or log in.';
      }
      return e.message ?? 'Registration failed';
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('🔐 User login: ${DateTime.now()}');
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login failed';
    } catch (e) {
      return e.toString();
    }
  }

  /// Correct logout order (critical on web):
  ///   1. Cancel the user-doc listener.
  ///   2. Await cart teardown — closes cart stream before token is revoked.
  ///   3. Call FirebaseAuth.signOut() — revokes the token.
  ///   4. Clear local state and notify.
  Future<void> logout() async {
    print('👋 User logout: ${DateTime.now()}');
    await _userDocSubscription?.cancel();
    _userDocSubscription = null;
    if (_onUserLogout != null) {
      await _onUserLogout!();
    }
    await FirebaseAuth.instance.signOut();
    _userModel = null;
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<void> updateUserProfile({
    String? name,
    String? phone,
    String? address,
    String? profileImage,
  }) async {
    if (_firebaseUser == null) return;
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (address != null) data['address'] = address;
    if (profileImage != null) data['profileImage'] = profileImage;
    if (data.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_firebaseUser!.uid)
          .update(data);
    }
  }

  Future<String?> deleteProfilePicture() async {
    if (_firebaseUser == null) return 'No user logged in';
    final oldImageUrl = _userModel?.profileImage;
    if (oldImageUrl == null || oldImageUrl.isEmpty) return null;

    try {
      final ref = FirebaseStorage.instance.refFromURL(oldImageUrl);
      await ref.delete();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_firebaseUser!.uid)
          .update({'profileImage': null});
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Delete every image ever uploaded by this user
  Future<void> _deleteAllProfileImages(String uid) async {
    try {
      final folderRef = FirebaseStorage.instance.ref().child(
        'profile_images/$uid',
      );

      final ListResult result = await folderRef.listAll();

      if (result.items.isEmpty) {
        print('[AUTH] No profile images found for user $uid');
        return;
      }

      // Delete all files concurrently; individual failures are non-fatal.
      await Future.wait(
        result.items.map((ref) async {
          try {
            await ref.delete();
            print('[AUTH] Deleted image: ${ref.name}');
          } catch (e) {
            print('[AUTH] Could not delete image ${ref.name}: $e');
          }
        }),
      );

      print(
        '[AUTH] All ${result.items.length} profile image'
        '${result.items.length != 1 ? 's' : ''} deleted for user $uid',
      );
    } catch (e) {
      // listAll() failed — folder likely does not exist (user never uploaded
      // a picture). Not fatal; account deletion continues normally.
      print('[AUTH] Could not list profile images for user $uid: $e');
    }
  }

  /// Deletion sequence:
  ///   1. Cancel all Firestore listeners (user-doc + cart) — stops any
  ///      in-flight reads that could race with the coming deletes.
  ///   2. Delete ALL images in profile_images/{uid}/ using listAll() so
  ///      every past and present upload is removed, not just the current one.
  ///   3. Delete the cart document (carts/{uid}) — token still valid.
  ///   4. Delete the user profile document (users/{uid}) — token still valid.
  ///   5. Delete the Firebase Auth user record — token revoked HERE, must be last.
  ///   6. Clear local state.
  Future<String?> deleteAccount() async {
    if (_firebaseUser == null) return 'No user logged in';

    final uid = _firebaseUser!.uid;

    try {
      // Step 1: Cancel all listeners immediately.
      await _userDocSubscription?.cancel();
      _userDocSubscription = null;

      // Stop the cart stream listener via the registered callback.
      if (_onUserLogout != null) {
        await _onUserLogout!();
      }

      // Step 2: Delete ALL profile images ever uploaded (current + previous).
      await _deleteAllProfileImages(uid);

      // Step 3: Delete the cart document (token still valid).
      await FirebaseFirestore.instance.collection('carts').doc(uid).delete();
      print('[DELETE] Cart document deleted for user $uid');

      // Step 4: Delete the user profile document (token still valid).
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      print('[DELETE] User document deleted for user $uid');

      // Step 5: Delete the Firebase Auth user record (revokes token, must be last).
      await _firebaseUser!.delete();

      // Step 6: Clear local state.
      _firebaseUser = null;
      _userModel = null;
      notifyListeners();

      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'Please log out and log in again before deleting your account.';
      }
      return e.message ?? 'Failed to delete account';
    } catch (e) {
      return e.toString();
    }
  }
}
