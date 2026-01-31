import 'package:equatable/equatable.dart';
import 'package:fitsole_flutter/domain/models/CartItem.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

// Event to place an order
class PlaceOrderEvent extends CheckoutEvent {
  final List<CartItem> cartItems;
  final double totalAmount;
  final int addressId;
  final String paymentMethod;

  const PlaceOrderEvent({
    required this.cartItems,
    required this.totalAmount,
    required this.addressId,
    required this.paymentMethod,
  });

  @override
  List<Object?> get props => [cartItems, totalAmount, addressId, paymentMethod];
}

class FetchOrderEvent extends CheckoutEvent {
  final int userId;

  const FetchOrderEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}
