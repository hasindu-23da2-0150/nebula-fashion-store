import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOrders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _orders = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await firestore.FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: user.uid)
          .orderBy('orderDate', descending: true)
          .get();

      print('📦 Fetched ${snapshot.docs.length} orders for user ${user.uid}');

      _orders = snapshot.docs
          .map((doc) {
            try {
              return Order.fromJson(doc.data());
            } catch (e) {
              print('Error parsing order ${doc.id}: $e');
              return null;
            }
          })
          .whereType<Order>()
          .toList();
    } catch (e) {
      _errorMessage = 'Failed to load orders: $e';
      print('Error fetching orders: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> placeOrder({
    required List<CartItem> items,
    required double totalAmount,
    required String deliveryAddress,
    required String phone,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('❌ No user logged in');
      return false;
    }

    if (items.isEmpty) {
      print('❌ Cart is empty');
      return false;
    }

    try {
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();

      final List<Map<String, dynamic>> orderItems = items.map((cartItem) {
        return {
          'productId': cartItem.productId,
          'productName': cartItem.name,
          'price': cartItem.price,
          'selectedColor': cartItem.selectedColor,
          'selectedSize': cartItem.selectedSize,
          'quantity': cartItem.quantity,
        };
      }).toList();

      final Map<String, dynamic> orderData = {
        'id': orderId,
        'userId': user.uid,
        'items': orderItems,
        'totalAmount': totalAmount,
        'deliveryAddress': deliveryAddress,
        'phoneNumber': phone,
        'status': 'Pending',
        'orderDate': firestore.Timestamp.now(),
      };

      await firestore.FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .set(orderData);

      await fetchOrders();
      return true;
    } catch (e) {
      print('❌ Error placing order: $e');
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await firestore.FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': newStatus});
      await fetchOrders();
    } catch (e) {
      print('Error updating order status: $e');
      _errorMessage = e.toString();
    }
  }
}
