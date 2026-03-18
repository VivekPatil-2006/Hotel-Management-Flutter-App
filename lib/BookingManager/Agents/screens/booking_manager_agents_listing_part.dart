import 'package:flutter/material.dart';

import '../services/booking_manager_agents_service.dart';

class BookingManagerAgentsListingPart extends StatelessWidget {
  const BookingManagerAgentsListingPart({
    super.key,
    required this.agents,
    required this.saving,
    required this.onSearchChanged,
    required this.onAddAgent,
    required this.onEditAgent,
    required this.onDeleteAgent,
  });

  final List<BookingManagerAgent> agents;
  final bool saving;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAddAgent;
  final ValueChanged<BookingManagerAgent> onEditAgent;
  final ValueChanged<BookingManagerAgent> onDeleteAgent;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search agents by agency or city',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: saving ? null : onAddAgent,
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (saving)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(),
          ),
        Text(
          'Total Agents: ${agents.length}',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (agents.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No agents found'),
            ),
          )
        else
          ...agents.map(
            (BookingManagerAgent agent) => _AgentCard(
              agent: agent,
              saving: saving,
              onEdit: onEditAgent,
              onDelete: onDeleteAgent,
            ),
          ),
      ],
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.agent,
    required this.saving,
    required this.onEdit,
    required this.onDelete,
  });

  final BookingManagerAgent agent;
  final bool saving;
  final ValueChanged<BookingManagerAgent> onEdit;
  final ValueChanged<BookingManagerAgent> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    agent.agency.isEmpty ? 'N/A' : agent.agency,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('City: ${agent.city.isEmpty ? 'N/A' : agent.city}'),
            Text('Region: ${agent.region.isEmpty ? 'N/A' : agent.region}'),
            Text('Street: ${agent.street.isEmpty ? 'N/A' : agent.street}'),
            const SizedBox(height: 8),
            Text(
              'Contact: ${agent.contactPerson.isEmpty ? 'N/A' : agent.contactPerson}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Phone: ${agent.phone.isEmpty ? 'N/A' : agent.phone}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Designation: ${agent.designation.isEmpty ? 'N/A' : agent.designation}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Email: ${agent.email.isEmpty ? 'N/A' : agent.email}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: saving ? null : () => onEdit(agent),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: saving ? null : () => onDelete(agent),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
