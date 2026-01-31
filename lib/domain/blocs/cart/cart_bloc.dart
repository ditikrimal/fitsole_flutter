import 'package:fitsole_flutter/domain/blocs/cart/cart_event.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_state.dart';
import 'package:fitsole_flutter/domain/services/user_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final UserServices userServices;

  CartBloc(this.userServices) : super(CartLoadingState()) {
    on<FetchCartItemsEvent>((event, emit) async {
      try {
        final cartItems = await userServices.fetchCartItems();
        emit(CartLoadedState(
          cartItems,
        ));
      } catch (e) {
        print(e);
        emit(CartErrorState(e.toString()));
      }
    });

    on<AddToCartEvent>((event, emit) async {
      try {
        await userServices.addToCart(
            event.productId, event.quantity, event.size, event.color);
        add(FetchCartItemsEvent());
        emit(CartSuccessState('Product added to cart successfully'));
      } catch (e) {
        emit(CartErrorState(e.toString()));
      }
    });

    on<RemoveFromCartEvent>((event, emit) async {
      try {
        await userServices.removeFromCart(
            event.productId, event.size, event.color);
        add(FetchCartItemsEvent());
        emit(CartSuccessState(
          'Product removed from cart successfully',
        ));
      } catch (e) {
        emit(CartErrorState(e.toString()));
      }
    });
  }
}
