part of 'favorite_cubit.dart';

class FavoriteState {
  final List<FavoriteItem> items;

  FavoriteState({required this.items});

  bool isFavorite(String productId) {
    return items.any((item) => item.product.id == productId);
  }
}