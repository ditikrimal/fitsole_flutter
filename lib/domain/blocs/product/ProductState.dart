part of 'ProductBloc.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object> get props => [];
}

class ProductInitial extends ProductState {}

class ProductsLoading extends ProductState {}

class ProductDataLoaded extends ProductState {
  final List<Product> allProducts;
  final List<Product> popularProducts;
  final List<Product> latestProducts;
  final List<Product> filteredProducts;
  final List<Product> searchResults;

  final bool allProductsHasReachedMax;
  final bool popularProductsHasReachedMax;
  final bool latestProductsHasReachedMax;
  final bool filteredProductsHasReachedMax;
  final bool searchResultsHasReachedMax;

  const ProductDataLoaded({
    this.allProducts = const [],
    this.popularProducts = const [],
    this.latestProducts = const [],
    this.filteredProducts = const [],
    this.searchResults = const [],
    this.allProductsHasReachedMax = false,
    this.popularProductsHasReachedMax = false,
    this.latestProductsHasReachedMax = false,
    this.filteredProductsHasReachedMax = false,
    this.searchResultsHasReachedMax = false,
  });

  ProductDataLoaded copyWith({
    List<Product>? allProducts,
    List<Product>? popularProducts,
    List<Product>? latestProducts,
    List<Product>? filteredProducts,
    List<Product>? searchResults,
    bool? allProductsHasReachedMax,
    bool? popularProductsHasReachedMax,
    bool? latestProductsHasReachedMax,
    bool? filteredProductsHasReachedMax,
    bool? searchResultsHasReachedMax,
  }) {
    return ProductDataLoaded(
      allProducts: allProducts ?? this.allProducts,
      popularProducts: popularProducts ?? this.popularProducts,
      latestProducts: latestProducts ?? this.latestProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      searchResults: searchResults ?? this.searchResults,
      allProductsHasReachedMax:
          allProductsHasReachedMax ?? this.allProductsHasReachedMax,
      popularProductsHasReachedMax:
          popularProductsHasReachedMax ?? this.popularProductsHasReachedMax,
      latestProductsHasReachedMax:
          latestProductsHasReachedMax ?? this.latestProductsHasReachedMax,
      filteredProductsHasReachedMax:
          filteredProductsHasReachedMax ?? this.filteredProductsHasReachedMax,
      searchResultsHasReachedMax:
          searchResultsHasReachedMax ?? this.searchResultsHasReachedMax,
    );
  }

  @override
  List<Object> get props => [
        allProducts,
        popularProducts,
        latestProducts,
        filteredProducts,
        searchResults,
        allProductsHasReachedMax,
        popularProductsHasReachedMax,
        latestProductsHasReachedMax,
        filteredProductsHasReachedMax,
        searchResultsHasReachedMax,
      ];
}

class ProductError extends ProductState {
  final String error;

  const ProductError(this.error);

  @override
  List<Object> get props => [error];
}
