import 'package:esewa_flutter_sdk/esewa_config.dart';
import 'package:esewa_flutter_sdk/esewa_payment.dart';
import 'package:fitsole_flutter/data/env/esewa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_event.dart';
import 'package:fitsole_flutter/presentation/screen/checkout/order_placed_page.dart';
import 'package:esewa_flutter_sdk/esewa_flutter_sdk.dart';
import 'package:esewa_flutter_sdk/esewa_payment_success_result.dart';
import 'package:fitsole_flutter/domain/models/CartItem.dart';

class Esewa {
  void pay(
    BuildContext context,
    String productId,
    String productName,
    String productPrice,
    List<CartItem> _cartItems,
    double _total,
    int _selectedAddressId,
    String _selectedPaymentMethod,
  ) {
    try {
      EsewaFlutterSdk.initPayment(
        esewaConfig: EsewaConfig(
          clientId: keSewaClientId,
          secretId: keSewaSecretKey,
          environment: Environment.test,
        ),
        esewaPayment: EsewaPayment(
          productId: productId,
          productName: productName,
          productPrice: productPrice,
          callbackUrl: '', // specify a valid callback URL if required
        ),
        onPaymentSuccess: (data) {
          BlocProvider.of<CheckoutBloc>(context).add(PlaceOrderEvent(
            addressId: _selectedAddressId,
            paymentMethod: _selectedPaymentMethod,
            cartItems: _cartItems,
            totalAmount: _total,
          ));
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderPlacedPage(
                cartItems: _cartItems,
                totalAmount: _total,
              ),
            ),
          );
          verify(data);
        },
        onPaymentFailure: (error) {
          _showFailureDialog(context, 'Payment Failed', error.errorMsg);
        },
        onPaymentCancellation: (error) {
          _showFailureDialog(context, 'Payment Cancelled',
              'The payment was cancelled by the user.');
        },
      );
    } catch (e) {
      print('Error initiating payment: $e');
    }
  }

  void verify(EsewaPaymentSuccessResult data) {
    print('Verifying Payment for product ID: ${data.productId}');
    // Add verification logic here, such as a request to your backend.
  }

  void _showFailureDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: ColorsFrave.backgroundColorFitsole,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red[400]),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: ColorsFrave.primaryColorFitsole,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          actions: <Widget>[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsFrave.primaryColorFitsole,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Close',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
