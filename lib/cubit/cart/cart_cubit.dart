import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/cart_item.dart';
import '../../models/product.dart';
import '../../services/cart_service.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartService _cartService;

  CartCubit(this._cartService) : super(CartState(items: [])) {
    loadCart();
  }

  Future<void> loadCart() async {
    final loadedItems = await _cartService.loadCart();
    emit(CartState(items: loadedItems));
  }

  void addToCart(Product product) async {
    final List<CartItem> updatedItems = List.from(state.items);
    final index = updatedItems.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      final currentItem = updatedItems[index];
      updatedItems[index] = CartItem(
        product: currentItem.product,
        quantity: currentItem.quantity + 1,
      );
    } else {
      updatedItems.add(CartItem(product: product));
    }

    emit(CartState(items: updatedItems));
    await _cartService.saveCart(updatedItems);
  }

  void removeFromCart(Product product) async {
    final updatedItems = state.items
        .where((item) => item.product.id != product.id)
        .toList();
    emit(CartState(items: updatedItems));
    await _cartService.saveCart(updatedItems);
  }

  Future<void> checkout() async {
    if (state.items.isEmpty) return;
    try {
      await _cartService.createOrder(
        items: state.items,
        totalPrice: state.totalPrice,
      );
      emit(CartState(items: []));
    } catch (e) {
      rethrow;
    }
  }

  void updateQuantity(Product product, int delta) async {
    final List<CartItem> updatedItems = List.from(state.items);
    final index = updatedItems.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      final newQuantity = updatedItems[index].quantity + delta;

      if (newQuantity <= 0) {
        // Если количество становится 0 или меньше — удаляем товар
        updatedItems.removeAt(index);
      } else {
        // Обновляем количество
        updatedItems[index] = CartItem(
          product: updatedItems[index].product,
          quantity: newQuantity,
        );
      }

      emit(CartState(items: updatedItems));
      await _cartService.saveCart(updatedItems);
    }
  }

  void clearCart() async {
    emit(CartState(items: []));
    await _cartService.clearCart();
  }

  void reset() {
  emit(CartState(items: []));
}
}