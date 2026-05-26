import 'package:cloud_firestore/cloud_firestore.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Place order from cart items
  Future<void> placeOrder(
      String userId, List<Map<String, dynamic>> cartItems) async {
    for (var item in cartItems) {
      await _firestore.collection('orders').add({
        'userId': userId,
        'productId': item['productId'],
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Stream orders for a user
  Stream<List<Map<String, dynamic>>> getOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
