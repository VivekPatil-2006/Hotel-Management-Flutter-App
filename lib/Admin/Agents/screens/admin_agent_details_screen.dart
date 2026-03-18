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
}
