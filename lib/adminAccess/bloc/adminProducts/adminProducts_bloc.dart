import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/domain/repositories/product_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'adminProducts_state.dart';
part 'adminProducts_event.dart';

// Your data layer for interacting with API or DB

class AdminProductsBloc extends Bloc<AdminProductEvent, AdminProductState> {
  final ProductRepository productRepository;

  AdminProductsBloc(this.productRepository) : super(AdminProductsInitial()) {
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<FetchAdminProductsEvent>(_onFetchProducts);
  }

  // Handle Add Product Event
  Future<void> _onAddProduct(
      AddProductEvent event, Emitter<AdminProductState> emit) async {
    emit(AdminProductLoading());
    try {
      await productRepository.addProduct(event.product);
      final message = await productRepository.addProduct(event.product);
      emit(AdminProductAddedSuccess(message: message));
    } catch (error) {
      emit(AdminProductError("Failed to add product: ${error.toString()}"));
    }
  }

  // Handle Update Product Event
  Future<void> _onUpdateProduct(
      UpdateProductEvent event, Emitter<AdminProductState> emit) async {
    emit(AdminProductLoading());
    try {
      await productRepository.updateProduct(event.product.id, event.product);
      emit(AdminProductUpdatedSuccess());
    } catch (error) {
      emit(AdminProductError("Failed to update product: ${error.toString()}"));
    }
  }

  // Handle Delete Product Event
  Future<void> _onDeleteProduct(
      DeleteProductEvent event, Emitter<AdminProductState> emit) async {
    emit(AdminProductLoading());
    try {
      await productRepository.deleteProduct(event.productId);
      emit(AdminProductDeletedSuccess());
    } catch (error) {
      emit(AdminProductError("Failed to delete product: ${error.toString()}"));
    }
  }

  // Handle Fetch All Products Event (for Admin)
  Future<void> _onFetchProducts(
      FetchAdminProductsEvent event, Emitter<AdminProductState> emit) async {
    emit(AdminProductLoading());
    try {
      final products = await productRepository.fetchAllProducts();
      emit(AdminProductsLoaded(
        products,
      ));
    } catch (error) {
      emit(AdminProductError("Failed to fetch products: ${error.toString()}"));
    }
  }
}
