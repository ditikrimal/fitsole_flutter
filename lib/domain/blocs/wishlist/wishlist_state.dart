part of 'wishlist_bloc.dart';

abstract class WishlistState {}

class WishlistLoadingState extends WishlistState {}

class WishlistLoadedState extends WishlistState {
  final List<Product> wishlistItems;

  WishlistLoadedState(this.wishlistItems);
}

class WishlistSuccessState extends WishlistState {
  final String message;

  WishlistSuccessState(this.message);
}

class WishlistErrorState extends WishlistState {
  final String message;

  WishlistErrorState(this.message);
}
