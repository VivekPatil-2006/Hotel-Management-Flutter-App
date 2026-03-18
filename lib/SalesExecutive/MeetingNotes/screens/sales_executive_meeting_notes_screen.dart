import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_notes_service.dart';

class SalesExecutiveMeetingNotesScreen extends StatefulWidget {
  const SalesExecutiveMeetingNotesScreen({super.key});

  @override
  State<SalesExecutiveMeetingNotesScreen> createState() =>
      _SalesExecutiveMeetingNotesScreenState();
}

class _SalesExecutiveMeetingNotesScreenState
    extends State<SalesExecutiveMeetingNotesScreen> {
  final SalesExecutiveMeetingNotesService _service =
      const SalesExecutiveMeetingNotesService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _draftController = TextEditingController();

  List<MeetingNotesAgent> _agents = <MeetingNotesAgent>[];
  List<MeetingNotesItem> _meetings = <MeetingNotesItem>[];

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
    _draftController.dispose();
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
        _agents = results[0] as List<MeetingNotesAgent>;
        _meetings = results[1] as List<MeetingNotesItem>;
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

  List<MeetingNotesItem> get _filteredMeetings {
    final String query = _searchController.text.trim().toLowerCase();
    final List<MeetingNotesItem> sorted = <MeetingNotesItem>[
      ..._meetings,
    ]..sort((MeetingNotesItem a, MeetingNotesItem b) {
        return b.visitDate.compareTo(a.visitDate);
      });

    if (query.isEmpty) {
      return sorted;
    }

    return sorted.where((MeetingNotesItem meeting) {
      final String agent = _agentName(meeting.agentId).toLowerCase();

      return meeting.id.toLowerCase().contains(query) ||
          meeting.city.toLowerCase().contains(query) ||
          meeting.contactPerson.toLowerCase().contains(query) ||
          meeting.description.toLowerCase().contains(query) ||
          meeting.status.toLowerCase().contains(query) ||
          agent.contains(query);
    }).toList();
  }

  void _startEdit(MeetingNotesItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _draftController.text = meeting.description;
    });
  }

  Future<void> _saveNotes(MeetingNotesItem meeting) async {
    setState(() {
      _actionLoading = true;
    });

    try {
      final String nextDescription = _draftController.text;

      await _service.updateMeetingNotes(
        meetingId: meeting.id,
        description: nextDescription,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _meetings = _meetings.map((MeetingNotesItem item) {
          if (item.id == meeting.id) {
            return item.copyWith(description: nextDescription);
          }
          return item;
        }).toList();

        _editingId = null;
        _draftController.clear();
      });

      _showSnack('Meeting notes updated');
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

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _draftController.clear();
    });
  }

  String _agentName(String agentId) {
    if (agentId.trim().isEmpty) {
      return 'NA';
    }

    for (final MeetingNotesAgent agent in _agents) {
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
        title: const Text('Meeting Notes'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingNotes,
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
                hintText: 'Search by agent, city, status, note...',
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
                        final MeetingNotesItem meeting = _filteredMeetings[index];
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
                                        controller: _draftController,
                                        maxLines: 6,
                                        decoration: const InputDecoration(
                                          hintText: 'Enter meeting notes...',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: <Widget>[
                                          FilledButton.icon(
                                            onPressed: _actionLoading
                                                ? null
                                                : () => _saveNotes(meeting),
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
                                      constraints:
                                          const BoxConstraints(minHeight: 68),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                          style: BorderStyle.solid,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        meeting.description.trim().isEmpty
                                            ? 'Click to add meeting notes...'
                                            : meeting.description,
                                        style: TextStyle(
                                          color: meeting.description.trim().isEmpty
                                              ? Colors.grey.shade600
                                              : null,
                                          fontStyle: meeting.description.trim().isEmpty
                                              ? FontStyle.italic
                                              : FontStyle.normal,
                                        ),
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
