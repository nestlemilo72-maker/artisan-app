import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer' as developer;

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of product documents from Firestore
  Stream<List<Map<String, dynamic>>> getProducts() {
    return _firestore.collection('products').snapshots().handleError((error) {
      developer.log('Firestore Error: $error');
      throw error;
    }).map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }
}
