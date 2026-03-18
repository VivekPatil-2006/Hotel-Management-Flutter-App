import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';

class BookingManagerAccountDetailsScreen extends StatelessWidget {
  const BookingManagerAccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Account Details'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routeAccountDetails,
      ),
      body: const Center(
        child: Text('Booking Manager account details will be available here.'),
      ),
    );
  }
}
