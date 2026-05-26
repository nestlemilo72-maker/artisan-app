import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Future<double> _calculateCartTotal(
      List<QueryDocumentSnapshot> cartDocs, FirebaseFirestore firestore) async {
    double total = 0.0;
    for (var doc in cartDocs) {
      final cartItem = doc.data();
      if (cartItem is! Map<String, dynamic>) continue;
      final productId = cartItem['productId'];
      if (productId == null) continue;
      final productSnap =
          await firestore.collection('products').doc(productId).get();
      if (productSnap.exists) {
        final product = productSnap.data();
        if (product is! Map<String, dynamic>) continue;
        final price = (product['price'] is num
            ? (product['price'] as num).toDouble()
            : 0.0);
        final quantity = (cartItem['quantity'] is num
            ? (cartItem['quantity'] as num).toDouble()
            : 1.0);
        total += price * quantity;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Checkout")),
        body: const Center(child: Text("Please sign in to view your cart")),
      );
    }
    final userId = user.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('cart')
            .where('userId', isEqualTo: userId) // ✅ query by UID
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading cart: ${snapshot.error}"));
          }
          final cartDocs = snapshot.data?.docs ?? [];
          if (cartDocs.isEmpty) {
            return const Center(child: Text("Your cart is empty"));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cartDocs.length,
                  itemBuilder: (context, index) {
                    final cartItem =
                        cartDocs[index].data() as Map<String, dynamic>;
                    final productId = cartItem['productId'];

                    // Fetch product details
                    return FutureBuilder<DocumentSnapshot>(
                      future:
                          firestore.collection('products').doc(productId).get(),
                      builder: (context, productSnap) {
                        if (productSnap.connectionState ==
                            ConnectionState.waiting) {
                          return const ListTile(
                              title: Text("Loading product..."));
                        }
                        if (productSnap.hasError) {
                          return ListTile(
                            title: Text(
                                "Product load error: ${productSnap.error}"),
                          );
                        }
                        final data = productSnap.data?.data();
                        if (data == null) {
                          return const ListTile(
                            title: Text("Product not found"),
                          );
                        }
                        final product = data as Map<String, dynamic>;
                        return ListTile(
                          leading: Image.network(
                            product['imageUrl'],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image),
                          ),
                          title: Text(product['name']),
                          subtitle: Text("Qty: ${cartItem['quantity']}"),
                          trailing: Text("RM ${product['price']}"),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              FutureBuilder<double>(
                future: _calculateCartTotal(cartDocs, firestore),
                builder: (context, totalSnap) {
                  if (totalSnap.connectionState == ConnectionState.waiting) {
                    return const Text('Calculating total...');
                  }
                  if (totalSnap.hasError) {
                    return Text('Total error: ${totalSnap.error}');
                  }
                  final total = totalSnap.data ?? 0.0;
                  return Text('Total Price: RM ${total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge);
                },
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    // Get all cart items
                    final cartSnapshot = await firestore
                        .collection('cart')
                        .where('userId', isEqualTo: userId)
                        .get();

                    // Copy each cart item into orders
                    for (var doc in cartSnapshot.docs) {
                      final data = doc.data();
                      await firestore.collection('orders').add({
                        'userId': userId,
                        'productId': data['productId'],
                        'quantity': data['quantity'],
                        'status': 'pending',
                        'createdAt': FieldValue.serverTimestamp(),
                      });
                    }

                    // Clear the cart
                    for (var doc in cartSnapshot.docs) {
                      await firestore.collection('cart').doc(doc.id).delete();
                    }

                    if (mounted) {
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("Order placed successfully!")),
                      );

                      // ignore: use_build_context_synchronously
                      Navigator.pop(context); // go back to ProductScreen
                    }
                  } catch (e) {
                    if (mounted) {
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text("Error placing order: ${e.toString()}")),
                      );
                    }
                  }
                },
                child: const Text("Place Order"),
              ),
            ],
          );
        },
      ),
    );
  }
}
