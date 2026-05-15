import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/bottom_nav_bar.dart';

class ProductListingScreen extends StatelessWidget {
  final String category;
  const ProductListingScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final products = category == 'All'
        ? productProvider.products
        : productProvider.getProductsByCategory(category);

    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (screenWidth > 900) {
      crossAxisCount = 4;
    } else if (screenWidth > 600)
      crossAxisCount = 3;

    return Scaffold(
      appBar: AppBar(
        title: Text('$category Collection'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF9F9F9),
      body: products.isEmpty
          ? const Center(child: Text('No products in this category'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductCard(product: products[index]);
              },
            ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }
}
