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
  List<MeetingNotesHotel> _hotels = <MeetingNotesHotel>[];
  List<MeetingNotesItem> _meetings = <MeetingNotesItem>[];

  bool _loading = true;
  bool _actionLoading = false;
  String? _editingId;

  String _dateFilter = 'all';
  String _customFrom = '';
  String _customTo = '';
  String _entityFilter = 'all';
  String _statusFilter = 'all';

  static const List<String> _statusFilterOptions = <String>[
    'all',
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
        _service.getHotels(),
        _service.getMeetings(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _agents = results[0] as List<MeetingNotesAgent>;
        _hotels = results[1] as List<MeetingNotesHotel>;
        _meetings = results[2] as List<MeetingNotesItem>;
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
    Iterable<MeetingNotesItem> filtered = _meetings;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    if (_dateFilter == '7' || _dateFilter == '15') {
      final int days = _dateFilter == '7' ? 7 : 15;
      final DateTime from = today.subtract(Duration(days: days));
      filtered = filtered.where((MeetingNotesItem meeting) {
        final DateTime? visit = DateTime.tryParse(meeting.visitDate);
        return visit != null && !visit.isBefore(from);
      });
    } else if (_dateFilter == 'custom' &&
        _customFrom.trim().isNotEmpty &&
        _customTo.trim().isNotEmpty) {
      final DateTime? from = DateTime.tryParse(_customFrom);
      final DateTime? to = DateTime.tryParse(_customTo);
      if (from != null && to != null) {
        filtered = filtered.where((MeetingNotesItem meeting) {
          final DateTime? visit = DateTime.tryParse(meeting.visitDate);
          return visit != null && !visit.isBefore(from) && !visit.isAfter(to);
        });
      }
    }

    if (_entityFilter == 'agent') {
      filtered = filtered.where((MeetingNotesItem meeting) => meeting.agentId.isNotEmpty);
    } else if (_entityFilter == 'hotel') {
      filtered = filtered.where((MeetingNotesItem meeting) => meeting.hotelId.isNotEmpty);
    }

    if (_statusFilter != 'all') {
      filtered = filtered.where((MeetingNotesItem meeting) => meeting.status == _statusFilter);
    }

    final String query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((MeetingNotesItem meeting) {
        final String agentName = _agentName(meeting.agentId).toLowerCase();
        final String hotelName = _hotelName(meeting.hotelId).toLowerCase();
        final String haystack = <String>[
          meeting.id,
          meeting.visitDate,
          meeting.city,
          meeting.contactPerson,
          meeting.status,
          meeting.description,
          agentName,
          hotelName,
        ].join(' ').toLowerCase();
        return haystack.contains(query);
      });
    }

    final List<MeetingNotesItem> sorted = filtered.toList()
      ..sort((MeetingNotesItem a, MeetingNotesItem b) => b.visitDate.compareTo(a.visitDate));
    return sorted;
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

  Future<void> _selectCustomDate({required bool isStart}) async {
    final DateTime initialDate = DateTime.now();
    final DateTime firstDate = DateTime(initialDate.year - 5);
    final DateTime lastDate = DateTime(initialDate.year + 1);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked == null) {
      return;
    }

    setState(() {
      final String formatted = picked.toIso8601String().split('T').first;
      if (isStart) {
        _customFrom = formatted;
        if (_customTo.isNotEmpty && DateTime.parse(_customTo).isBefore(picked)) {
          _customTo = formatted;
        }
      } else {
        _customTo = formatted;
        if (_customFrom.isNotEmpty && DateTime.parse(_customFrom).isAfter(picked)) {
          _customFrom = formatted;
        }
      }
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

  String _hotelName(String hotelId) {
    if (hotelId.trim().isEmpty) {
      return 'NA';
    }

    for (final MeetingNotesHotel hotel in _hotels) {
      if (hotel.id == hotelId) {
        return hotel.name;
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

  Widget _buildSearchField() {
    final bool hasQuery = _searchController.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Search by agent, hotel, city, status, or notes...',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Filters',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _dateFilter,
                  decoration: const InputDecoration(
                    labelText: 'Date Range',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(value: 'all', child: Text('All Dates')),
                    DropdownMenuItem<String>(value: '7', child: Text('Last 7 Days')),
                    DropdownMenuItem<String>(value: '15', child: Text('Last 15 Days')),
                    DropdownMenuItem<String>(value: 'custom', child: Text('Custom Range')),
                  ],
                  onChanged: (String? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      _dateFilter = value;
                      if (value != 'custom') {
                        _customFrom = '';
                        _customTo = '';
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _entityFilter,
                  decoration: const InputDecoration(
                    labelText: 'Entity',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(value: 'all', child: Text('All Entities')),
                    DropdownMenuItem<String>(value: 'agent', child: Text('Agent Only')),
                    DropdownMenuItem<String>(value: 'hotel', child: Text('Hotel Only')),
                  ],
                  onChanged: (String? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() => _entityFilter = value);
                  },
                ),
              ),
            ],
          ),
          if (_dateFilter == 'custom') ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectCustomDate(isStart: true),
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(_customFrom.isEmpty ? 'From date' : _customFrom),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _customFrom.isEmpty ? null : () => _selectCustomDate(isStart: false),
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(_customTo.isEmpty ? 'To date' : _customTo),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _statusFilter,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: _statusFilterOptions
                      .map(
                        (String item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(_toTitle(item)),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value == null) {
                      return;
                    }
                    setState(() => _statusFilter = value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(MeetingNotesItem meeting) {
    if (_editingId == meeting.id) {
      return Column(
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
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              FilledButton.icon(
                onPressed: _actionLoading ? null : () => _saveNotes(meeting),
                icon: _actionLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save, size: 18),
                label: Text(_actionLoading ? 'Saving...' : 'Save'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _actionLoading ? null : _cancelEdit,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      );
    }

    final bool hasNotes = meeting.description.trim().isNotEmpty;
    return InkWell(
      onTap: () => _startEdit(meeting),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasNotes ? Colors.grey.shade300 : Colors.grey.shade400,
            style: hasNotes ? BorderStyle.solid : BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
          color: hasNotes ? null : Colors.grey.shade100,
        ),
        child: Text(
          hasNotes ? meeting.description : 'Click to add meeting notes...',
          style: TextStyle(
            color: hasNotes ? null : Colors.grey.shade600,
            fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildEntityAvatar(MeetingNotesItem meeting) {
    final String label = meeting.agentId.isNotEmpty
        ? _agentName(meeting.agentId)
        : _hotelName(meeting.hotelId);
    final String initials = label
        .split(' ')
        .where((String part) => part.trim().isNotEmpty)
        .take(2)
        .map((String part) => part[0])
        .join()
        .toUpperCase();

    final Color color = meeting.agentId.isNotEmpty
        ? Colors.green.shade100
        : Colors.blue.shade100;
    final Color foreground = meeting.agentId.isNotEmpty
        ? Colors.green.shade800
        : Colors.blue.shade800;

    return CircleAvatar(
      radius: 20,
      backgroundColor: color,
      child: Text(
        initials.isEmpty ? 'NA' : initials,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildMeetingCard(MeetingNotesItem meeting) {
    final ThemeData theme = Theme.of(context);
    final Color badgeColor = _statusColor(meeting.status);
    final String entityLabel;
    if (meeting.agentId.isNotEmpty && meeting.hotelId.isEmpty) {
      entityLabel = 'Agent';
    } else if (meeting.hotelId.isNotEmpty && meeting.agentId.isEmpty) {
      entityLabel = 'Hotel';
    } else {
      entityLabel = 'Entity';
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildEntityAvatar(meeting),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              meeting.agentId.isNotEmpty
                                  ? _agentName(meeting.agentId)
                                  : _hotelName(meeting.hotelId),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: badgeColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _toTitle(meeting.status),
                              style: TextStyle(
                                color: badgeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              entityLabel,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            meeting.visitDate.isEmpty ? 'NA' : meeting.visitDate,
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meeting.city.isEmpty ? 'NA' : meeting.city} • ${meeting.contactPerson.isEmpty ? 'NA' : meeting.contactPerson}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildNotesSection(meeting),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (BuildContext context, int index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: double.infinity,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 120,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.note_alt_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            'No meetings found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Adjust your search or filters to see more results.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
            textAlign: TextAlign.center,
          ),
        ],
      ),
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
      body: SafeArea(
        child: _loading
            ? _buildLoadingState()
            : RefreshIndicator(
                onRefresh: _loadPageData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: <Widget>[
                    SliverToBoxAdapter(child: _buildSearchField()),
                    SliverToBoxAdapter(child: _buildFilters(context)),
                    if (_filteredMeetings.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildEmptyState(),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                              final MeetingNotesItem meeting = _filteredMeetings[index];
                              return _buildMeetingCard(meeting);
                            },
                            childCount: _filteredMeetings.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
