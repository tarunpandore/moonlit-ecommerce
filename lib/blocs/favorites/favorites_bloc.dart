import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api_error.dart';
import '../../models/product.dart';
import '../../repositories/favorites_repository.dart';

sealed class FavoritesEvent extends Equatable {
  const FavoritesEvent();
  @override
  List<Object?> get props => [];
}

class FavoritesLoadRequested extends FavoritesEvent {}

class FavoriteToggled extends FavoritesEvent {
  const FavoriteToggled(this.product);
  final Product product;
  @override
  List<Object?> get props => [product.id];
}

class FavoritesState extends Equatable {
  const FavoritesState({this.loading = false, this.items = const [], this.error});
  final bool loading;
  final List<Product> items;
  final AppError? error;

  bool isFavorite(String productId) => items.any((p) => p.id == productId);

  @override
  List<Object?> get props => [loading, items, error];
}

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc({FavoritesRepository? repo})
      : _repo = repo ?? FavoritesRepository(),
        super(const FavoritesState()) {
    on<FavoritesLoadRequested>(_onLoad);
    on<FavoriteToggled>(_onToggle);
  }

  final FavoritesRepository _repo;

  Future<void> _onLoad(FavoritesLoadRequested event, Emitter<FavoritesState> emit) async {
    emit(FavoritesState(loading: true, items: state.items));
    try {
      final list = await _repo.fetchFavorites();
      emit(FavoritesState(items: list));
    } catch (e) {
      emit(FavoritesState(items: state.items, error: AppError.from(e)));
    }
  }

  Future<void> _onToggle(FavoriteToggled event, Emitter<FavoritesState> emit) async {
    await HapticFeedback.lightImpact();
    final exists = state.isFavorite(event.product.id);
    try {
      if (exists) {
        await _repo.removeFavorite(event.product.id);
        emit(FavoritesState(
          items: state.items.where((p) => p.id != event.product.id).toList(),
        ));
      } else {
        await _repo.addFavorite(event.product.id);
        emit(FavoritesState(items: [event.product, ...state.items]));
      }
    } catch (e) {
      emit(FavoritesState(items: state.items, error: AppError.from(e)));
    }
  }
}
