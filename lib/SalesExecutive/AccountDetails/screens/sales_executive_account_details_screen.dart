import 'package:flutter/material.dart';
import 'package:hotel_management_system/common/profile/account_details_view.dart';
import 'package:hotel_management_system/common/profile/profile_service.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';

class SalesExecutiveAccountDetailsScreen extends StatelessWidget {
  const SalesExecutiveAccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Account Details'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeAccountDetails,
      ),
      body: const AccountDetailsView(
        role: UserAccountRole.salesExecutive,
        roleLabel: 'Sales Manager',
        subtitle: 'Edit your profile, contact info, and profile photo.',
      ),
    );
  }
}
