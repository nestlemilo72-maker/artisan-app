import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;
  final Map<String, dynamic> product;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.product,
  });

  Future<void> _addToCart(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to add to cart')),
      );
      return;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      await firestore.collection('cart').add({
        'userId': user.uid,
        'productId': productId,
        'name': product['name'],
        'price': product['price'],
        'quantity': 1,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart!')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding to cart: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = product['imageUrl'] as String?;
    final name = product['name'] ?? 'Product';
    final price = product['price'] ?? 0;
    final description = product['description'] ?? 'No description available.';

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    height: 260,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 260,
                      color: Colors.grey[200],
                      child: const Center(
                          child: Icon(Icons.broken_image, size: 72)),
                    ),
                  )
                : Container(
                    height: 260,
                    color: Colors.grey[200],
                    child: const Center(
                        child: Icon(Icons.image_not_supported, size: 72)),
                  ),
          ),
          const SizedBox(height: 20),
          Text(name,
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('RM $price',
              style: const TextStyle(fontSize: 22, color: Colors.deepPurple)),
          const SizedBox(height: 16),
          Text('Description', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _addToCart(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
}
