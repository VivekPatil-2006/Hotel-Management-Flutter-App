import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For Clipboard
import 'package:url_launcher/url_launcher.dart';

import '../services/services.dart';
import 'admin_booking_managers_screen.dart';

class AdminBookingManagerDetailsScreen extends StatelessWidget {
  const AdminBookingManagerDetailsScreen({
    super.key,
    required this.manager,
  });

  final BookingManager manager;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isSmallScreen = width < 600;
    final bool isMediumScreen = width >= 600 && width < 900;
    final double textScale = MediaQuery.textScalerOf(context).scale(1);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const AdminBookingManagersScreen(),
              ),
            );
          },
        ),
        title: Text(
          'Manager Details',
          style: TextStyle(
            fontSize: isSmallScreen ? 18 * textScale : 20 * textScale,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (String value) {
              switch (value) {
                case 'share':
                  _shareContact(context);
                  break;
                case 'maps':
                  _openInMaps(context);
                  break;
                case 'copy_email':
                  _copyToClipboard(context, manager.email, 'Email copied to clipboard');
                  break;
                case 'copy_phone':
                  _copyToClipboard(context, manager.phone, 'Phone number copied to clipboard');
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'share',
                child: ListTile(
                  leading: Icon(Icons.share),
                  title: Text('Share Contact'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'maps',
                child: ListTile(
                  leading: Icon(Icons.location_on),
                  title: Text('Open in Maps'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'copy_email',
                child: ListTile(
                  leading: Icon(Icons.email),
                  title: Text('Copy Email'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'copy_phone',
                child: ListTile(
                  leading: Icon(Icons.phone),
                  title: Text('Copy Phone'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isMediumScreen ? 600 : 800,
                ),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Header Section
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            CircleAvatar(
                              radius: isSmallScreen ? 28 : 32,
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              foregroundImage: manager.profileImageUrl.trim().isNotEmpty
                                  ? NetworkImage(manager.profileImageUrl.trim())
                                  : null,
                              child: Text(
                                _initials(manager.name),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: isSmallScreen ? 16 : 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    manager.name,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontSize: isSmallScreen ? 18 : 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    manager.designation.isEmpty
                                        ? 'Booking Manager'
                                        : manager.designation,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: isSmallScreen ? 14 : 15,
                                      color: Colors.grey.shade600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isSmallScreen ? 8 : 12,
                                vertical: isSmallScreen ? 4 : 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(manager.status).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _getStatusColor(manager.status).withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                manager.status,
                                style: TextStyle(
                                  color: _getStatusColor(manager.status),
                                  fontWeight: FontWeight.w500,
                                  fontSize: isSmallScreen ? 11 : 12,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Contact Quick Actions
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade100),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quick Contact',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 14 : 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildQuickActionButton(
                                      context,
                                      icon: Icons.phone,
                                      label: 'Call',
                                      color: Colors.green,
                                      onTap: () => _makePhoneCall(context, manager.phone),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildQuickActionButton(
                                      context,
                                      icon: Icons.message,
                                      label: 'SMS',
                                      color: Colors.blue,
                                      onTap: () => _sendSMS(context, manager.phone),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildQuickActionButton(
                                      context,
                                      icon: Icons.email,
                                      label: 'Email',
                                      color: Colors.orange,
                                      onTap: () => _sendEmail(context, manager.email),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Details Section
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            children: [
                              _buildDetailRow(
                                context,
                                'Email',
                                manager.email,
                                Icons.email_outlined,
                                isSmallScreen,
                                onTap: () => _sendEmail(context, manager.email),
                              ),
                              _buildDivider(isSmallScreen),
                              _buildDetailRow(
                                context,
                                'Phone',
                                manager.phone,
                                Icons.phone_outlined,
                                isSmallScreen,
                                onTap: () => _showCallOptions(context, manager.phone),
                              ),
                              _buildDivider(isSmallScreen),
                              _buildDetailRow(
                                context,
                                'Region',
                                manager.region,
                                Icons.public_outlined,
                                isSmallScreen,
                              ),
                              _buildDivider(isSmallScreen),
                              _buildDetailRow(
                                context,
                                'City',
                                manager.city,
                                Icons.location_city_outlined,
                                isSmallScreen,
                              ),
                              _buildDivider(isSmallScreen),
                              _buildDetailRow(
                                context,
                                'Street',
                                manager.street,
                                Icons.streetview_outlined,
                                isSmallScreen,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _showContactOptions(context, manager),
                                icon: const Icon(Icons.contact_support_outlined),
                                label: Text(
                                  isSmallScreen ? 'Contact' : 'Contact Options',
                                  style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    vertical: isSmallScreen ? 12 : 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _makePhoneCall(context, manager.phone),
                                icon: const Icon(Icons.call_outlined),
                                label: Text(
                                  isSmallScreen ? 'Call' : 'Call Now',
                                  style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
                                ),
                                style: FilledButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    vertical: isSmallScreen ? 12 : 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActionButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onTap,
      }) {
    final bool isSmallScreen = MediaQuery.sizeOf(context).width < 600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: isSmallScreen ? 8 : 10,
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: isSmallScreen ? 20 : 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: isSmallScreen ? 11 : 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      bool isSmallScreen, {
        VoidCallback? onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isSmallScreen ? 8 : 12,
          horizontal: 4,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
              decoration: BoxDecoration(
                color: onTap != null
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: isSmallScreen ? 16 : 18,
                color: onTap != null
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade600,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.isEmpty ? '-' : value,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 15,
                      fontWeight: FontWeight.w500,
                      color: onTap != null
                          ? Theme.of(context).colorScheme.primary
                          : null,
                      decoration: onTap != null ? TextDecoration.underline : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.open_in_new,
                size: isSmallScreen ? 14 : 16,
                color: Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(bool isSmallScreen) {
    return Padding(
      padding: EdgeInsets.only(left: isSmallScreen ? 34 : 38),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey.shade200,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'on leave':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    final Uri telUri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      if (await canLaunchUrl(telUri)) {
        await launchUrl(telUri);
      } else {
        _showErrorDialog(context, 'Cannot make phone call', 'Device does not support phone calls');
      }
    } catch (e) {
      _showErrorDialog(context, 'Cannot make phone call', e.toString());
    }
  }

  void _showCallOptions(BuildContext context, String phoneNumber) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.phone, color: Colors.white),
                ),
                title: const Text('Call Now'),
                subtitle: Text(phoneNumber),
                onTap: () {
                  Navigator.pop(context);
                  _makePhoneCall(context, phoneNumber);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.message, color: Colors.white),
                ),
                title: const Text('Send SMS'),
                subtitle: Text(phoneNumber),
                onTap: () {
                  Navigator.pop(context);
                  _sendSMS(context, phoneNumber);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.purple,
                  child: Icon(Icons.copy, color: Colors.white),
                ),
                title: const Text('Copy Number'),
                subtitle: Text(phoneNumber),
                onTap: () {
                  Navigator.pop(context);
                  _copyToClipboard(context, phoneNumber, 'Phone number copied to clipboard');
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _sendSMS(BuildContext context, String phoneNumber) async {
    final Uri smsUri = Uri(scheme: 'sms', path: phoneNumber);

    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        _showErrorDialog(context, 'Cannot send SMS', 'Device does not support SMS');
      }
    } catch (e) {
      _showErrorDialog(context, 'Cannot send SMS', e.toString());
    }
  }

  Future<void> _sendEmail(BuildContext context, String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Regarding Booking Manager Account',
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        _showErrorDialog(context, 'Cannot send email', 'No email app found');
      }
    } catch (e) {
      _showErrorDialog(context, 'Cannot send email', e.toString());
    }
  }

  void _showContactOptions(BuildContext context, BookingManager manager) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.phone, color: Colors.white),
                ),
                title: const Text('Call'),
                subtitle: Text(manager.phone),
                trailing: const Icon(Icons.phone_enabled),
                onTap: () {
                  Navigator.pop(context);
                  _makePhoneCall(context, manager.phone);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.message, color: Colors.white),
                ),
                title: const Text('Send SMS'),
                subtitle: Text(manager.phone),
                trailing: const Icon(Icons.sms),
                onTap: () {
                  Navigator.pop(context);
                  _sendSMS(context, manager.phone);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.orange,
                  child: Icon(Icons.email, color: Colors.white),
                ),
                title: const Text('Send Email'),
                subtitle: Text(manager.email),
                trailing: const Icon(Icons.email),
                onTap: () {
                  Navigator.pop(context);
                  _sendEmail(context, manager.email);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openInMaps(BuildContext context) async {
    final query = Uri.encodeComponent('${manager.street}, ${manager.city}, ${manager.region}');
    final Uri mapsUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

    try {
      if (await canLaunchUrl(mapsUri)) {
        await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      _showErrorDialog(context, 'Cannot open maps', e.toString());
    }
  }

  void _shareContact(BuildContext context) {
    // This would typically use the share package
    // For now, show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share functionality would be implemented here')),
    );
  }

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _initials(String value) {
    final List<String> parts = value
        .split(' ')
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return 'BM';
    }

    final String first = parts.first[0];
    final String second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }
}