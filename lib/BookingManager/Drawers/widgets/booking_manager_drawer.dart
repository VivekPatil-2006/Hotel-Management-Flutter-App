import 'package:flutter/material.dart';
import 'package:hotel_management_system/Authentication/Login/screens/login_screen.dart';
import 'package:hotel_management_system/BookingManager/Agents/screens/booking_manager_agents_screen.dart';
import 'package:hotel_management_system/BookingManager/Bookings/screens/booking_manager_bookings_screen.dart';
import 'package:hotel_management_system/BookingManager/Dashboard/screens/booking_manager_account_details_screen.dart';
import 'package:hotel_management_system/BookingManager/Dashboard/screens/booking_manager_dashboard_screen.dart';
import 'package:hotel_management_system/BookingManager/Hotels/screens/booking_manager_hotels_screen.dart';
import 'package:hotel_management_system/BookingManager/Payments/screens/booking_manager_payments_screen.dart';
import 'package:hotel_management_system/api_service.dart';

class BookingManagerDrawer extends StatelessWidget {
  const BookingManagerDrawer({
    super.key,
    required this.currentRoute,
  });

  final String currentRoute;

  static const String routeAccountDetails = 'accountDetails';
  static const String routeDashboard = 'dashboard';
  static const String routeHotels = 'hotels';
  static const String routeBookings = 'bookings';
  static const String routePayments = 'payments';
  static const String routeAgents = 'agents';

  void _logout(BuildContext context) {
    Navigator.of(context).pop();
    ApiService.clearToken();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _goTo(
    BuildContext context, {
    required String route,
    required Widget screen,
  }) {
    Navigator.of(context).pop();

    if (currentRoute == route) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => screen),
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
                const UserAccountsDrawerHeader(
                  accountName: Text('Booking Manager'),
                  accountEmail: Text('Manage your operations'),
                  currentAccountPicture: const CircleAvatar(
                    backgroundImage: AssetImage('assets/booking_manager.png'), // ✅ your logo
                    backgroundColor: Colors.white, // optional (good contrast)
                  ),
                ),
                _DrawerItem(
                  title: 'Account Details',
                  icon: Icons.account_circle_outlined,
                  selected: currentRoute == routeAccountDetails,
                  onTap: () => _goTo(
                    context,
                    route: routeAccountDetails,
                    screen: const BookingManagerAccountDetailsScreen(),
                  ),
                ),
                const Divider(height: 1),
                _DrawerItem(
                  title: 'Dashboard',
                  icon: Icons.dashboard_outlined,
                  selected: currentRoute == routeDashboard,
                  onTap: () => _goTo(
                    context,
                    route: routeDashboard,
                    screen: const BookingManagerDashboardScreen(),
                  ),
                ),
                _DrawerItem(
                  title: 'Hotels',
                  icon: Icons.hotel_outlined,
                  selected: currentRoute == routeHotels,
                  onTap: () => _goTo(
                    context,
                    route: routeHotels,
                    screen: const BookingManagerHotelsScreen(),
                  ),
                ),
                _DrawerItem(
                  title: 'Bookings',
                  icon: Icons.book_online_outlined,
                  selected: currentRoute == routeBookings,
                  onTap: () => _goTo(
                    context,
                    route: routeBookings,
                    screen: const BookingManagerBookingsScreen(),
                  ),
                ),
                _DrawerItem(
                  title: 'Payments',
                  icon: Icons.payments_outlined,
                  selected: currentRoute == routePayments,
                  onTap: () => _goTo(
                    context,
                    route: routePayments,
                    screen: const BookingManagerPaymentsScreen(),
                  ),
                ),
                _DrawerItem(
                  title: 'Agents',
                  icon: Icons.group_outlined,
                  selected: currentRoute == routeAgents,
                  onTap: () => _goTo(
                    context,
                    route: routeAgents,
                    screen: const BookingManagerAgentsScreen(),
                  ),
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
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
      selected: selected,
      onTap: onTap,
    );
  }
}
