import 'package:fitsole_flutter/domain/blocs/cart/cart_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/cart/cart_state.dart';
import 'package:fitsole_flutter/presentation/helpers/helpers.dart';
import 'package:fitsole_flutter/presentation/screen/cart/widgets/cart_item.dart';
import 'package:fitsole_flutter/presentation/screen/checkout/checkout_page.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      appBar: AppBar(
        backgroundColor: ColorsFrave.backgroundColorFitsole,
        elevation: 0,
        title: Text(
          'My Cart'.toUpperCase(),
          style: TextStyle(
            color: ColorsFrave.primaryColorFitsole,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: ColorsFrave.primaryColorFitsole),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<CartBloc, CartState>(
                builder: (context, state) {
                  if (state is CartLoadingState) {
                    return Center(child: CircularProgressIndicator());
                  } else if (state is CartLoadedState) {
                    if (state.cartItems.isEmpty) {
                      return Column(
                        children: [
                          SizedBox(height: 150),
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 80,
                            color: Colors.grey.withOpacity(0.3),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Your cart is empty',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Add some items to your cart',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      );
                    }
                    return ListView.builder(
                      itemCount: state.cartItems.length,
                      itemBuilder: (context, index) {
                        final cartItem = state.cartItems[index];
                        return CartItemWidget(cartItem: cartItem);
                      },
                    );
                  } else if (state is CartErrorState) {
                    return Center(
                      child: Text(
                        'Failed to load cart items',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    );
                  }
                  return SizedBox.shrink();
                },
              ),
            ),
            _buildOrderSummary(
                context), // Add Order Summary and Checkout Button here
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (previous, current) => current is CartLoadedState,
      builder: (context, state) {
        if (state is CartLoadedState) {
          return OrderSummaryWidget(); // Extracted Order Summary Widget
        }
        return Container();
      },
    );
  }
}

class OrderSummaryWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      margin: EdgeInsets.only(top: 10, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTotalItems(context), // Separate widget for total items
          SizedBox(height: 10),
          _buildTotalPrice(context), // Separate widget for total price
          SizedBox(height: 20),
          _buildCheckoutButton(
              context), // Separate static widget for checkout button
        ],
      ),
    );
  }

  Widget _buildTotalItems(BuildContext context) {
    return BlocSelector<CartBloc, CartState, int>(
      selector: (state) {
        if (state is CartLoadedState) {
          return state.cartItems.fold<int>(
            0,
            (sum, item) => sum + item.quantity,
          );
        }
        return 0;
      },
      builder: (context, totalItems) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Items:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '$totalItems',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTotalPrice(BuildContext context) {
    return BlocSelector<CartBloc, CartState, double>(
      selector: (state) {
        if (state is CartLoadedState) {
          return state.cartItems.fold<double>(
            0,
            (sum, item) => sum + item.product.price * item.quantity,
          );
        }
        return 0.0;
      },
      builder: (context, totalPrice) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Price:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '\$${totalPrice.toStringAsFixed(2)}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCheckoutButton(
    BuildContext context,
  ) {
    return BlocSelector<CartBloc, CartState, bool>(
      selector: (state) {
        if (state is CartLoadedState) {
          return state
              .cartItems.isNotEmpty; // Check if there are items in the cart
        }
        return false;
      },
      builder: (context, hasItems) {
        return ElevatedButton(
          onPressed: hasItems
              ? () {
                  Navigator.of(context).push(routeSlide(page: CheckoutPage()));
                }
              : null, // Disable the button if there are no items in the cart
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            backgroundColor: hasItems
                ? ColorsFrave.primaryColorFitsole
                : Colors.grey, // Greyed out button if no items in cart
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'Proceed to Checkout',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
