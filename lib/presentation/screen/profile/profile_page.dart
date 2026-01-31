import 'package:fitsole_flutter/domain/blocs/checkout/checkout_bloc.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_event.dart';
import 'package:fitsole_flutter/domain/blocs/checkout/checkout_state.dart';
import 'package:fitsole_flutter/domain/models/order.dart';
import 'package:fitsole_flutter/presentation/screen/login/loading_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/manage_orders_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/profile_widgets.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/show_change_password_dialog.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/show_confirm_logout_dialog.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/show_edit_profile_dialog.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/manage_address_page.dart';
import 'package:fitsole_flutter/presentation/screen/profile/widgets/show_payment_methods_dialog.dart';
import 'package:flutter/material.dart';
import 'package:fitsole_flutter/domain/models/response/response_user.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

class ProfilePage extends StatefulWidget {
  ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? user = GlobalUser().user;
  List<Order>? userOrders;

  @override
  void initState() {
    super.initState();
    _fetchUserOrders();
  }

  void _fetchUserOrders() {
    BlocProvider.of<CheckoutBloc>(context)
        .add(FetchOrderEvent(userId: user!.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(context),
            SizedBox(height: 20),
            BlocBuilder<CheckoutBloc, CheckoutState>(
              builder: (context, state) {
                if (state is CheckoutLoading) {
                  return _buildShimmerOrderSection(); // Show shimmer while loading
                } else if (state is AllOrdersLoaded) {
                  userOrders = state.allOrders;
                  return userOrders != null && userOrders!.isNotEmpty
                      ? _buildLatestOrderSection(userOrders!.first)
                      : _buildNoOrdersSection();
                } else if (state is CheckoutFailure) {
                  return Center(
                      child: Text('Failed to load orders: ${state.error}'));
                }
                return Container();
              },
            ),
            _buildProfileOptions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 97,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.person,
                size: 100,
                color: Colors.grey.withOpacity(0.3),
              ),
            ),
          ),
          SizedBox(height: 10),
          Text(
            user!.fullName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.primaryColorFitsole,
            ),
          ),
          Text(
            user!.email,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestOrderSection(Order latestOrder) {
    return Card(
      color: const Color.fromARGB(255, 252, 252, 252),
      shadowColor: Colors.grey[200],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Your Latest Order",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: ColorsFrave.primaryColorFitsole,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ManageOrdersPage(
                          orders: userOrders!,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "View All",
                    style: TextStyle(
                      fontSize: 14,
                      color: ColorsFrave.primaryColorFitsole,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    latestOrder.orderItems.first.productImageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        latestOrder.orderItems.first.productName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ColorsFrave.primaryColorFitsole,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "\$${latestOrder.orderItems.first.price.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Status: ${latestOrder.status}",
                        style: TextStyle(
                          fontSize: 14,
                          color: const Color.fromARGB(255, 126, 126, 126),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerOrderSection() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        color: Colors.white,
        shadowColor: Colors.grey[200],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 15,
                    width: 100,
                    color: Colors.grey[300],
                  ),
                  Container(
                    height: 15,
                    width: 50,
                    color: Colors.grey[300],
                  ),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[300],
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 14,
                          width: double.infinity,
                          color: Colors.grey[300],
                        ),
                        SizedBox(height: 5),
                        Container(
                          height: 14,
                          width: 100,
                          color: Colors.grey[300],
                        ),
                        SizedBox(height: 5),
                        Container(
                          height: 14,
                          width: 150,
                          color: Colors.grey[300],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoOrdersSection() {
    return Center(
      child: Text(
        "No recent orders.",
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildProfileOptions(BuildContext context) {
    return Expanded(
      child: ListView(
        children: [
          buildProfileOption(
            icon: Icons.person,
            title: 'Edit Profile',
            onTap: () => showEditProfileDialog(context),
          ),
          buildProfileOption(
            icon: Icons.lock,
            title: 'Change Password',
            onTap: () => showChangePasswordDialog(context),
          ),
          buildProfileOption(
            icon: Icons.location_on,
            title: 'Manage Addresses',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ManageAddressesPage(),
              ),
            ),
          ),
          buildProfileOption(
            icon: Icons.payment,
            title: 'Payment Methods',
            onTap: () => showPaymentMethodsDialog(context),
          ),
          buildProfileOption(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              showConfirmLogoutDialog(context);
            },
            color: Colors.redAccent,
          ),
        ],
      ),
    );
  }
}
