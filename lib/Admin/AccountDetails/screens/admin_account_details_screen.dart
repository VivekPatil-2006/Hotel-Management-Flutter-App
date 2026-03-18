import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';

class AdminAccountDetailsScreen extends StatelessWidget {
  const AdminAccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Details')),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeAccountDetails),
      body: const Center(
        child: Text('Admin account details test'),
      ),
    );
  }
}
