import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Agents/screens/admin_agents_screen.dart';
import 'package:hotel_management_system/Admin/Agents/services/services.dart';

class AdminAgentDetailsScreen extends StatelessWidget {
  const AdminAgentDetailsScreen({
    super.key,
    required this.agent,
  });

  final AgentItem agent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const AdminAgentsScreen(),
              ),
            );
          },
        ),
        title: const Text('Agent Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Center(
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 46,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  foregroundImage: agent.profileImageUrl.trim().isNotEmpty
                      ? NetworkImage(agent.profileImageUrl.trim())
                      : null,
                  child: agent.profileImageUrl.trim().isEmpty
                      ? Text(
                          _initials(agent.agency),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _item('Agency', agent.agency),
                  _item('Contact Person', agent.contactPerson),
                  _item('Designation', agent.designation),
                  _item('Phone', agent.phone),
                  _item('Email', agent.email),
                  _item('Region', agent.region),
                  _item('City', agent.city),
                  _item('Street', agent.street),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }

  String _initials(String text) {
    final List<String> parts = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .toList();

    if (parts.isEmpty) {
      return 'AG';
    }

    return parts.map((String part) => part[0].toUpperCase()).join();
  }
}
