import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_follow_ups_service.dart';

class SalesExecutiveMeetingFollowUpsScreen extends StatefulWidget {
  const SalesExecutiveMeetingFollowUpsScreen({super.key});

  @override
  State<SalesExecutiveMeetingFollowUpsScreen> createState() =>
      _SalesExecutiveMeetingFollowUpsScreenState();
}

class _SalesExecutiveMeetingFollowUpsScreenState
    extends State<SalesExecutiveMeetingFollowUpsScreen> {
  final SalesExecutiveMeetingFollowUpsService _service =
      const SalesExecutiveMeetingFollowUpsService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _draftDateController = TextEditingController();
  final TextEditingController _draftRemarksController = TextEditingController();

  List<MeetingFollowUpAgent> _agents = <MeetingFollowUpAgent>[];
  List<MeetingFollowUpItem> _meetings = <MeetingFollowUpItem>[];

  bool _loading = true;
  bool _actionLoading = false;
  String? _editingId;

  @override
  void initState() {
    super.initState();
    _loadPageData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _draftDateController.dispose();
    _draftRemarksController.dispose();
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
        _agents = results[0] as List<MeetingFollowUpAgent>;
        _meetings = results[1] as List<MeetingFollowUpItem>;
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

  List<MeetingFollowUpItem> get _filteredMeetings {
    final String query = _searchController.text.trim().toLowerCase();
    final List<MeetingFollowUpItem> sorted = <MeetingFollowUpItem>[
      ..._meetings,
    ]..sort((MeetingFollowUpItem a, MeetingFollowUpItem b) {
        return b.visitDate.compareTo(a.visitDate);
      });

    if (query.isEmpty) {
      return sorted;
    }

    return sorted.where((MeetingFollowUpItem meeting) {
      final String agent = _agentName(meeting.agentId).toLowerCase();

      return meeting.id.toLowerCase().contains(query) ||
          meeting.city.toLowerCase().contains(query) ||
          meeting.contactPerson.toLowerCase().contains(query) ||
          meeting.nextFollowUpDate.toLowerCase().contains(query) ||
          meeting.remarks.toLowerCase().contains(query) ||
          meeting.status.toLowerCase().contains(query) ||
          agent.contains(query);
    }).toList();
  }

  void _startEdit(MeetingFollowUpItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _draftDateController.text = meeting.nextFollowUpDate;
      _draftRemarksController.text = meeting.remarks;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _draftDateController.clear();
      _draftRemarksController.clear();
    });
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime initialDate =
        DateTime.tryParse(_draftDateController.text) ?? now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }

    final String month = picked.month.toString().padLeft(2, '0');
    final String day = picked.day.toString().padLeft(2, '0');
    _draftDateController.text = '${picked.year}-$month-$day';

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _saveFollowUp(MeetingFollowUpItem meeting) async {
    setState(() {
      _actionLoading = true;
    });

    try {
      final String nextDate = _draftDateController.text;
      final String nextRemarks = _draftRemarksController.text;

      await _service.updateFollowUp(
        meetingId: meeting.id,
        nextFollowUpDate: nextDate,
        remarks: nextRemarks,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _meetings = _meetings.map((MeetingFollowUpItem item) {
          if (item.id == meeting.id) {
            return item.copyWith(
              nextFollowUpDate: nextDate,
              remarks: nextRemarks,
            );
          }
          return item;
        }).toList();

        _editingId = null;
        _draftDateController.clear();
        _draftRemarksController.clear();
      });

      _showSnack('Meeting follow up updated');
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

    for (final MeetingFollowUpAgent agent in _agents) {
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
        title: const Text('Meeting Follow Up'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingFollowUp,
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
                hintText: 'Search by agent, city, status, follow-up...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadPageData,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: _filteredMeetings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (BuildContext context, int index) {
                        final MeetingFollowUpItem meeting = _filteredMeetings[index];
                        final Color statusColor = _statusColor(meeting.status);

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
                                        _agentName(meeting.agentId),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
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
                                        _toTitle(meeting.status),
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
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
                                if (_editingId == meeting.id)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      TextField(
                                        controller: _draftDateController,
                                        readOnly: true,
                                        onTap: _pickDate,
                                        decoration: const InputDecoration(
                                          labelText: 'Next Follow-up Date',
                                          border: OutlineInputBorder(),
                                          suffixIcon: Icon(Icons.calendar_today),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: _draftRemarksController,
                                        maxLines: 4,
                                        decoration: const InputDecoration(
                                          labelText: 'Follow-up Remarks',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: <Widget>[
                                          FilledButton.icon(
                                            onPressed: _actionLoading
                                                ? null
                                                : () => _saveFollowUp(meeting),
                                            icon: const Icon(Icons.save),
                                            label: Text(
                                              _actionLoading ? 'Saving...' : 'Save',
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton(
                                            onPressed:
                                                _actionLoading ? null : _cancelEdit,
                                            child: const Text('Cancel'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                else
                                  InkWell(
                                    onTap: () => _startEdit(meeting),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          const Text(
                                            'Next Follow-up Date',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            meeting.nextFollowUpDate.trim().isEmpty
                                                ? 'NA'
                                                : meeting.nextFollowUpDate,
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Follow-up Remarks',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            meeting.remarks.trim().isEmpty
                                                ? 'Click to add follow-up remarks...'
                                                : meeting.remarks,
                                            style: TextStyle(
                                              color: meeting.remarks.trim().isEmpty
                                                  ? Colors.grey.shade600
                                                  : null,
                                              fontStyle: meeting.remarks.trim().isEmpty
                                                  ? FontStyle.italic
                                                  : FontStyle.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
