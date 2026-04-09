import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_action_points_service.dart';

class SalesExecutiveMeetingActionPointsScreen extends StatefulWidget {
  const SalesExecutiveMeetingActionPointsScreen({super.key});

  @override
  State<SalesExecutiveMeetingActionPointsScreen> createState() =>
      _SalesExecutiveMeetingActionPointsScreenState();
}

class _SalesExecutiveMeetingActionPointsScreenState
    extends State<SalesExecutiveMeetingActionPointsScreen> {
  final SalesExecutiveMeetingActionPointsService _service =
      const SalesExecutiveMeetingActionPointsService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _draftController = TextEditingController();
  final TextEditingController _draftAgendaController = TextEditingController();

  List<MeetingActionPointAgent> _agents = <MeetingActionPointAgent>[];
  List<MeetingActionPointItem> _meetings = <MeetingActionPointItem>[];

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
    _draftAgendaController.dispose();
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
        _agents = results[0] as List<MeetingActionPointAgent>;
        _meetings = results[1] as List<MeetingActionPointItem>;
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

  List<MeetingActionPointItem> get _filteredMeetings {
    final String query = _searchController.text.trim().toLowerCase();
    final List<MeetingActionPointItem> sorted = <MeetingActionPointItem>[
      ..._meetings,
    ]..sort((MeetingActionPointItem a, MeetingActionPointItem b) {
        return b.visitDate.compareTo(a.visitDate);
      });

    if (query.isEmpty) {
      return sorted;
    }

    return sorted.where((MeetingActionPointItem meeting) {
      final String agentName = _agentName(meeting.agentId).toLowerCase();
      final String hotelLabel = _hotelMeetingLabel(meeting).toLowerCase();

      return meeting.id.toLowerCase().contains(query) ||
          meeting.city.toLowerCase().contains(query) ||
          meeting.contactPerson.toLowerCase().contains(query) ||
          meeting.actionPoints.toLowerCase().contains(query) ||
          meeting.agenda.toLowerCase().contains(query) ||
          meeting.status.toLowerCase().contains(query) ||
          agentName.contains(query) ||
          hotelLabel.contains(query);
    }).toList();
  }

  void _startEdit(MeetingActionPointItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _draftController.text = meeting.actionPoints;
      _draftAgendaController.text = meeting.agenda;
    });
  }

  Future<void> _saveActionPoints(MeetingActionPointItem meeting) async {
    setState(() {
      _actionLoading = true;
    });

    try {
      final String nextActionPoints = _draftController.text;
      final String nextAgenda = _draftAgendaController.text;

      await _service.updateActionPoints(
        meetingId: meeting.id,
        actionPoints: nextActionPoints,
        agenda: nextAgenda,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _meetings = _meetings.map((MeetingActionPointItem item) {
          if (item.id == meeting.id) {
            return item.copyWith(
              actionPoints: nextActionPoints,
              agenda: nextAgenda,
            );
          }
          return item;
        }).toList();

        _editingId = null;
        _draftController.clear();
        _draftAgendaController.clear();
      });

      _showSnack('Meeting action points updated');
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
      _draftAgendaController.clear();
    });
  }

  String _agentName(String agentId) {
    if (agentId.trim().isEmpty) {
      return 'NA';
    }

    for (final MeetingActionPointAgent agent in _agents) {
      if (agent.id == agentId) {
        return agent.name;
      }
    }

    return 'NA';
  }

  String _hotelMeetingLabel(MeetingActionPointItem meeting) {
    final bool hasAgent = meeting.agentId.trim().isNotEmpty;
    final bool hasHotel = meeting.hotelId.trim().isNotEmpty;

    if (hasAgent && !hasHotel) {
      return 'Agent Meeting';
    }
    if (hasHotel && !hasAgent) {
      return 'Hotel Meeting';
    }
    return 'Unknown';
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

  List<MapEntry<String, String>> _parsedActionPoints(String raw) {
    final String value = raw.trim();
    if (value.isEmpty) {
      return <MapEntry<String, String>>[];
    }

    final List<MapEntry<String, String>> points = <MapEntry<String, String>>[];
    final List<String> chunks = value.split(';');

    for (final String chunk in chunks) {
      final String item = chunk.trim();
      if (item.isEmpty) {
        continue;
      }
      final int colonIndex = item.indexOf(':');
      if (colonIndex <= 0) {
        points.add(MapEntry<String, String>(item, ''));
      } else {
        points.add(
          MapEntry<String, String>(
            item.substring(0, colonIndex).trim(),
            item.substring(colonIndex + 1).trim(),
          ),
        );
      }
    }

    if (points.isNotEmpty) {
      return points;
    }

    return <MapEntry<String, String>>[MapEntry<String, String>(value, '')];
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
        title: const Text('Meeting Action Points'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingActionPoints,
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
                hintText: 'Search by agent, city, status, action point...',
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
                        final MeetingActionPointItem meeting =
                            _filteredMeetings[index];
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
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: <Widget>[
                                          Text(
                                            _agentName(meeting.agentId),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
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
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: Colors.grey.shade300,
                                              ),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              _hotelMeetingLabel(meeting),
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      meeting.visitDate.isEmpty ? 'NA' : meeting.visitDate,
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${meeting.city.isEmpty ? 'NA' : meeting.city} • ${meeting.contactPerson.isEmpty ? 'NA' : meeting.contactPerson}',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (_editingId == meeting.id)
                                  LayoutBuilder(
                                    builder: (BuildContext context, BoxConstraints constraints) {
                                      final bool compact = constraints.maxWidth < 820;
                                      final Widget actionEditor = Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[
                                            const Text(
                                              'Action Points:',
                                              style: TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            const SizedBox(height: 6),
                                            TextField(
                                              controller: _draftController,
                                              maxLines: 6,
                                              decoration: const InputDecoration(
                                                hintText: 'Enter action points',
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      final Widget agendaEditor = Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[
                                            const Text(
                                              'Agenda:',
                                              style: TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            const SizedBox(height: 6),
                                            TextField(
                                              controller: _draftAgendaController,
                                              maxLines: 6,
                                              decoration: const InputDecoration(
                                                hintText: 'Enter agenda',
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      return Column(
                                        children: <Widget>[
                                          if (compact) ...<Widget>[
                                            actionEditor,
                                            const SizedBox(height: 10),
                                            agendaEditor,
                                          ] else
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                actionEditor,
                                                const SizedBox(width: 10),
                                                agendaEditor,
                                              ],
                                            ),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: <Widget>[
                                              FilledButton.icon(
                                                onPressed: _actionLoading
                                                    ? null
                                                    : () => _saveActionPoints(meeting),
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
                                      );
                                    },
                                  )
                                else
                                  LayoutBuilder(
                                    builder: (BuildContext context, BoxConstraints constraints) {
                                      final bool compact = constraints.maxWidth < 820;
                                      final List<MapEntry<String, String>> parsed =
                                          _parsedActionPoints(meeting.actionPoints);

                                      final Widget actionView = Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[
                                            const Text(
                                              'Action Points:',
                                              style: TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            const SizedBox(height: 6),
                                            if (parsed.isEmpty)
                                              Text(
                                                'No action points',
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              )
                                            else
                                              ...parsed.map((MapEntry<String, String> entry) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(bottom: 4),
                                                  child: Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: <Widget>[
                                                      const Text('• '),
                                                      Expanded(
                                                        child: RichText(
                                                          text: TextSpan(
                                                            style: DefaultTextStyle.of(context).style,
                                                            children: <InlineSpan>[
                                                              TextSpan(
                                                                text: entry.key,
                                                                style: const TextStyle(
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                              if (entry.value.isNotEmpty)
                                                                TextSpan(text: ': ${entry.value}'),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }),
                                          ],
                                        ),
                                      );

                                      final Widget agendaView = Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: <Widget>[
                                            const Text(
                                              'Agenda:',
                                              style: TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              meeting.agenda.trim().isEmpty
                                                  ? 'No agenda provided'
                                                  : meeting.agenda,
                                              style: TextStyle(
                                                color: meeting.agenda.trim().isEmpty
                                                    ? Colors.grey.shade600
                                                    : null,
                                                fontStyle: meeting.agenda.trim().isEmpty
                                                    ? FontStyle.italic
                                                    : FontStyle.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          if (compact) ...<Widget>[
                                            actionView,
                                            const SizedBox(height: 10),
                                            agendaView,
                                          ] else
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                actionView,
                                                const SizedBox(width: 10),
                                                agendaView,
                                              ],
                                            ),
                                          const SizedBox(height: 8),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: FilledButton(
                                              onPressed: () => _startEdit(meeting),
                                              child: const Text('Edit'),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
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
