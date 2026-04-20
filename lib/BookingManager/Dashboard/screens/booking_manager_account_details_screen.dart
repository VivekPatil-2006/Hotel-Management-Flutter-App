import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';
import 'package:hotel_management_system/common/profile/account_details_view.dart';
import 'package:hotel_management_system/common/profile/profile_service.dart';

class BookingManagerAccountDetailsScreen extends StatelessWidget {
  const BookingManagerAccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Details'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routeAccountDetails,
      ),
      body: const AccountDetailsView(
        role: UserAccountRole.bookingManager,
        roleLabel: 'Booking Manager',
        subtitle: 'Keep your booking manager profile up to date.',
      ),
    );
  }
}
