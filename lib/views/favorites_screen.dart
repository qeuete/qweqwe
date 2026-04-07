import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favorites/favorite_cubit.dart';
import '../cubit/cart/cart_cubit.dart';
import '../widgets/product_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: const Text(
          'Избранное',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<FavoriteCubit, FavoriteState>(
        builder: (context, favState) {
          if (favState.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border_rounded, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text(
                    'Список избранного пуст',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return BlocBuilder<CartCubit, CartState>(
            builder: (context, cartState) {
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
                    itemCount: favState.items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: aspectRatio,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (context, index) {
                      final product = favState.items[index].product;
                      
                      final bool isInCart = cartState.items
                          .any((item) => item.product.id == product.id);

                      return ProductCard(
                        product: product,
                        isInCart: isInCart,
                        isFavorite: true,
                        onToggleFavorite: () {
                          context.read<FavoriteCubit>().toggleFavorite(product);
                        },
                        onAddToCart: () {
                          final messenger = ScaffoldMessenger.of(context);
                          
                          // Очищаем старые уведомления перед показом нового
                          messenger.clearSnackBars();

                          if (isInCart) {
                            // Логика "Уже в корзине"
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('${product.name} уже в корзине!'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          } else {
                            // Логика добавления
                            context.read<CartCubit>().addToCart(product);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('${product.name} добавлен в корзину'),
                                backgroundColor: Colors.green,
                                duration: const Duration(milliseconds: 500),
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
      ),
    );
  }
}