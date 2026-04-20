import 'package:flutter/material.dart';
import 'package:hotel_management_system/common/profile/account_details_view.dart';
import 'package:hotel_management_system/common/profile/profile_service.dart';

import '../../Drawer/widgets/admin_drawer.dart';

class AdminAccountDetailsScreen extends StatelessWidget {
  const AdminAccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Details'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeAccountDetails),
      body: const AccountDetailsView(
        role: UserAccountRole.admin,
        roleLabel: 'Admin',
        subtitle: 'Manage your profile, contact info, and photo.',
      ),
    );
  }
}
