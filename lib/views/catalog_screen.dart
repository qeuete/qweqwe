import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/cart/cart_cubit.dart';
import '../cubit/favorites/favorite_cubit.dart';
import '../cubit/products/product_cubit.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import '../models/product.dart';



// Перечисление для типов сортировки (можно вынести в отдельный файл)
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String searchQuery = '';
  String selectedCategory = 'Все';
  ProductSortType activeSort = ProductSortType.none;

  final categories = ['Все', 'Завтраки', 'Салаты', 'Супы', 'Десерты', 'Напитки'];

  @override
Widget build(BuildContext context) {
  return BlocProvider( // Оставляем только ProductCubit, если его нет в main.dart
    create: (_) => ProductCubit(ProductService()),
    child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          title: Row(
            children: [
              /// 🔄 Кнопка сортировки слева
              PopupMenuButton<ProductSortType>(
                icon: const Icon(Icons.sort_rounded, color: Colors.green),
                tooltip: 'Сортировка',
                onSelected: (type) => setState(() => activeSort = type),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: ProductSortType.none,
                    child: Text('По умолчанию'),
                  ),
                  const PopupMenuItem(
                    value: ProductSortType.priceLowHigh,
                    child: Text('Сначала дешевле'),
                  ),
                  const PopupMenuItem(
                    value: ProductSortType.priceHighLow,
                    child: Text('Сначала дороже'),
                  ),
                  const PopupMenuItem(
                    value: ProductSortType.nameLowHigh,
                    child: Text('А -> Я'),
                  ),
                  const PopupMenuItem(
                    value: ProductSortType.nameHighLow,
                    child: Text('Я -> А'),
                  ),
                 
                ],
              ),
              const SizedBox(width: 8),
              const Text('Меню', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          centerTitle: true,

        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                /// 🔍 Поиск
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Найти любимое блюдо...',
                      prefixIcon: const Icon(Icons.search, color: Colors.green),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),

                /// 📂 Фильтр категорий
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = cat == selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: Colors.green[100],
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.green[800] : Colors.black54,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) => setState(() => selectedCategory = cat),
                          backgroundColor: Colors.grey[50],
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: isSelected ? Colors.green : Colors.transparent,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                /// 📦 Список товаров
                Expanded(
                  child: BlocBuilder<ProductCubit, List<Product>>(
                    builder: (context, products) {
                      if (products.isEmpty) {
                        return const Center(child: CircularProgressIndicator(color: Colors.green));
                      }

                      // Используем метод Cubit для получения отфильтрованного и отсортированного списка
                      final filtered = context.read<ProductCubit>().getFilteredProducts(
                            query: searchQuery,
                            category: selectedCategory,
                            sortType: activeSort,
                          );

                      if (filtered.isEmpty) {
                        return const Center(
                          child: Text('Ничего не нашлось 🍕', style: TextStyle(fontSize: 16)),
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = 2;
                          double aspectRatio = 0.75;

                          if (constraints.maxWidth > 900) {
                            crossAxisCount = 4;
                            aspectRatio = 0.8;
                          } else if (constraints.maxWidth > 600) {
                            crossAxisCount = 3;
                            aspectRatio = 0.78;
                          }

                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: aspectRatio,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            
                            
                            itemBuilder: (context, i) {
                              final product = filtered[i];

                              return BlocBuilder<CartCubit, CartState>(
  builder: (context, cartState) {
    return BlocBuilder<FavoriteCubit, FavoriteState>(
      builder: (context, favState) {
        final bool isInCart = cartState.items
            .any((item) => item.product.id == product.id);

        final bool isFavorite =
            favState.isFavorite(product.id);

        return ProductCard(
          product: product,
          isInCart: isInCart,
          isFavorite: isFavorite,
          onToggleFavorite: () {
            context.read<FavoriteCubit>().toggleFavorite(product);
          },
          onAddToCart: () {
            final messenger = ScaffoldMessenger.of(context);

            if (isInCart) {
              messenger.clearSnackBars();
              messenger.showSnackBar(
                SnackBar(
                  content: Text('${product.name} уже в корзине!'),
                  backgroundColor: Colors.orange,
                ),
              );
            } else {
              context.read<CartCubit>().addToCart(product);
              messenger.showSnackBar(
                SnackBar(
                  content: Text('${product.name} добавлен'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
        );
      },
    );
  },
);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}