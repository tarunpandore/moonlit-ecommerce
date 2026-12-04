import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api_error.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../repositories/catalog_repository.dart';

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();
  @override
  List<Object?> get props => [];
}

class CatalogLoadRequested extends CatalogEvent {
  const CatalogLoadRequested({this.roomType, this.category, this.query});
  final String? roomType;
  final String? category;
  final String? query;
  @override
  List<Object?> get props => [roomType, category, query];
}

class CatalogState extends Equatable {
  const CatalogState({
    this.loading = false,
    this.categories = const [],
    this.products = const [],
    this.selectedRoom,
    this.selectedCategory,
    this.searchQuery,
    this.error,
  });

  final bool loading;
  final List<Category> categories;
  final List<Product> products;
  final String? selectedRoom;
  final String? selectedCategory;
  final String? searchQuery;
  final AppError? error;

  CatalogState copyWith({
    bool? loading,
    List<Category>? categories,
    List<Product>? products,
    String? selectedRoom,
    String? selectedCategory,
    String? searchQuery,
    AppError? error,
  }) {
    return CatalogState(
      loading: loading ?? this.loading,
      categories: categories ?? this.categories,
      products: products ?? this.products,
      selectedRoom: selectedRoom ?? this.selectedRoom,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
    );
  }

  @override
  List<Object?> get props =>
      [loading, categories, products, selectedRoom, selectedCategory, searchQuery, error];
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc({CatalogRepository? repo})
      : _repo = repo ?? CatalogRepository(),
        super(const CatalogState()) {
    on<CatalogLoadRequested>(_onLoad);
  }

  final CatalogRepository _repo;

  Future<void> _onLoad(CatalogLoadRequested event, Emitter<CatalogState> emit) async {
    if (event.roomType != null || event.category != null) {
      HapticFeedback.selectionClick();
    }
    emit(state.copyWith(
      loading: true,
      selectedRoom: event.roomType,
      selectedCategory: event.category,
      searchQuery: event.query,
    ));
    try {
      final results = await Future.wait([
        state.categories.isEmpty ? _repo.fetchCategories() : Future.value(state.categories),
        _repo.fetchProducts(
          roomType: event.roomType,
          category: event.category,
          query: event.query,
        ),
      ]);
      emit(state.copyWith(
        loading: false,
        categories: results[0] as List<Category>,
        products: results[1] as List<Product>,
      ));
    } catch (e) {
      emit(state.copyWith(loading: false, error: AppError.from(e)));
    }
  }
}
