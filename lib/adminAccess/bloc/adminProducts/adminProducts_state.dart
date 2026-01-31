part of 'adminProducts_bloc.dart';

abstract class AdminProductState extends Equatable {
  const AdminProductState();

  @override
  List<Object> get props => [];
}

// Initial State
class AdminProductsInitial extends AdminProductState {}

// Loading State
class AdminProductLoading extends AdminProductState {}

// Success States for add, update, delete
class AdminProductAddedSuccess extends AdminProductState {
  final String message;

  const AdminProductAddedSuccess({this.message = 'Product added successfully'});

  @override
  List<Object> get props => [message];
}

class AdminProductUpdatedSuccess extends AdminProductState {}

class AdminProductDeletedSuccess extends AdminProductState {}

// Error State
class AdminProductError extends AdminProductState {
  final String message;

  const AdminProductError(this.message);

  @override
  List<Object> get props => [message];
}

// State when products are successfully fetched
class AdminProductsLoaded extends AdminProductState {
  final List<Product> products;

  const AdminProductsLoaded(this.products);

  @override
  List<Object> get props => [products];
}
