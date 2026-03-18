import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_status_service.dart';

class SalesExecutiveMeetingStatusScreen extends StatefulWidget {
  const SalesExecutiveMeetingStatusScreen({super.key});

  @override
  State<SalesExecutiveMeetingStatusScreen> createState() =>
      _SalesExecutiveMeetingStatusScreenState();
}

class _SalesExecutiveMeetingStatusScreenState
    extends State<SalesExecutiveMeetingStatusScreen> {
  final SalesExecutiveMeetingStatusService _service =
      const SalesExecutiveMeetingStatusService();
  final TextEditingController _searchController = TextEditingController();

  List<MeetingStatusAgent> _agents = <MeetingStatusAgent>[];
  List<MeetingStatusItem> _meetings = <MeetingStatusItem>[];

  bool _loading = true;
  bool _actionLoading = false;

  static const List<String> _statusOptions = <String>[
    'pending',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _loadPageData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPageData() async {
    setState(() {
      _loading = true;
    });

    try {
      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        _service.getAgents(),
        _service.getMeetings(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _agents = results[0] as List<MeetingStatusAgent>;
        _meetings = results[1] as List<MeetingStatusItem>;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  List<MeetingStatusItem> get _filteredMeetings {
    final String query = _searchController.text.trim().toLowerCase();
    final List<MeetingStatusItem> sorted = <MeetingStatusItem>[
      ..._meetings,
    ]..sort((MeetingStatusItem a, MeetingStatusItem b) {
        return b.visitDate.compareTo(a.visitDate);
      });

    if (query.isEmpty) {
      return sorted;
    }

    return sorted.where((MeetingStatusItem meeting) {
      final String agentName = _agentName(meeting.agentId).toLowerCase();
      return meeting.id.toLowerCase().contains(query) ||
          meeting.city.toLowerCase().contains(query) ||
          meeting.contactPerson.toLowerCase().contains(query) ||
          meeting.status.toLowerCase().contains(query) ||
          agentName.contains(query);
    }).toList();
  }

  List<MeetingStatusItem> _groupedByStatus(String status) {
    return _filteredMeetings
        .where((MeetingStatusItem meeting) => meeting.status == status)
        .toList();
  }

  Future<void> _requestStatusChange(
    MeetingStatusItem meeting,
    String nextStatus,
  ) async {
    final String currentStatus = meeting.status;
    if (currentStatus == nextStatus) {
      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Status Change'),
          content: Text(
            'Change meeting status from ${_toTitle(currentStatus)} to ${_toTitle(nextStatus)}?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    setState(() {
      _actionLoading = true;
    });

    try {
      await _service.updateMeetingStatus(
        meetingId: meeting.id,
        status: nextStatus,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _meetings = _meetings.map((MeetingStatusItem item) {
          if (item.id == meeting.id) {
            return item.copyWith(status: nextStatus);
          }
          return item;
        }).toList();
      });

      _showSnack('Meeting status updated');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _actionLoading = false;
        });
      }
    }
  }

  String _agentName(String agentId) {
    if (agentId.trim().isEmpty) {
      return 'NA';
    }

    for (final MeetingStatusAgent agent in _agents) {
      if (agent.id == agentId) {
        return agent.name;
      }
    }

    return 'NA';
  }

  String _toTitle(String value) {
    if (value.isEmpty) {
      return value;
    }
    return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green.shade700;
      case 'cancelled':
        return Theme.of(context).colorScheme.error;
      default:
        return Colors.orange.shade700;
    }
  }

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Meeting Status'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingStatus,
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by agent, city, status...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadPageData,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      children: _statusOptions.map((String status) {
                        final List<MeetingStatusItem> items =
                            _groupedByStatus(status);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _statusColor(status)
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        _toTitle(status),
                                        style: TextStyle(
                                          color: _statusColor(status),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text('(${items.length})'),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (items.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Center(child: Text('No meetings')),
                                  )
                                else
                                  ...items.map((MeetingStatusItem meeting) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.grey.shade50,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            _agentName(meeting.agentId),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${meeting.visitDate} • ${meeting.city.isEmpty ? 'NA' : meeting.city} • ${meeting.contactPerson.isEmpty ? 'NA' : meeting.contactPerson}',
                                            style: TextStyle(
                                              color: Colors.grey.shade700,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          DropdownButtonFormField<String>(
                                            initialValue: meeting.status,
                                            isExpanded: true,
                                            decoration: const InputDecoration(
                                              border: OutlineInputBorder(),
                                              isDense: true,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                            ),
                                            items: _statusOptions
                                                .map(
                                                  (String option) =>
                                                      DropdownMenuItem<String>(
                                                    value: option,
                                                    child: Text(_toTitle(option)),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: _actionLoading
                                                ? null
                                                : (String? value) {
                                                    if (value == null) {
                                                      return;
                                                    }
                                                    _requestStatusChange(
                                                      meeting,
                                                      value,
                                                    );
                                                  },
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
