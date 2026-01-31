import 'package:fitsole_flutter/domain/models/CartItem.dart';

// Cart States
abstract class CartState {}

class CartInitialState extends CartState {}

class CartLoadingState extends CartState {}

class CartSuccessState extends CartState {
  final String message;

  CartSuccessState(this.message);
}

class CartLoadedState extends CartState {
  final List<CartItem> cartItems;

  CartLoadedState(this.cartItems);
}

class CartErrorState extends CartState {
  final String error;

  CartErrorState(this.error);
}
