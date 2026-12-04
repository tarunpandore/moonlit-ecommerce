import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api_error.dart';
import '../../models/order.dart';
import '../../repositories/orders_repository.dart';

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();
  @override
  List<Object?> get props => [];
}

class OrdersLoadRequested extends OrdersEvent {}

class OrderCheckoutRequested extends OrdersEvent {
  const OrderCheckoutRequested({
    required this.shippingAddress,
    required this.idempotencyKey,
  });
  final Map<String, dynamic> shippingAddress;
  final String idempotencyKey;
  @override
  List<Object?> get props => [shippingAddress, idempotencyKey];
}

class OrdersState extends Equatable {
  const OrdersState({
    this.loading = false,
    this.orders = const [],
    this.lastCreatedOrder,
    this.error,
  });

  final bool loading;
  final List<OrderModel> orders;
  final OrderModel? lastCreatedOrder;
  final AppError? error;

  @override
  List<Object?> get props => [loading, orders, lastCreatedOrder, error];
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc({OrdersRepository? repo})
      : _repo = repo ?? OrdersRepository(),
        super(const OrdersState()) {
    on<OrdersLoadRequested>(_onLoad);
    on<OrderCheckoutRequested>(_onCheckout);
  }

  final OrdersRepository _repo;

  Future<void> _onLoad(OrdersLoadRequested event, Emitter<OrdersState> emit) async {
    emit(OrdersState(loading: true, orders: state.orders));
    try {
      final list = await _repo.fetchOrders();
      emit(OrdersState(orders: list));
    } catch (e) {
      emit(OrdersState(orders: state.orders, error: AppError.from(e)));
    }
  }

  Future<void> _onCheckout(OrderCheckoutRequested event, Emitter<OrdersState> emit) async {
    await HapticFeedback.heavyImpact();
    emit(OrdersState(loading: true, orders: state.orders));
    try {
      final order = await _repo.checkout(
        shippingAddress: event.shippingAddress,
        idempotencyKey: event.idempotencyKey,
      );
      emit(OrdersState(orders: [order, ...state.orders], lastCreatedOrder: order));
    } catch (e) {
      emit(OrdersState(orders: state.orders, error: AppError.from(e)));
    }
  }
}
