import 'product_model.dart';

class CartItem {
  String id;
  String productId;
  String name;
  double price;
  String imageUrl;
  String selectedColor;
  String selectedSize;
  int quantity;
  Product? product;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.selectedColor,
    required this.selectedSize,
    required this.quantity,
    this.product,
  });

  double get totalPrice => price * quantity;

  // for Firestore / SharedPreferences
  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'name': name,
    'price': price,
    'imageUrl': imageUrl,
    'selectedColor': selectedColor,
    'selectedSize': selectedSize,
    'quantity': quantity,
  };

  // Alias for cart_provider compatibility
  Map<String, dynamic> toMap() => toJson();

  factory CartItem.fromJson(Map<String, dynamic> json, {Product? product}) {
    return CartItem(
      id: json['id'],
      productId: json['productId'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'],
      selectedColor: json['selectedColor'],
      selectedSize: json['selectedSize'],
      quantity: json['quantity'],
      product: product,
    );
  }

  factory CartItem.fromMap(Map<String, dynamic> map, {Product? product}) {
    return CartItem.fromJson(map, product: product);
  }

  CartItem copyWith({int? quantity}) => CartItem(
    id: id,
    productId: productId,
    name: name,
    price: price,
    imageUrl: imageUrl,
    selectedColor: selectedColor,
    selectedSize: selectedSize,
    quantity: quantity ?? this.quantity,
    product: product,
  );
}
