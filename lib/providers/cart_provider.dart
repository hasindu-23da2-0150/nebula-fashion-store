import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item_model.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  String? _currentUserId;
  StreamSubscription? _cartSubscription;
  bool _isLoading = false;

  // Session Token
  Object _sessionToken = Object();

  List<CartItem> get items => _items;
  double get totalAmount =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);
  int get itemCount => _items.length;
  bool get isLoading => _isLoading;

  // Helpers
  Future<bool> _ensureUserId() async {
    if (_currentUserId != null) return true;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await loadCartForUser(user.uid);
      return _currentUserId != null;
    }
    return false;
  }

  // Server fetch with automatic local-cache fallback.
  Future<DocumentSnapshot<Map<String, dynamic>>> _fetchCartDoc(
    String userId,
  ) async {
    try {
      return await FirebaseFirestore.instance
          .collection('carts')
          .doc(userId)
          .get(const GetOptions(source: Source.server));
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('unavailable') || msg.contains('Failed to get')) {
        try {
          return await FirebaseFirestore.instance
              .collection('carts')
              .doc(userId)
              .get(const GetOptions(source: Source.cache));
        } catch (_) {
          rethrow;
        }
      }
      rethrow;
    }
  }

  // Public API
  Future<void> loadCartForUser(String userId) async {
    if (userId.isEmpty) return;

    // 1. Cancel previous stream before opening a new one.
    await _cartSubscription?.cancel();
    _cartSubscription = null;

    // 2. Rotate the session token — all previous closures are now stale.
    final myToken = Object();
    _sessionToken = myToken;

    print('🛒 Loading cart for user $userId');
    _isLoading = true;
    _currentUserId = userId;
    notifyListeners();

    // 3. One-time read (server → cache fallback) to populate UI right away.
    try {
      final doc = await _fetchCartDoc(userId);

      if (!identical(_sessionToken, myToken)) return; // newer session started

      if (doc.exists) {
        final data = doc.data()!;
        final itemsList = data['items'] as List? ?? [];
        _items = itemsList.map((e) => CartItem.fromMap(e)).toList();
        print(
          '📦 Cart loaded: ${_items.length} '
          'item${_items.length != 1 ? 's' : ''} for user $userId',
        );
      } else {
        _items = [];
        await FirebaseFirestore.instance.collection('carts').doc(userId).set({
          'items': [],
        });
        print('📦 Cart loaded: 0 items for user $userId');
      }
    } catch (e) {
      if (!identical(_sessionToken, myToken)) return;
      print('❌ Error reading cart for user $userId: $e');
    } finally {
      if (identical(_sessionToken, myToken)) {
        _isLoading = false;
        notifyListeners();
      }
    }

    // 4. Real-time listener — myToken is captured by value, never mutated.
    _cartSubscription = FirebaseFirestore.instance
        .collection('carts')
        .doc(userId)
        .snapshots()
        .listen(
          (doc) {
            if (!identical(_sessionToken, myToken)) return;
            if (doc.exists) {
              final data = doc.data()!;
              final itemsList = data['items'] as List? ?? [];
              _items = itemsList.map((e) => CartItem.fromMap(e)).toList();
            } else {
              _items = [];
              FirebaseFirestore.instance.collection('carts').doc(userId).set({
                'items': [],
              });
            }
            notifyListeners();
          },
          onError: (e) {
            // Stale session → always silent (permission-denied, unavailable, etc.)
            if (!identical(_sessionToken, myToken)) return;
            print('⚠️ Cart listener error: $e');
          },
        );
  }

  Future<void> _saveCart() async {
    if (_currentUserId == null) return;
    final cartData = {
      'items': _items.map((item) => item.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await FirebaseFirestore.instance
        .collection('carts')
        .doc(_currentUserId)
        .set(cartData, SetOptions(merge: true));
    print('💾 Cart saved: ${_items.length} items for user $_currentUserId');
  }

  void addItem(CartItem item) async {
    if (!await _ensureUserId()) {
      print('❌ Cannot add item: no user logged in');
      return;
    }
    final newItem = item.id.isEmpty
        ? CartItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            productId: item.productId,
            name: item.name,
            price: item.price,
            imageUrl: item.imageUrl,
            selectedColor: item.selectedColor,
            selectedSize: item.selectedSize,
            quantity: item.quantity,
            product: item.product,
          )
        : item;

    final existingIndex = _items.indexWhere(
      (i) =>
          i.productId == newItem.productId &&
          i.selectedColor == newItem.selectedColor &&
          i.selectedSize == newItem.selectedSize,
    );
    if (existingIndex != -1) {
      _items[existingIndex].quantity += newItem.quantity;
    } else {
      _items.add(newItem);
    }
    await _saveCart();
    notifyListeners();
  }

  void removeItem(int index) async {
    if (_currentUserId == null) return;
    _items.removeAt(index);
    await _saveCart();
    notifyListeners();
  }

  void updateQuantity(int index, int newQuantity) async {
    if (_currentUserId == null) return;
    if (newQuantity <= 0) {
      removeItem(index);
    } else {
      _items[index].quantity = newQuantity;
      await _saveCart();
      notifyListeners();
    }
  }

  void clearCart() async {
    if (_currentUserId == null) return;
    _items.clear();
    await _saveCart();
    notifyListeners();
  }

  // Tears down the Firestore stream and wipes local state.
  Future<void> onLogout() async {
    _sessionToken = Object(); // stale-marks all in-flight closures immediately
    await _cartSubscription?.cancel();
    _cartSubscription = null;
    _items.clear();
    _currentUserId = null;
    notifyListeners();
  }
}
