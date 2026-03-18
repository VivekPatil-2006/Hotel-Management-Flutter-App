import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';

class SalesExecutiveImportVisitReportScreen extends StatelessWidget {
  const SalesExecutiveImportVisitReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Import Visit Report'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeImportVisitReport,
      ),
      body: const Center(
        child: Text('Sales Executive Import Visit Report'),
      ),
    );
  }
}
