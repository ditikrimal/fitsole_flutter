import 'package:bloc/bloc.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_event.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_state.dart';
import 'package:fitsole_flutter/domain/services/checkout_services.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final CheckoutServices checkoutServices;

  CheckoutBloc(this.checkoutServices) : super(CheckoutInitial()) {
    on<PlaceOrderEvent>(_onPlaceOrder); // Event handler method
    on<FetchOrderEvent>(_onFetchOrder); // Event handler method
  }

  Future<void> _onPlaceOrder(
      PlaceOrderEvent event, Emitter<CheckoutState> emit) async {
    try {
      emit(CheckoutLoading());
      // Call the repository to place the order
      await checkoutServices.placeOrder(
        cartItems: event.cartItems,
        totalAmount: event.totalAmount,
        addressId: event.addressId,
        paymentMethod: event.paymentMethod,
      );
      emit(CheckoutSuccess()); // Emit success state when the order is placed
    } catch (error) {
      emit(CheckoutFailure(error.toString())); // Emit failure state on error
    }
  }

  Future<void> _onFetchOrder(
      FetchOrderEvent event, Emitter<CheckoutState> emit) async {
    try {
      emit(CheckoutLoading());
      // Call the repository to fetch the order
      final order = await checkoutServices.getOrders(event.userId);
      emit(AllOrdersLoaded(
          order)); // Emit success state when the order is fetched
    } catch (error) {
      emit(CheckoutFailure(error.toString())); // Emit failure state on error
    }
  }
}
