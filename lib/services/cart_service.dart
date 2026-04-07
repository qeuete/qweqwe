import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

class CartService {
  final CollectionReference _orders = FirebaseFirestore.instance.collection('orders');
  final CollectionReference _carts = FirebaseFirestore.instance.collection('carts');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createOrder({
    required List<CartItem> items,
    required double totalPrice,
  }) async {
    try {
      await _orders.add({
        'createdAt': FieldValue.serverTimestamp(),
        'totalPrice': totalPrice,
        'items': items.map((item) => item.toMap()).toList(),
        'status': 'pending',
        'userId': _auth.currentUser?.uid,
      });
      await clearCart();
    } catch (e) {
      throw Exception('Ошибка при создании заказа: $e');
    }
  }

  // Внутри класса CartService
Stream<List<OrderModel>> getOrders() {
  final userId = _auth.currentUser?.uid;
  if (userId == null) return Stream.value([]);

  return _orders
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  });
}

  Future<void> saveCart(List<CartItem> items) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final cartData = {
      'items': items.map((e) => e.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _carts.doc(userId).set(cartData);
  }

  Future<List<CartItem>> loadCart() async {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return [];

    final doc = await _carts.doc(userId).get();

    final data = doc.data() as Map<String, dynamic>;
    final itemsData = List<Map<String, dynamic>>.from(data['items'] ?? []);

    return itemsData.map((item) => CartItem.fromMap(item)).toList();
  }

  Future<void> clearCart() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    await _carts.doc(userId).delete();
  }
}