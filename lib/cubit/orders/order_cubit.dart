import 'dart:async'; // Добавьте импорт
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';

part 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final OrderService _service;
  StreamSubscription? _subscription; // Переменная для подписки

  OrderCubit(this._service) : super(OrderState(orders: [])) {
    loadOrders();
  }

  void loadOrders() {
    // Отменяем старую подписку, если она была
    _subscription?.cancel();
    
    _subscription = _service.getOrders().listen(
      (orders) {
        emit(OrderState(orders: orders));
      },
      onError: (error) {
        print("Ошибка загрузки заказов: $error");
      }
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel(); // Закрываем подписку при уничтожении Cubit
    return super.close();
  }
}