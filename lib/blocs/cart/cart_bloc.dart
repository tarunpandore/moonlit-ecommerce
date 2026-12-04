import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api_error.dart';
import '../../models/cart_item.dart';
import '../../repositories/cart_repository.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartLoadRequested extends CartEvent {}

class CartItemAdded extends CartEvent {
  const CartItemAdded({required this.productId, this.quantity = 1, this.size = 'Standard'});
  final String productId;
  final int quantity;
  final String size;
  @override
  List<Object?> get props => [productId, quantity, size];
}

class CartItemQuantityUpdated extends CartEvent {
  const CartItemQuantityUpdated({
    required this.productId,
    required this.quantity,
    this.size = 'Standard',
  });
  final String productId;
  final int quantity;
  final String size;
  @override
  List<Object?> get props => [productId, quantity, size];
}

class CartItemRemoved extends CartEvent {
  const CartItemRemoved({required this.productId, this.size});
  final String productId;
  final String? size;
  @override
  List<Object?> get props => [productId, size];
}

class CartState extends Equatable {
  const CartState({
    this.loading = false,
    this.items = const [],
    this.subtotalPaise = 0,
    this.error,
  });

  final bool loading;
  final List<CartItem> items;
  final int subtotalPaise;
  final AppError? error;

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    bool? loading,
    List<CartItem>? items,
    int? subtotalPaise,
    AppError? error,
  }) {
    return CartState(
      loading: loading ?? this.loading,
      items: items ?? this.items,
      subtotalPaise: subtotalPaise ?? this.subtotalPaise,
      error: error,
    );
  }

  @override
  List<Object?> get props => [loading, items, subtotalPaise, error];
}

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({CartRepository? repo})
      : _repo = repo ?? CartRepository(),
        super(const CartState()) {
    on<CartLoadRequested>(_onLoad);
    on<CartItemAdded>(_onAdd);
    on<CartItemQuantityUpdated>(_onUpdateQty);
    on<CartItemRemoved>(_onRemove);
  }

  final CartRepository _repo;

  Future<void> _onLoad(CartLoadRequested event, Emitter<CartState> emit) async {
    emit(state.copyWith(loading: true));
    try {
      final res = await _repo.fetchCart();
      emit(state.copyWith(loading: false, items: res.items, subtotalPaise: res.subtotalPaise));
    } catch (e) {
      emit(state.copyWith(loading: false, error: AppError.from(e)));
    }
  }

  Future<void> _onAdd(CartItemAdded event, Emitter<CartState> emit) async {
    await HapticFeedback.mediumImpact();
    try {
      await _repo.addItem(
        productId: event.productId,
        quantity: event.quantity,
        size: event.size,
      );
      final res = await _repo.fetchCart();
      emit(state.copyWith(items: res.items, subtotalPaise: res.subtotalPaise));
    } catch (e) {
      emit(state.copyWith(error: AppError.from(e)));
    }
  }

  Future<void> _onUpdateQty(CartItemQuantityUpdated event, Emitter<CartState> emit) async {
    await HapticFeedback.selectionClick();
    try {
      await _repo.updateQuantity(
        productId: event.productId,
        quantity: event.quantity,
        size: event.size,
      );
      final res = await _repo.fetchCart();
      emit(state.copyWith(items: res.items, subtotalPaise: res.subtotalPaise));
    } catch (e) {
      emit(state.copyWith(error: AppError.from(e)));
    }
  }

  Future<void> _onRemove(CartItemRemoved event, Emitter<CartState> emit) async {
    await HapticFeedback.lightImpact();
    try {
      await _repo.removeItem(productId: event.productId, size: event.size);
      final res = await _repo.fetchCart();
      emit(state.copyWith(items: res.items, subtotalPaise: res.subtotalPaise));
    } catch (e) {
      emit(state.copyWith(error: AppError.from(e)));
    }
  }
}
