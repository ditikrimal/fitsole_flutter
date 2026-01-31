import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_bloc.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_event.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_state.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminProducts/adminProducts_bloc.dart';
import 'package:fitsole_flutter/adminAccess/screen/adminLogin.dart';
import 'package:fitsole_flutter/adminAccess/screen/pages/manage_admin.dart';
import 'package:fitsole_flutter/adminAccess/screen/pages/manage_products.dart';
import 'package:fitsole_flutter/adminAccess/screen/pages/manage_users.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminHomePage extends StatefulWidget {
  @override
  _AdminHomePageState createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 0; // Keeps track of the selected page

  @override
  void initState() {
    super.initState();
    // Fetch the products to count the total products
    BlocProvider.of<AdminProductsBloc>(context).add(FetchAdminProductsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdminAuthBloc, AdminAuthState>(
      listener: (context, state) {
        if (state is AdminAuthLoggedOut) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => AdminLoginPage()),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Colors.white,
          toolbarHeight: MediaQuery.of(context).size.height * 0.1,
          title: Row(
            children: [
              Icon(
                _selectedIndex == 0
                    ? Icons.dashboard
                    : _selectedIndex == 1
                        ? Icons.shopping_bag
                        : _selectedIndex == 2
                            ? Icons.list_alt
                            : Icons.people,
                color: Colors.black,
              ),
              SizedBox(width: 10),
              Text(
                  _selectedIndex == 0
                      ? 'Dashboard'
                      : _selectedIndex == 1
                          ? 'Manage Products'
                          : _selectedIndex == 2
                              ? 'Manage Orders'
                              : _selectedIndex == 3
                                  ? 'User Management'
                                  : 'Admin Management',
                  style: TextStyle(color: Colors.black, fontSize: 22)),
            ],
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        drawer: _buildDrawer(context),
        body: _buildBody(), // Displays the content based on selected index
      ),
    );
  }

  // Drawer for navigation
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.black,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.admin_panel_settings_rounded,
                    size: 50,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            icon: Icons.dashboard,
            text: 'Dashboard',
            index: 0,
          ),
          _buildDrawerItem(
            icon: Icons.shopping_bag,
            text: 'Manage Products',
            index: 1,
          ),
          _buildDrawerItem(
            icon: Icons.list_alt,
            text: 'Manage Orders',
            index: 2,
          ),
          _buildDrawerItem(
            icon: Icons.people,
            text: 'User Management',
            index: 3,
          ),
          _buildDrawerItem(
            icon: Icons.settings,
            text: 'Admin Management',
            index: 4,
          ),
          Divider(),
          _buildDrawerItem(
            icon: Icons.logout,
            text: 'Logout',
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return IndexedStack(
      index: _selectedIndex,
      children: [
        _buildDashboardPage(),
        ManageAdminProductsPage(),
        _buildOrdersPage(),
        UserManagementPage(),
        AdminUserManagementPage(),
      ],
    );
  }

  // Dashboard Page
  Widget _buildDashboardPage() {
    return Container(
      height: double.infinity,
      color: Colors.white,
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20.0),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              SizedBox(height: 20),
              _buildModernStatCards(), // Modern stat cards
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersPage() {
    return Center(
      child: Text(
        'Orders Page',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildUserManagementPage() {
    return Center(
      child: Text(
        'User Management Page',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildAdminManagementPage() {
    return Center(
      child: Text(
        'Admin Management Page',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  // Stat Cards with dynamic product count
  Widget _buildModernStatCards() {
    return BlocBuilder<AdminProductsBloc, AdminProductState>(
      builder: (context, state) {
        int totalProducts = 0;

        if (state is AdminProductsLoaded) {
          totalProducts = state.products.length;
        }

        return Container(
          height: 370,
          child: Column(
            children: [
              Row(
                children: [
                  _buildModernStatCard(
                      'Total Products',
                      totalProducts.toString(),
                      Icons.shopping_bag,
                      Colors.blue),
                  SizedBox(width: 5),
                  _buildModernStatCard('Total Revenue', '\$5000',
                      Icons.attach_money, Colors.red),
                ],
              ),
              SizedBox(height: 5),
              Row(
                children: [
                  _buildModernStatCard(
                      'Total Orders', '300', Icons.list_alt, Colors.orange),
                  SizedBox(width: 5),
                  _buildModernStatCard(
                      'Total Users', '250', Icons.people, Colors.green),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernStatCard(
      String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        color: Colors.grey[50],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(icon, size: 22, color: color),
                  ),
                  Spacer(),
                  title == 'Total Revenue'
                      ? Text('This Month',
                          style: TextStyle(fontSize: 14, color: Colors.black87))
                      : Text('')
                ],
              ),
              SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Sales Performance',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text('Sales chart goes here')),
        ),
        SizedBox(height: 20),
        Text(
          'User Growth',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text('User growth chart goes here')),
        ),
      ],
    );
  }

  // Drawer item that updates the index
  Widget _buildDrawerItem({
    required IconData icon,
    required String text,
    int? index,
    GestureTapCallback? onTap,
  }) {
    return ListTile(
      title: Row(
        children: <Widget>[
          Icon(icon),
          Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: Text(text),
          ),
        ],
      ),
      onTap: onTap ??
          () {
            setState(() {
              _selectedIndex = index ?? 0; // Update the selected index
            });
            Navigator.of(context).pop(); // Close the drawer
          },
    );
  }

  void _logout(BuildContext context) {
    showConfirmLogoutDialog(context);
  }

  Future<bool?> showConfirmLogoutDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 50,
                  color: ColorsFrave.primaryColorFitsole,
                ),
                SizedBox(height: 20),
                Text(
                  'Logout from Admin Dashboard?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColorsFrave.primaryColorFitsole,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Text(
                  'Are you sure you want to logout from Admin Dashboard?',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        BlocProvider.of<AdminAuthBloc>(context)
                            .add(LogoutAdminEvent());
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Dashboard Header with subtitle
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dashboard Overview',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 5),
        Text(
          'Manage all your products, orders, and users',
          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
        ),
      ],
    );
  }
}
