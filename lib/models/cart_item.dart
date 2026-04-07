import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'name': product.name,
      'description': product.description,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'category': product.category,
      'rating': product.rating,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product(
        id: map['productId'],
        name: map['name'],
        description: map['description'] ?? '',
        price: map['price'],
        imageUrl: map['imageUrl'],
        category: map['category'],
        rating: map['rating'],
      ),
      quantity: map['quantity'] ?? 1,
    );
  }
}