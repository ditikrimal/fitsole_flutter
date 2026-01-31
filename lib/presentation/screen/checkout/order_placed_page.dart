import 'package:fitsole_flutter/presentation/screen/home/home.dart';
import 'package:flutter/material.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:fitsole_flutter/domain/models/CartItem.dart';

class OrderPlacedPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalAmount;

  const OrderPlacedPage({
    Key? key,
    required this.cartItems,
    required this.totalAmount,
  }) : super(key: key);

  @override
  _OrderPlacedPageState createState() => _OrderPlacedPageState();
}

class _OrderPlacedPageState extends State<OrderPlacedPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _truckAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize AnimationController
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    // Create a Tween animation to move the truck and the white container from left to right
    _truckAnimation = Tween<Offset>(
      begin: const Offset(-0.3, 0),
      end: const Offset(
          2.5, 0), // Moves the truck off the right side of the screen
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Start the truck animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      appBar: AppBar(
        backgroundColor: ColorsFrave.backgroundColorFitsole,
        elevation: 0,
        title: Text(
          'Order Placed'.toUpperCase(),
          style: TextStyle(
            color: ColorsFrave.primaryColorFitsole,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(height: 50), // Space above the animation

          // Stack containing the text, truck, and white container
          SizedBox(
            height: 150,
            width: double.infinity, // Takes up the full width
            child: Stack(
              alignment: Alignment.center, // Center the text and truck
              children: [
                // The text that is revealed when the truck moves
                Center(
                  child: Text(
                    'Your Order has been Placed!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: ColorsFrave.primaryColorFitsole,
                    ),
                  ),
                ),

                // Truck Animation and white container to hide text
                SlideTransition(
                  position: _truckAnimation,
                  child: Row(
                    children: [
                      // Truck image
                      Container(
                        color: ColorsFrave.backgroundColorFitsole,
                        child: Image.asset(
                          'assets/truck_icon.png', // Replace with your truck image
                          width: 100, // Adjust size as needed
                          color: ColorsFrave.primaryColorFitsole,
                        ),
                      ),
                      // White container that hides the text behind the truck
                      Container(
                        width: 500, // The long container that hides the text
                        height: 50, // Adjust based on the height of the text
                        color: Colors.white, // Same color as the background
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Text(
            'We are preparing it for shipment!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 30),

          // Modern Order Summary Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Card(
              color: Color.fromARGB(255, 251, 251, 251),
              elevation: 8,
              shadowColor: Colors.grey.withOpacity(0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ColorsFrave.primaryColorFitsole,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...widget.cartItems.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${item.product.name} x ${item.quantity}',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[800],
                              ),
                            ),
                            Text(
                              '\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 10),
                    Divider(color: Colors.grey[300]),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Delivery',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          '\$10.00',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ColorsFrave.primaryColorFitsole,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          '\$${widget.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ColorsFrave.primaryColorFitsole,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),

          // Gradient "Continue Shopping" Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => HomePage()));
              },
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                elevation: 10,
                backgroundColor: ColorsFrave.primaryColorFitsole,
              ),
              child: Text(
                'Continue Shopping',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
