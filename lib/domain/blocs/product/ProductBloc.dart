import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/domain/repositories/product_repository.dart';

part 'ProductEvent.dart';
part 'ProductState.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  // Set initial values for pagination
  int _allProductsPage = 1;
  final int _pageSize = 5;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<LoadAllProducts>((event, emit) async {
      try {
        emit(ProductsLoading());
        final products = await productRepository.fetchAllProducts(
            page: _allProductsPage, limit: _pageSize);

        // Calculate the maximum quantity sold for normalization
        final maxQuantitySold = products.isNotEmpty
            ? products.map((p) => p.quantitySold).reduce(max)
            : 1;

        // Apply the popularity algorithm
        final popularProducts = List<Product>.from(products)
          ..sort((a, b) {
            double scoreA = _calculatePopularityScore(a, maxQuantitySold);
            double scoreB = _calculatePopularityScore(b, maxQuantitySold);
            return scoreB.compareTo(scoreA); // Sort in descending order
          });

        final latestProducts = List<Product>.from(products)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        emit(ProductDataLoaded(
          allProducts: products,
          popularProducts: popularProducts,
          latestProducts: latestProducts,
          allProductsHasReachedMax:
              products.length < _pageSize, // Check if all products are loaded
        ));
      } catch (e) {
        emit(ProductError(e.toString()));
      }
    });

    on<LoadMoreProducts>((event, emit) async {
      final currentState = state;
      if (currentState is ProductDataLoaded &&
          !currentState.allProductsHasReachedMax) {
        try {
          _allProductsPage += 1; // Increment the page number
          final newProducts = await productRepository.fetchAllProducts(
              page: _allProductsPage, limit: _pageSize);

          emit(newProducts.isEmpty
              ? currentState.copyWith(allProductsHasReachedMax: true)
              : currentState.copyWith(
                  allProducts: currentState.allProducts + newProducts,
                  allProductsHasReachedMax: newProducts.length < _pageSize,
                ));
        } catch (e) {
          emit(ProductError(e.toString()));
        }
      }
    });
    on<FilterByBrandsEvent>((event, emit) async {
      final currentState = state;
      if (currentState is ProductDataLoaded) {
        try {
          final filteredProducts = currentState.allProducts
              .where((product) =>
                  product.brand.toLowerCase() ==
                  event.selectedBrand.toLowerCase())
              .toList();

          emit(currentState.copyWith(filteredProducts: filteredProducts));
        } catch (e) {
          emit(ProductError(e.toString()));
        }
      }
    });

    on<FilterByCategoriesEvent>((event, emit) async {
      final currentState = state;
      if (currentState is ProductDataLoaded) {
        try {
          final filteredProducts = currentState.allProducts
              .where((product) =>
                  product.category.toLowerCase() ==
                  event.selectedCategory.toLowerCase())
              .toList();

          emit(currentState.copyWith(filteredProducts: filteredProducts));
        } catch (e) {
          emit(ProductError(e.toString()));
        }
      }
    });

    on<SearchProducts>((event, emit) async {
      final currentState = state;
      if (currentState is ProductDataLoaded) {
        try {
          final searchResults = currentState.allProducts
              .where((product) => product.name
                  .toLowerCase()
                  .contains(event.query.toLowerCase()))
              .toList();

          emit(currentState.copyWith(searchResults: searchResults));
        } catch (e) {
          emit(ProductError(e.toString()));
        }
      }
    });
  }

  double _calculatePopularityScore(Product product, int maxQuantitySold) {
    // Normalize quantity sold (0 to 1)
    double normalizedQuantitySold = product.quantitySold / maxQuantitySold;

    // Normalize rating (already between 0 and 1)
    double normalizedRating = product.averageRating / 5.0;

    // Define the weights (adjust based on importance)
    double weightQuantitySold = 0.6; // 60% weight to quantity sold
    double weightRating = 0.4; // 40% weight to rating

    // Calculate the final score
    return (weightQuantitySold * normalizedQuantitySold) +
        (weightRating * normalizedRating);
  }
}
