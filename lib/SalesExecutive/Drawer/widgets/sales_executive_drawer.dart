import 'package:flutter/material.dart';
import 'package:hotel_management_system/Authentication/Login/screens/login_screen.dart';
import 'package:hotel_management_system/api_service.dart';

import '../../AccountDetails/screens/sales_executive_account_details_screen.dart';
import '../../Agents/screens/sales_executive_agents_screen.dart';
import '../../Dashboard/screens/sales_executive_dashboard_screen.dart';
import '../../Hotels/screens/sales_executive_hotels_screen.dart';
import '../../ImportVisitReport/screens/sales_executive_import_visit_report_screen.dart';
import '../../MeetingActionPoints/screens/sales_executive_meeting_action_points_screen.dart';
import '../../MeetingFollowUps/screens/sales_executive_meeting_follow_ups_screen.dart';
import '../../MeetingFollowUps/screens/sales_executive_minutes_of_meeting_screen.dart';
import '../../MeetingFollowUps/screens/sales_executive_meeting_reports_screen.dart';
import '../../MeetingFollowUps/screens/sales_executive_business_analytics_screen.dart';
import '../../MeetingNotes/screens/sales_executive_meeting_notes_screen.dart';
import '../../MeetingStatus/screens/sales_executive_meeting_status_screen.dart';
import '../../Meetings/screens/sales_executive_meetings_screen.dart';

class SalesExecutiveDrawer extends StatelessWidget {
  const SalesExecutiveDrawer({
    super.key,
    required this.currentRoute,
  });

  final String currentRoute;

  static const String routeAccountDetails = 'accountDetails';
  static const String routeDashboard = 'dashboard';
  static const String routeAgents = 'agents';
  static const String routeHotels = 'hotels';
  static const String routeMeetings = 'meetings';
  static const String routeMeetingStatus = 'meetingStatus';
  static const String routeMeetingNotes = 'meetingNotes';
  static const String routeMeetingActionPoints = 'meetingActionPoints';
  static const String routeMeetingFollowUp = 'meetingFollowUp';
  static const String routeMinutesOfMeeting = 'minutesOfMeeting';
  static const String routeMeetingReports = 'meetingReports';
  static const String routeBusinessAnalytics = 'businessAnalytics';
  static const String routeImportVisitReport = 'importVisitReport';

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
                  accountName: const Text('Sales Executive'),
                  accountEmail: const Text('sales@hotelagent.com'),
                  currentAccountPicture: const CircleAvatar(
                    backgroundImage: AssetImage('assets/sales_executive.png'), // ✅ your logo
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
                  screen: const SalesExecutiveAccountDetailsScreen(),
                ),
                const Divider(height: 1),
                _tile(
                  context: context,
                  title: 'Dashboard',
                  icon: Icons.dashboard,
                  route: routeDashboard,
                  screen: const SalesExecutiveDashboardScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Agents List',
                  icon: Icons.group,
                  route: routeAgents,
                  screen: const SalesExecutiveAgentsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Hotels List',
                  icon: Icons.hotel,
                  route: routeHotels,
                  screen: const SalesExecutiveHotelsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Meetings',
                  icon: Icons.calendar_month,
                  route: routeMeetings,
                  screen: const SalesExecutiveMeetingsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Meeting Status',
                  icon: Icons.info_outline,
                  route: routeMeetingStatus,
                  screen: const SalesExecutiveMeetingStatusScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Meeting Notes',
                  icon: Icons.note_alt,
                  route: routeMeetingNotes,
                  screen: const SalesExecutiveMeetingNotesScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Meeting Action Points',
                  icon: Icons.task_alt,
                  route: routeMeetingActionPoints,
                  screen: const SalesExecutiveMeetingActionPointsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Meeting Follow Up',
                  icon: Icons.follow_the_signs,
                  route: routeMeetingFollowUp,
                  screen: const SalesExecutiveMeetingFollowUpsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Minutes of Meeting',
                  icon: Icons.record_voice_over,
                  route: routeMinutesOfMeeting,
                  screen: const SalesExecutiveMinutesOfMeetingScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Reports of Meeting',
                  icon: Icons.assessment_outlined,
                  route: routeMeetingReports,
                  screen: const SalesExecutiveMeetingReportsScreen(),
                ),
                _tile(
                  context: context,
                  title: 'Business Analytics',
                  icon: Icons.analytics_outlined,
                  route: routeBusinessAnalytics,
                  screen: const SalesExecutiveBusinessAnalyticsScreen(),
                ),
                // _tile(
                //   context: context,
                //   title: 'Import Visit Report',
                //   icon: Icons.upload_file,
                //   route: routeImportVisitReport,
                //   screen: const SalesExecutiveImportVisitReportScreen(),
                // ),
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
