import 'package:flutter/material.dart';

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
      body: const Center(
        child: Text('Sales Executive Account Details'),
      ),
    );
  }
}
