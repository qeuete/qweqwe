part of 'cart_cubit.dart';

class CartState {
  final List<CartItem> items;

  CartState({required this.items});

  double get totalPrice =>
      items.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);
}