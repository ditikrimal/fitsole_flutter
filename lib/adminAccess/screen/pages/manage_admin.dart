import 'package:fitsole_flutter/adminAccess/models/AdminUser.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_bloc.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_event.dart';
import 'package:fitsole_flutter/adminAccess/bloc/adminAuth/adminAuth_state.dart';

class AdminUserManagementPage extends StatefulWidget {
  const AdminUserManagementPage({super.key});

  @override
  _AdminUserManagementPageState createState() =>
      _AdminUserManagementPageState();
}

class _AdminUserManagementPageState extends State<AdminUserManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  String selectedRole = 'All';
  String selectedStatus = 'All';

  @override
  void initState() {
    super.initState();
    // Dispatch the RetrieveAdminEvent to load admin users on page load
    BlocProvider.of<AdminAuthBloc>(context).add(RetrieveAdminEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorsFrave.primaryColorFitsole,
        onPressed: _showCreateAdminDialog,
        child: Icon(Icons.add, color: Colors.white),
      ),
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSearchAndFilterSection(),
            SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<AdminAuthBloc, AdminAuthState>(
                builder: (context, state) {
                  if (state is AdminAuthLoading) {
                    return Center(child: CircularProgressIndicator());
                  } else if (state is AdminRetrieved) {
                    // Display list of retrieved admin users
                    return _buildUserList(state.adminUsers);
                  } else if (state is AdminAuthFailure) {
                    return Center(
                        child: Text('Failed to load users: ${state.error}'));
                  }
                  return Center(child: Text('No data available'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog for creating an admin
  void _showCreateAdminDialog() {
    final TextEditingController _usernameController = TextEditingController();
    final TextEditingController _passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return BlocListener<AdminAuthBloc, AdminAuthState>(
          listener: (context, state) {
            if (state is AdminAuthCreated) {
              Navigator.pop(context); // Close the dialog on success
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Admin Created Successfully!'),
                backgroundColor: Colors.green,
              ));
              BlocProvider.of<AdminAuthBloc>(context)
                  .add(RetrieveAdminEvent()); // Refresh list
            } else if (state is AdminAuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.error),
                backgroundColor: Colors.red,
              ));
            }
          },
          child: AlertDialog(
            title: Text(
              'Create New Admin',
              style: TextStyle(
                  color: ColorsFrave.primaryColorFitsole,
                  fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  obscureText: true,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () {
                  final username = _usernameController.text;
                  final password = _passwordController.text;
                  if (username.isNotEmpty && password.isNotEmpty) {
                    BlocProvider.of<AdminAuthBloc>(context).add(
                      CreateAdminEvent(username: username, password: password),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorsFrave.primaryColorFitsole,
                ),
                child: Text('Create Admin'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: 'Search by name or email',
          prefixIcon: Icon(Icons.search, color: Colors.grey),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildUserList(List<AdminUser> adminUsers) {
    return ListView.builder(
      itemCount: adminUsers.length,
      itemBuilder: (context, index) {
        final user = adminUsers[index];
        return Card(
          color: Colors.grey[200],
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 3,
          margin: EdgeInsets.symmetric(vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      ColorsFrave.primaryColorFitsole.withOpacity(0.1),
                  child: Icon(Icons.person,
                      color: ColorsFrave.primaryColorFitsole),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.username,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
                _buildActionButtons(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.edit, color: ColorsFrave.primaryColorFitsole),
          onPressed: () {
            // Add edit functionality
          },
        ),
        IconButton(
          icon: Icon(Icons.delete, color: Colors.red[400]),
          onPressed: () {
            // Add delete functionality with confirmation
          },
        ),
      ],
    );
  }
}
