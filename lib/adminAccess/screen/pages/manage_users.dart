import 'package:flutter/material.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  _UserManagementPageState createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  String selectedRole = 'All';
  String selectedStatus = 'All';

  // Dummy user list for demonstration
  final List<Map<String, String>> users = [
    {
      'name': 'John Doe',
      'email': 'john@example.com',
      'role': 'Admin',
      'status': 'Active'
    },
    {
      'name': 'Jane Smith',
      'email': 'jane@example.com',
      'role': 'User',
    },
    // Add more users as needed
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.backgroundColorFitsole,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSearchAndFilterSection(),
            SizedBox(height: 16),
            Expanded(child: _buildUserList()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilterSection() {
    return Container(
      padding: EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Expanded(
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
          onChanged: (value) {
            // Implement search functionality if needed
          },
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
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
                      Text(
                        user['name']!,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(user['email']!,
                          style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 4),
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
