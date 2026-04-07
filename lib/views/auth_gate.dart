import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_posts_app/views/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Не забудьте импорт

import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import '../services/favorite_service.dart';
import '../cubit/cart/cart_cubit.dart';
import '../cubit/favorites/favorite_cubit.dart';
import '../cubit/orders/order_cubit.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          // Оборачиваем HomeScreen в провайдеры только для авторизованного пользователя
          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => CartCubit(CartService())),
              BlocProvider(create: (_) => FavoriteCubit(FavoriteService())),
              BlocProvider(create: (_) => OrderCubit(OrderService())),
            ],
            child: const HomeScreen(),
          );
        }

        // Когда пользователь не авторизован, провайдеров нет, данные очищены
        return const LoginScreen();
      },
    );
  }
}