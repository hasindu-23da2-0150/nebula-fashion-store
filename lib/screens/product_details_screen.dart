import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../providers/cart_provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedColorIndex = 0;
  String _selectedSize = '';
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final currentColor = product.colors.isNotEmpty
        ? product.colors[_selectedColorIndex]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: const Color(0xFFFF6B6B),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - kToolbarHeight,
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildImageSection(currentColor),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: _buildDetailsSection(product, currentColor),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _buildImageSection(currentColor),
                        const SizedBox(height: 24),
                        _buildDetailsSection(product, currentColor),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageSection(ColorVariant? currentColor) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: currentColor != null && currentColor.imageUrls.isNotEmpty
            ? CarouselSlider(
                options: CarouselOptions(
                  height: 600,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: false,
                  autoPlay: true,
                ),
                items: currentColor.imageUrls.map((url) {
                  return Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(url),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                }).toList(),
              )
            : const Center(child: Icon(Icons.image, size: 100)),
      ),
    );
  }

  Widget _buildDetailsSection(Product product, ColorVariant? currentColor) {
    final bool isInStock = product.inStock;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              product.name,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Rating row
            Row(
              children: [
                RatingBar.builder(
                  initialRating: product.rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemSize: 20,
                  ignoreGestures: true,
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.amber),
                  onRatingUpdate: (_) {},
                ),
                const SizedBox(width: 8),
                Text(
                  '(${product.reviews} reviews)',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF6B6B),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.description,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            if (product.colors.isNotEmpty) ...[
              const Text(
                'Select Color:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: product.colors.asMap().entries.map((entry) {
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _selectedColorIndex = entry.key),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Color(
                            int.parse(
                                  entry.value.hex.substring(1, 7),
                                  radix: 16,
                                ) +
                                0xFF000000,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColorIndex == entry.key
                                ? const Color(0xFFFF6B6B)
                                : Colors.grey,
                            width: 3,
                          ),
                        ),
                        child: _selectedColorIndex == entry.key
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
            if (product.sizes.isNotEmpty) ...[
              const Text(
                'Select Size:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: product.sizes.map((size) {
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: FilterChip(
                      label: Text(size),
                      selected: _selectedSize == size,
                      onSelected: (selected) =>
                          setState(() => _selectedSize = size),
                      selectedColor: const Color(0xFFFF6B6B),
                      labelStyle: TextStyle(
                        color: _selectedSize == size
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
            Row(
              children: [
                const Text(
                  'Quantity:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(width: 20),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: IconButton(
                          onPressed: isInStock
                              ? () => setState(
                                  () => _quantity = _quantity > 1
                                      ? _quantity - 1
                                      : 1,
                                )
                              : null,
                          icon: const Icon(Icons.remove, size: 20),
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '$_quantity',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: IconButton(
                          onPressed: isInStock
                              ? () => setState(() => _quantity++)
                              : null,
                          icon: const Icon(Icons.add, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            MouseRegion(
              cursor: isInStock
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isInStock
                      ? () {
                          if (currentColor == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Product has no color variants'),
                              ),
                            );
                            return;
                          }
                          final cartItem = CartItem(
                            id: DateTime.now().millisecondsSinceEpoch
                                .toString(),
                            productId: product.id,
                            name: product.name,
                            price: product.price,
                            imageUrl: currentColor.imageUrls.first,
                            selectedColor: currentColor.name,
                            selectedSize: _selectedSize,
                            quantity: _quantity,
                          );
                          context.read<CartProvider>().addItem(cartItem);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to cart!')),
                          );
                          Navigator.pop(context);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isInStock
                        ? const Color(0xFFFF6B6B)
                        : Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isInStock ? 'Add to Cart' : 'Out of Stock',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
