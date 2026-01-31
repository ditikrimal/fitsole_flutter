part of 'adminProducts_bloc.dart';

abstract class AdminProductEvent extends Equatable {
  const AdminProductEvent();

  @override
  List<Object> get props => [];
}

// Event to add a new product
class AddProductEvent extends AdminProductEvent {
  final Product product;

  const AddProductEvent(this.product);

  @override
  List<Object> get props => [product];
}

// Event to update an existing product
class UpdateProductEvent extends AdminProductEvent {
  final Product product;

  const UpdateProductEvent(this.product);

  @override
  List<Object> get props => [product];
}

// Event to delete a product
class DeleteProductEvent extends AdminProductEvent {
  final int productId;

  const DeleteProductEvent(this.productId);

  @override
  List<Object> get props => [productId];
}

// Event to fetch all products
class FetchAdminProductsEvent extends AdminProductEvent {}
