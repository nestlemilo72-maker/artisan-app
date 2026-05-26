import 'package:cloud_firestore/cloud_firestore.dart';

class CartRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add product to cart
  Future<void> addToCart(String userId, String productId) async {
    await _firestore.collection('cart').add({
      'userId': userId,
      'productId': productId,
      'quantity': 1,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Stream cart items for a user
  Stream<List<Map<String, dynamic>>> getCart(String userId) {
    return _firestore
        .collection('cart')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // Clear cart after checkout
  Future<void> clearCart(String userId) async {
    final cartItems = await _firestore
        .collection('cart')
        .where('userId', isEqualTo: userId)
        .get();
    for (var doc in cartItems.docs) {
      await doc.reference.delete();
    }
  }
}
