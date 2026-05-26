import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Orders")),
        body: const Center(child: Text("Please sign in to view your orders")),
      );
    }
    final userId = user.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text("Error loading orders: ${snapshot.error}"));
          }
          final orders = snapshot.data?.docs ?? [];
          if (orders.isEmpty) {
            return const Center(child: Text("No orders yet"));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final order = doc.data() as Map<String, dynamic>;
              final productId = order['productId'];

              return FutureBuilder<DocumentSnapshot>(
                future: firestore.collection('products').doc(productId).get(),
                builder: (context, productSnap) {
                  if (productSnap.connectionState == ConnectionState.waiting) {
                    return const ListTile(title: Text("Loading product..."));
                  }
                  if (productSnap.hasError) {
                    return ListTile(
                      title: Text("Product load error: ${productSnap.error}"),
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
                    ),
                    title: Text(product['name']),
                    subtitle: Text(
                        "Qty: ${order['quantity']} • RM ${product['price']} • Status: ${order['status']}"),
                    trailing: order['status'] != 'completed'
                        ? ElevatedButton(
                            onPressed: () =>
                                _updateOrderStatus(doc.id, 'completed'),
                            child: const Text('Complete'),
                          )
                        : null,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': status});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order status updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating status: ${e.toString()}')),
        );
      }
    }
  }
}
