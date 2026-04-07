import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/favorite_item.dart';

class FavoriteService {
  final _favorites = FirebaseFirestore.instance.collection('favorites');
  final _auth = FirebaseAuth.instance;

  Future<void> saveFavorites(List<FavoriteItem> items) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _favorites.doc(userId).set({
      'items': items.map((e) => e.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<FavoriteItem>> loadFavorites() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final doc = await _favorites.doc(userId).get();
    if (!doc.exists) return [];

    final data = doc.data() as Map<String, dynamic>;
    final items = List<Map<String, dynamic>>.from(data['items'] ?? []);

    return items.map((e) => FavoriteItem.fromMap(e)).toList();
  }

  Future<void> clearFavorites() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _favorites.doc(userId).delete();
  }
}