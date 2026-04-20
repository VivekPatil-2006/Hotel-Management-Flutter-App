import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/services.dart';
import 'admin_sales_executives_screen.dart';

class AdminSalesExecutiveDetailsScreen extends StatelessWidget {
  const AdminSalesExecutiveDetailsScreen({
    super.key,
    required this.executive,
  });

  final SalesExecutive executive;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isSmallScreen = width < 600;
    final bool isMediumScreen = width >= 600 && width < 900;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const AdminSalesExecutivesScreen(),
              ),
            );
          },
        ),
        title: const Text('Executive Details'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'maps':
                  _openInMaps(context);
                  break;
                case 'copy_email':
                  _copyToClipboard(context, executive.email, 'Email copied');
                  break;
                case 'copy_phone':
                  _copyToClipboard(context, executive.phone, 'Phone copied');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'maps',
                child: ListTile(
                  leading: Icon(Icons.location_on),
                  title: Text('Open in Maps'),
                ),
              ),
              const PopupMenuItem(
                value: 'copy_email',
                child: ListTile(
                  leading: Icon(Icons.email),
                  title: Text('Copy Email'),
                ),
              ),
              const PopupMenuItem(
                value: 'copy_phone',
                child: ListTile(
                  leading: Icon(Icons.phone),
                  title: Text('Copy Phone'),
                ),
              ),
            ],
          )
        ],
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isMediumScreen ? 600 : 800,
            ),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// 🔹 HEADER
                    Row(
                      children: [
                        CircleAvatar(
                          radius: isSmallScreen ? 28 : 32,
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          foregroundImage: executive.profileImageUrl.trim().isNotEmpty
                              ? NetworkImage(executive.profileImageUrl.trim())
                              : null,
                          child: Text(
                            _initials(executive.name),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                executive.name,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 18 : 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                executive.designation.isEmpty
                                    ? 'Sales Executive'
                                    : executive.designation,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(executive.status),
                          backgroundColor: _getStatusColor(executive.status).withOpacity(0.1),
                        )
                      ],
                    ),

                    const SizedBox(height: 24),

                    /// 🔹 QUICK ACTIONS
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _quickBtn(
                              context,
                              icon: Icons.phone,
                              label: "Call",
                              color: Colors.green,
                              onTap: () => _call(context, executive.phone),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _quickBtn(
                              context,
                              icon: Icons.message,
                              label: "SMS",
                              color: Colors.blue,
                              onTap: () => _sms(context, executive.phone),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _quickBtn(
                              context,
                              icon: Icons.email,
                              label: "Email",
                              color: Colors.orange,
                              onTap: () => _email(context, executive.email),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// 🔹 DETAILS
                    _detail(context, "Email", executive.email, Icons.email, () => _email(context, executive.email)),
                    _detail(context, "Phone", executive.phone, Icons.phone, () => _call(context, executive.phone)),
                    _detail(context, "Region", executive.region, Icons.public, null),
                    _detail(context, "City", executive.city, Icons.location_city, null),
                    _detail(context, "Street", executive.street, Icons.location_on, null),

                    const SizedBox(height: 24),

                    /// 🔹 ACTION BUTTONS
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showOptions(context),
                            child: const Text("Contact Options"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _call(context, executive.phone),
                            child: const Text("Call Now"),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 QUICK BUTTON
  Widget _quickBtn(BuildContext context,
      {required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color),
          Text(label, style: TextStyle(color: color))
        ],
      ),
    );
  }

  /// 🔹 DETAIL ROW
  Widget _detail(BuildContext context, String label, String value,
      IconData icon, VoidCallback? onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value.isEmpty ? '-' : value),
      onTap: onTap,
    );
  }

  /// 🔹 FUNCTIONS
  Future<void> _call(BuildContext context, String phone) async {
    final Uri uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _sms(BuildContext context, String phone) async {
    final Uri uri = Uri(scheme: 'sms', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _email(BuildContext context, String email) async {
    final Uri uri = Uri(
      scheme: 'mailto',
      path: email,
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _openInMaps(BuildContext context) async {
    final query =
    Uri.encodeComponent('${executive.street}, ${executive.city}, ${executive.region}');
    final Uri uri =
    Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text("Call"),
            onTap: () => _call(context, executive.phone),
          ),
          ListTile(
            leading: const Icon(Icons.message),
            title: const Text("SMS"),
            onTap: () => _sms(context, executive.phone),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text("Email"),
            onTap: () => _email(context, executive.email),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _initials(String value) {
    final parts = value.split(' ');
    return parts.isNotEmpty
        ? parts.take(2).map((e) => e[0]).join().toUpperCase()
        : 'SE';
  }
}