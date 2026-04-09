import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/AccountDetails/screens/admin_account_details_screen.dart';
import 'package:hotel_management_system/Admin/Agents/screens/admin_agents_screen.dart';
import 'package:hotel_management_system/Admin/BookingManagers/screens/admin_booking_managers_screen.dart';
import 'package:hotel_management_system/Admin/Bookings/screens/admin_bookings_screen.dart';
import 'package:hotel_management_system/Admin/Dashboard/screens/admin_dashboard_screen.dart';
import 'package:hotel_management_system/Admin/Hotels/screens/admin_hotels_screen.dart';
import 'package:hotel_management_system/Admin/Payments/screens/admin_payments_screen.dart';
import 'package:hotel_management_system/Admin/SalesExecutives/screens/admin_sales_executives_screen.dart';
import 'package:hotel_management_system/Authentication/Login/screens/login_screen.dart';
import 'package:hotel_management_system/api_service.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({
    super.key,
    required this.currentRoute,
  });

  final String currentRoute;

  static const String routeDashboard = 'dashboard';
  static const String routeAccountDetails = 'accountDetails';
  static const String routeBookingManagers = 'bookingManagers';
  static const String routeSalesExecutives = 'salesExecutives';
  static const String routeHotels = 'hotels';
  static const String routeAgents = 'agents';
  static const String routeBookings = 'bookings';
  static const String routePayments = 'payments';

  void _logout(BuildContext context) {
    Navigator.of(context).pop();
    ApiService.clearToken();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                UserAccountsDrawerHeader(
                  accountName: const Text('Admin User'),
                  accountEmail: const Text('admin@hotelagent.com'),
                  currentAccountPicture: const CircleAvatar(
                    backgroundImage: AssetImage('assets/logo.png'), // ✅ your logo
                    backgroundColor: Colors.white, // optional (good contrast)
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                _tile(
                  context: context,
                  title: 'Account Details',
                  icon: Icons.account_circle,
                  route: routeAccountDetails,
                  screen: const AdminAccountDetailsScreen(),
                ),
                const Divider(height: 1),
                _tile(
                  context: context,
                  title: 'Dashboard',
                  icon: Icons.dashboard,
                  route: routeDashboard,
                  screen: const AdminDashboardScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Booking Managers',
                  icon: Icons.group,
                  route: routeBookingManagers,
                  screen: const AdminBookingManagersScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Sales Executives',
                  icon: Icons.badge,
                  route: routeSalesExecutives,
                  screen: const AdminSalesExecutivesScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Hotels',
                  icon: Icons.hotel,
                  route: routeHotels,
                  screen: const AdminHotelsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Agents',
                  icon: Icons.support_agent,
                  route: routeAgents,
                  screen: const AdminAgentsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Bookings',
                  icon: Icons.book_online,
                  route: routeBookings,
                  screen: const AdminBookingsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Payments',
                  icon: Icons.payments,
                  route: routePayments,
                  screen: const AdminPaymentsScreen(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout'),
              onTap: () => _logout(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String route,
    required Widget screen,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: currentRoute == route,
      onTap: () {
        Navigator.of(context).pop();
        if (currentRoute == route) {
          return;
        }

        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => screen),
        );
      },
    );
  }
}
