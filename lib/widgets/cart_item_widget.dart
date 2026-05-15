import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CartItemWidget extends StatelessWidget {
  final int index;
  const CartItemWidget({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final item = context.watch<CartProvider>().items[index];
    return Card(
      margin: const EdgeInsets.all(8),
      child: Row(
        children: [
          Image.network(
            item.imageUrl,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name),
                  Text(
                    'Color: ${item.selectedColor}, Size: ${item.selectedSize}',
                  ),
                  Text(
                    '\$${item.price}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => context
                            .read<CartProvider>()
                            .updateQuantity(index, item.quantity - 1),
                      ),
                      Text(item.quantity.toString()),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => context
                            .read<CartProvider>()
                            .updateQuantity(index, item.quantity + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => context.read<CartProvider>().removeItem(index),
          ),
        ],
      ),
    );
  }
}
