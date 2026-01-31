part of 'ProductBloc.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object> get props => [];
}

class LoadAllProducts extends ProductEvent {
  const LoadAllProducts();

  @override
  List<Object> get props => [];
}

class LoadPopularProducts extends ProductEvent {
  const LoadPopularProducts();

  @override
  List<Object> get props => [];
}

class LoadLatestProducts extends ProductEvent {
  const LoadLatestProducts();

  @override
  List<Object> get props => [];
}

class LoadMoreProducts extends ProductEvent {
  const LoadMoreProducts();

  @override
  List<Object> get props => [];
}

class FilterByBrandsEvent extends ProductEvent {
  final String selectedBrand;

  const FilterByBrandsEvent(this.selectedBrand);

  @override
  List<Object> get props => [selectedBrand];
}

class FilterByCategoriesEvent extends ProductEvent {
  final String selectedCategory;

  const FilterByCategoriesEvent(this.selectedCategory);

  @override
  List<Object> get props => [selectedCategory];
}

class SearchProducts extends ProductEvent {
  final String query;

  const SearchProducts(this.query);

  @override
  List<Object> get props => [query];
}
