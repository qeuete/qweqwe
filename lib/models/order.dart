import 'cart_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // для Timestamp

class OrderModel {
  final String id;
  final List<CartItem> items;
  final double totalPrice;
  final DateTime createdAt;
  final String? userId;

  OrderModel({
    required this.id,
    required this.items,
    required this.totalPrice,
    required this.createdAt,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'items': items.map((item) => item.toMap()).toList(),
      'totalPrice': totalPrice,
      'createdAt': createdAt,
      'userId': userId,
    };
  }

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    return OrderModel(
      id: id,
      items: (map['items'] as List<dynamic>)
          .map((item) => CartItem.fromMap(item))
          .toList(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userId: map['userId'],
    );
  }
}