import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product.dart';
import '../../services/product_service.dart';
import 'dart:async';

class ProductCubit extends Cubit<List<Product>> {
  final ProductService service;

  // 1. Создаем переменную для хранения подписки
  StreamSubscription? _subscription;
  List<Product> _allProducts = [];

  ProductCubit(this.service) : super([]) {
    loadProducts();
  }

  void loadProducts() {
    // 2. Перед новой подпиской отменяем старую, если она была
    _subscription?.cancel();
    
    _subscription = service.getProducts().listen((products) {
      // 3. Проверяем, не закрыт ли кубит, прежде чем менять состояние
      if (!isClosed) {
        _allProducts = products;
        emit(products);
      }
    });
  }

  // 4. ОБЯЗАТЕЛЬНО переопределяем метод close
  @override
  Future<void> close() {
    _subscription?.cancel(); // Останавливаем прослушивание БД
    return super.close();
  }

  // Метод, который объединяет поиск, фильтр и СОРТИРОВКУ
  List<Product> getFilteredProducts({
    required String query,
    required String category,
    required ProductSortType sortType,
  }) {
    // 1. Фильтруем по категории
    var list = category == 'Все' 
        ? _allProducts 
        : _allProducts.where((p) => p.category == category).toList();

    // 2. Поиск
    if (query.isNotEmpty) {
      list = list.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    }

    // 3. Сортировка
    switch (sortType) {
  case ProductSortType.priceLowHigh:
    list.sort((a, b) => a.price.compareTo(b.price));
    break;
  case ProductSortType.priceHighLow:
    list.sort((a, b) => b.price.compareTo(a.price));
    break;
  case ProductSortType.nameLowHigh:
    // Сортировка А -> Я (по возрастанию)
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())); 
    break;
  case ProductSortType.nameHighLow:
    // Сортировка Я -> А (по убыванию)
    list.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase())); 
    break;
  case ProductSortType.none:
    break;
}

    return list;
  }
}