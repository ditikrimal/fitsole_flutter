part of 'wishlist_bloc.dart';

abstract class WishlistEvent {}

class ToggleWishlistEvent extends WishlistEvent {
  final int productId;

  ToggleWishlistEvent(this.productId);

  @override
  List<Object> get props => [productId];
}

class FetchWishlistItemsEvent extends WishlistEvent {}
