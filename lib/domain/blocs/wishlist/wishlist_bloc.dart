import 'package:fitsole_flutter/domain/models/Product.dart';
import 'package:fitsole_flutter/domain/services/user_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'wishlist_event.dart';
part 'wishlist_state.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final UserServices userServices;

  WishlistBloc(this.userServices) : super(WishlistLoadingState()) {
    on<FetchWishlistItemsEvent>((event, emit) async {
      try {
        final wishlistItems = await userServices.fetchWishlistItems();
        emit(WishlistLoadedState(wishlistItems));
      } catch (e) {
        emit(WishlistErrorState(e.toString()));
      }
    });

    on<ToggleWishlistEvent>((event, emit) async {
      print('Adding to wishlist');
      try {
        await userServices.ToggleWishList(event.productId);
        emit(WishlistSuccessState('Product added to wishlist'));
        add(FetchWishlistItemsEvent());
      } catch (e) {
        emit(WishlistErrorState(e.toString()));
      }
    });
  }
}
