import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

class OrderItem {
  String productId;
  String productName;
  double price;
  String selectedColor;
  String selectedSize;
  int quantity;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.selectedColor,
    required this.selectedSize,
    required this.quantity,
  });

  double get totalPrice => price * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'selectedColor': selectedColor,
    'selectedSize': selectedSize,
    'quantity': quantity,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'],
    productName: json['productName'],
    price: (json['price'] as num).toDouble(),
    selectedColor: json['selectedColor'],
    selectedSize: json['selectedSize'],
    quantity: json['quantity'],
  );
}

class Order {
  String id;
  String userId;
  List<OrderItem> items;
  double totalAmount;
  String status;
  DateTime orderDate;
  String deliveryAddress;
  String phoneNumber;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    required this.deliveryAddress,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'items': items.map((e) => e.toJson()).toList(),
    'totalAmount': totalAmount,
    'status': status,
    'orderDate': orderDate.toIso8601String(),
    'deliveryAddress': deliveryAddress,
    'phoneNumber': phoneNumber,
  };

  factory Order.fromJson(Map<String, dynamic> json) {
    List<OrderItem> orderItems = [];
    if (json['items'] != null) {
      orderItems = (json['items'] as List)
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    DateTime orderDateTime;
    if (json['orderDate'] is firestore.Timestamp) {
      orderDateTime = (json['orderDate'] as firestore.Timestamp).toDate();
    } else if (json['orderDate'] is String) {
      orderDateTime = DateTime.parse(json['orderDate']);
    } else {
      orderDateTime = DateTime.now();
    }

    return Order(
      id: json['id'],
      userId: json['userId'],
      items: orderItems,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'],
      orderDate: orderDateTime,
      deliveryAddress: json['deliveryAddress'],
      phoneNumber: json['phoneNumber'],
    );
  }
}
