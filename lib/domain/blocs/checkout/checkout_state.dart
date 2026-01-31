// checkout_state.dart
import 'package:fitsole_flutter/domain/models/order.dart';

abstract class CheckoutState {}

class CheckoutInitial extends CheckoutState {}

class CheckoutLoading extends CheckoutState {}

class CheckoutSuccess extends CheckoutState {}

class CheckoutFailure extends CheckoutState {
  final String error;

  CheckoutFailure(this.error);
}

class AllOrdersLoaded extends CheckoutState {
  final List<Order> allOrders;

  AllOrdersLoaded(this.allOrders);
}
