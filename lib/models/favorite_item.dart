import 'product.dart';

class FavoriteItem {
  final Product product;

  FavoriteItem({required this.product});

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'name': product.name,
      'description': product.description,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'category': product.category,
      'rating': product.rating,
    };
  }

  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      product: Product(
        id: map['productId'],
        name: map['name'],
        description: map['description'] ?? '',
        price: map['price'],
        imageUrl: map['imageUrl'],
        category: map['category'],
        rating: map['rating'],
      ),
    );
  }
}