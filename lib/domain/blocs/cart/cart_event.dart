abstract class CartEvent {}

class AddToCartEvent extends CartEvent {
  final int productId;
  final int quantity;
  final String size;
  final String color;

  AddToCartEvent(
    this.productId,
    this.quantity,
    this.size,
    this.color,
  );
}

class RemoveFromCartEvent extends CartEvent {
  final int productId;
  final String size;
  final String color;

  RemoveFromCartEvent(this.productId, this.size, this.color);
}

class FetchCartItemsEvent extends CartEvent {}
