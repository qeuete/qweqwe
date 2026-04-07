import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/favorite_item.dart';
import '../../models/product.dart';
import '../../services/favorite_service.dart';

part 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  final FavoriteService _service;

  FavoriteCubit(this._service) : super(FavoriteState(items: [])) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final items = await _service.loadFavorites();
    emit(FavoriteState(items: items));
  }

  void toggleFavorite(Product product) async {
    final List<FavoriteItem> updated = List.from(state.items);

    final index =
        updated.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      // удалить
      updated.removeAt(index);
    } else {
      // добавить
      updated.add(FavoriteItem(product: product));
    }

    emit(FavoriteState(items: updated));
    await _service.saveFavorites(updated);
  }

  void remove(Product product) async {
    final updated = state.items
        .where((item) => item.product.id != product.id)
        .toList();

    emit(FavoriteState(items: updated));
    await _service.saveFavorites(updated);
  }

  void clear() async {
    emit(FavoriteState(items: []));
    await _service.clearFavorites();
  }
}