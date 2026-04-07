import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_screen.dart';
import 'catalog_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import '../cubit/cart/cart_cubit.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _auth = FirebaseAuth.instance;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      CatalogScreen(),
      FavoritesScreen(),
      CartScreen(),
      OrdersScreen(),
      ProfileScreen(),
    ];
  }

  void _logout() async {
  await _auth.signOut();
 }

  @override
  Widget build(BuildContext context) {
    // 2. Передаем CartService в конструктор CartCubit
    return BlocBuilder<CartCubit, CartState>(
    builder: (context, cartState) {
          // Вычисляем общее количество товаров для бейджа
          final cartCount = cartState.totalItems; // Используем геттер из вашего CartState

          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,            
              centerTitle: true,
              actions: [
                if (_auth.currentUser != null)
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.red),
                    tooltip: 'Выйти из аккаунта',
                    onPressed: _logout,
                  ),
              ],
            ),

            body: _screens[_currentIndex],

            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _currentIndex,
              selectedItemColor: Colors.green,
              unselectedItemColor: Colors.grey,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: [
                const BottomNavigationBarItem(
                    icon: Icon(Icons.home), label: 'Каталог'),
                const BottomNavigationBarItem(
                    icon: Icon(Icons.favorite), label: 'Избранное'),
                BottomNavigationBarItem(
                  icon: Stack(
                    children: [
                      const Icon(Icons.shopping_cart),
                      if (cartCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$cartCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: 'Корзина',
                ),
                const BottomNavigationBarItem(
                    icon: Icon(Icons.history), label: 'Заказы'),
                
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: 'Профиль'),
              ],
            ),
          );
        },
      );
  }
}