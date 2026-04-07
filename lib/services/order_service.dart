import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order.dart';

class OrderService {
  final CollectionReference _orders =
      FirebaseFirestore.instance.collection('orders');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Получение всех заказов пользователя
  Stream<List<OrderModel>> getOrders() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return Stream.value([]);

    return _orders
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }
}