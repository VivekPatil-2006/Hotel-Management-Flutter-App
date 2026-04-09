import 'package:flutter/material.dart';

import '../services/sales_executive_meetings_service.dart';

class SalesExecutiveMeetingsListingPart extends StatelessWidget {
  const SalesExecutiveMeetingsListingPart({
    super.key,
    required this.meetings,
    required this.loading,
    required this.searchController,
    required this.onSearchChanged,
    required this.dateFilter,
    required this.customFrom,
    required this.customTo,
    required this.entityFilter,
    required this.onDateFilterChanged,
    required this.onCustomFromChanged,
    required this.onCustomToChanged,
    required this.onEntityFilterChanged,
    required this.onAddMeeting,
    required this.onEditMeeting,
    required this.onDeleteMeeting,
    required this.onViewDetails,
    required this.onRefresh,
    required this.agents,
    required this.hotels,
    required this.actionLoading,
  });

  final List<SalesExecutiveMeeting> meetings;
  final bool loading;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final String dateFilter;
  final String customFrom;
  final String customTo;
  final String entityFilter;
  final ValueChanged<String> onDateFilterChanged;
  final ValueChanged<String> onCustomFromChanged;
  final ValueChanged<String> onCustomToChanged;
  final ValueChanged<String> onEntityFilterChanged;
  final VoidCallback onAddMeeting;
  final Function(SalesExecutiveMeeting) onEditMeeting;
  final Function(SalesExecutiveMeeting) onDeleteMeeting;
  final Function(SalesExecutiveMeeting) onViewDetails;
  final Future<void> Function() onRefresh;
  final List<SalesExecutiveLookupItem> agents;
  final List<SalesExecutiveLookupItem> hotels;
  final bool actionLoading;

  String _lookupLabel(List<SalesExecutiveLookupItem> items, String id) {
    if (id.trim().isEmpty) {
      return 'NA';
    }
    for (final SalesExecutiveLookupItem item in items) {
      if (item.id == id) {
        return item.label;
      }
    }
    return 'NA';
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.shade700;
      case 'cancelled':
        return Theme.of(context).colorScheme.error;
      default:
        return Colors.orange.shade700;
    }
  }

  Widget _infoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _dateField({
    required String value,
    required String label,
    required ValueChanged<String> onChanged,
  }) {
    return Expanded(
      child: TextField(
        controller: TextEditingController(text: value),
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
          isDense: true,
        ),
        onTap: () async {
          final DateTime now = DateTime.now();
          final DateTime initial = DateTime.tryParse(value) ?? now;
          final DateTime? picked = await showDatePicker(
            context: navigatorKey.currentContext!,
            initialDate: initial,
            firstDate: DateTime(now.year - 5),
            lastDate: DateTime(now.year + 5),
          );
          if (picked == null) {
            return;
          }
          final String month = picked.month.toString().padLeft(2, '0');
          final String day = picked.day.toString().padLeft(2, '0');
          onChanged('${picked.year}-$month-$day');
        },
      ),
    );
  }

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final String query = searchController.text.trim();

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: <Widget>[
              TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search by city, agent, hotel or id...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  const Text('Date: '),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: dateFilter,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem<String>(value: 'all', child: Text('All Dates')),
                        DropdownMenuItem<String>(value: '7', child: Text('Last 7 Days')),
                        DropdownMenuItem<String>(value: '15', child: Text('Last 15 Days')),
                        DropdownMenuItem<String>(value: 'custom', child: Text('Custom Range')),
                      ],
                      onChanged: (String? value) => onDateFilterChanged(value ?? 'all'),
                    ),
                  ),
                ],
              ),
              if (dateFilter == 'custom') ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        readOnly: true,
                        controller: TextEditingController(text: customFrom),
                        decoration: const InputDecoration(
                          labelText: 'From',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onTap: () async {
                          final DateTime now = DateTime.now();
                          final DateTime initial = DateTime.tryParse(customFrom) ?? now;
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: initial,
                            firstDate: DateTime(now.year - 5),
                            lastDate: DateTime(now.year + 5),
                          );
                          if (picked == null) return;
                          final String month = picked.month.toString().padLeft(2, '0');
                          final String day = picked.day.toString().padLeft(2, '0');
                          onCustomFromChanged('${picked.year}-$month-$day');
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        readOnly: true,
                        controller: TextEditingController(text: customTo),
                        decoration: const InputDecoration(
                          labelText: 'To',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onTap: () async {
                          final DateTime now = DateTime.now();
                          final DateTime initial = DateTime.tryParse(customTo) ?? now;
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: initial,
                            firstDate: DateTime(now.year - 5),
                            lastDate: DateTime(now.year + 5),
                          );
                          if (picked == null) return;
                          final String month = picked.month.toString().padLeft(2, '0');
                          final String day = picked.day.toString().padLeft(2, '0');
                          onCustomToChanged('${picked.year}-$month-$day');
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  const Text('Entity: '),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: entityFilter,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem<String>(value: 'all', child: Text('All Entities')),
                        DropdownMenuItem<String>(value: 'agent', child: Text('Agent Only')),
                        DropdownMenuItem<String>(value: 'hotel', child: Text('Hotel Only')),
                      ],
                      onChanged: (String? value) => onEntityFilterChanged(value ?? 'all'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : meetings.isEmpty
                  ? const Center(child: Text('No meetings found'))
                  : RefreshIndicator(
                      onRefresh: onRefresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: meetings.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final SalesExecutiveMeeting meeting = meetings[index];
                          final Color statusColor = _statusColor(context, meeting.status);
                          final String primaryName = meeting.agentId.isNotEmpty
                              ? _lookupLabel(agents, meeting.agentId)
                              : _lookupLabel(hotels, meeting.hotelId);

                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onViewDetails(meeting),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                primaryName,
                                                style: Theme.of(context).textTheme.titleMedium,
                                              ),
                                              const SizedBox(height: 6),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 6,
                                                children: <Widget>[
                                                  _infoChip(meeting.visitDate.isEmpty ? 'NA' : meeting.visitDate),
                                                  _infoChip(meeting.city.isEmpty ? 'NA' : meeting.city),
                                                  _infoChip(
                                                    meeting.contactPerson.isEmpty
                                                        ? 'NA'
                                                        : meeting.contactPerson,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            meeting.status.isEmpty ? 'pending' : meeting.status,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text('Hotel: ${_lookupLabel(hotels, meeting.hotelId)}'),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Interest: ${meeting.agentInterestLevel.isEmpty ? 'NA' : meeting.agentInterestLevel} • Next Follow-up: ${meeting.nextFollowUpDate.isEmpty ? 'Not set' : meeting.nextFollowUpDate}',
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Expected RN: ${meeting.expectedRoomNight.isEmpty ? 'NA' : meeting.expectedRoomNight}',
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Agenda: ${meeting.agendaOfMeeting.isEmpty ? 'NA' : meeting.agendaOfMeeting} • Action Points: ${meeting.keyDiscussionPoints.isEmpty ? 'NA' : meeting.keyDiscussionPoints}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Wrap(
                                        spacing: 4,
                                        children: <Widget>[
                                          IconButton(
                                            onPressed: actionLoading
                                                ? null
                                                : () => onEditMeeting(meeting),
                                            icon: const Icon(Icons.edit_outlined),
                                            tooltip: 'Edit',
                                          ),
                                          IconButton(
                                            onPressed: actionLoading
                                                ? null
                                                : () => onDeleteMeeting(meeting),
                                            icon: const Icon(Icons.delete_outline),
                                            tooltip: 'Delete',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}
