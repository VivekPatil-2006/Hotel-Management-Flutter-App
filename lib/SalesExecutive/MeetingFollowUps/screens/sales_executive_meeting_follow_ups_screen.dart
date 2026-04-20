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
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  List<MeetingFollowUpAgent> _agents = <MeetingFollowUpAgent>[];
  List<MeetingFollowUpHotel> _hotels = <MeetingFollowUpHotel>[];
  List<MeetingFollowUpItem> _meetings = <MeetingFollowUpItem>[];

  bool _loading = true;
  bool _saving = false;
  String? _editingId;

  String _dateFilter = 'all';
  String _entityFilter = 'all';
  String _statusFilter = 'all';
  String _customFrom = '';
  String _customTo = '';

  static const List<String> _statusOptions = <String>[
    'all',
    'pending',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dateController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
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
        _agents = results[0] as List<MeetingFollowUpAgent>;
        _hotels = results[1] as List<MeetingFollowUpHotel>;
        _meetings = results[2] as List<MeetingFollowUpItem>;
      });
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<MeetingFollowUpItem> get _filteredMeetings {
    Iterable<MeetingFollowUpItem> filtered = _meetings;
    final DateTime today = DateTime.now();

    if (_dateFilter == '7' || _dateFilter == '15') {
      final int days = _dateFilter == '7' ? 7 : 15;
      final DateTime from = today.subtract(Duration(days: days));
      filtered = filtered.where((MeetingFollowUpItem meeting) {
        final DateTime? visit = DateTime.tryParse(meeting.visitDate);
        return visit != null && !visit.isBefore(from);
      });
    } else if (_dateFilter == 'custom' &&
        _customFrom.trim().isNotEmpty &&
        _customTo.trim().isNotEmpty) {
      final DateTime? from = DateTime.tryParse(_customFrom);
      final DateTime? to = DateTime.tryParse(_customTo);
      if (from != null && to != null) {
        filtered = filtered.where((MeetingFollowUpItem meeting) {
          final DateTime? visit = DateTime.tryParse(meeting.visitDate);
          return visit != null && !visit.isBefore(from) && !visit.isAfter(to);
        });
      }
    }

    if (_entityFilter == 'agent') {
      filtered =
          filtered.where((MeetingFollowUpItem meeting) => meeting.agentId.isNotEmpty);
    } else if (_entityFilter == 'hotel') {
      filtered =
          filtered.where((MeetingFollowUpItem meeting) => meeting.hotelId.isNotEmpty);
    }

    if (_statusFilter != 'all') {
      filtered =
          filtered.where((MeetingFollowUpItem meeting) => meeting.status == _statusFilter);
    }

    final String query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((MeetingFollowUpItem meeting) {
        final String agent = _agentName(meeting.agentId).toLowerCase();
        final String hotel = _hotelName(meeting.hotelId).toLowerCase();
        final String haystack = <String>[
          meeting.id,
          meeting.visitDate,
          meeting.city,
          meeting.contactPerson,
          meeting.nextFollowUpDate,
          meeting.remarks,
          meeting.status,
          agent,
          hotel,
        ].join(' ').toLowerCase();
        return haystack.contains(query);
      });
    }

    final List<MeetingFollowUpItem> sorted = filtered.toList()
      ..sort((MeetingFollowUpItem a, MeetingFollowUpItem b) =>
          b.visitDate.compareTo(a.visitDate));
    return sorted;
  }

  Map<String, int> get _statusSummary {
    final Map<String, int> summary = <String, int>{
      'pending': 0,
      'completed': 0,
      'cancelled': 0,
    };
    for (final MeetingFollowUpItem meeting in _meetings) {
      if (summary.containsKey(meeting.status)) {
        summary[meeting.status] = summary[meeting.status]! + 1;
      }
    }
    return summary;
  }

  String _agentName(String id) {
    for (final MeetingFollowUpAgent agent in _agents) {
      if (agent.id == id) {
        return agent.name;
      }
    }
    return 'NA';
  }

  String _hotelName(String id) {
    for (final MeetingFollowUpHotel hotel in _hotels) {
      if (hotel.id == id) {
        return hotel.name;
      }
    }
    return 'NA';
  }

  String _entityLabel(MeetingFollowUpItem meeting) {
    if (meeting.agentId.isNotEmpty && meeting.hotelId.isEmpty) {
      return 'Agent';
    }
    if (meeting.hotelId.isNotEmpty && meeting.agentId.isEmpty) {
      return 'Hotel';
    }
    return 'Entity';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meeting Follow Up'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingFollowUp,
      ),
      body: _loading
          ? _buildLoadingState()
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: <Widget>[
                  _buildHeroSection(_filteredMeetings.length),
                  const SizedBox(height: 16),
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  _buildFilters(),
                  if (_filteredMeetings.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: _buildEmptyState(),
                    )
                  else
                    ..._filteredMeetings.map(
                      (MeetingFollowUpItem meeting) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildMeetingCard(meeting),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeroSection(int visibleMeetings) {
    final ThemeData theme = Theme.of(context);
    final Map<String, int> summary = _statusSummary;
    final int total = _meetings.length;

    Widget stat(String label, int value, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            theme.colorScheme.primary,
            theme.colorScheme.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.25),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Meeting Follow Ups',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Showing $visibleMeetings of $total meetings',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onPrimary.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              stat('Pending', summary['pending'] ?? 0, Colors.orange.shade300),
              stat('Completed', summary['completed'] ?? 0, Colors.green.shade200),
              stat('Cancelled', summary['cancelled'] ?? 0,
                  theme.colorScheme.error.withOpacity(0.9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final ThemeData theme = Theme.of(context);
    final bool hasQuery = _searchController.text.trim().isNotEmpty;
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search by agent, city, status, follow-up...',
        filled: true,
        fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: theme.colorScheme.outlineVariant.withOpacity(0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.4,
          ),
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
    );
  }

  Widget _buildFilters() {
    final ThemeData theme = Theme.of(context);

    Widget dropdown({
      required String label,
      required String value,
      required List<DropdownMenuItem<String>> items,
      required ValueChanged<String?> onChanged,
    }) {
      return DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        items: items,
        onChanged: onChanged,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            theme.colorScheme.surface,
            theme.colorScheme.surfaceVariant.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.35),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth > 640;

          Widget dateRow = wide
              ? Row(
                  children: <Widget>[
                    Expanded(
                      child: dropdown(
                        label: 'Date Range',
                        value: _dateFilter,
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
                      child: dropdown(
                        label: 'Entity',
                        value: _entityFilter,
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
                )
              : Column(
                  children: <Widget>[
                    dropdown(
                      label: 'Date Range',
                      value: _dateFilter,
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
                    const SizedBox(height: 12),
                    dropdown(
                      label: 'Entity',
                      value: _entityFilter,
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
                  ],
                );

          Widget statusRow = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Status',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _statusOptions.map((String status) {
                  final bool selected = _statusFilter == status;
                  return ChoiceChip(
                    label: Text(
                      status == 'all' ? 'All Status' : _toTitle(status),
                      style: TextStyle(
                        color: selected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _statusFilter = status),
                    selectedColor: theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    surfaceTintColor: Colors.transparent,
                  );
                }).toList(),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Filters',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              dateRow,
              if (_dateFilter == 'custom') ...<Widget>[
                const SizedBox(height: 12),
                wide
                    ? Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _selectCustomDate(isStart: true),
                              icon: const Icon(Icons.calendar_today_outlined, size: 18),
                              label: Text(_customFrom.isEmpty ? 'From date' : _customFrom),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _customFrom.isEmpty
                                  ? null
                                  : () => _selectCustomDate(isStart: false),
                              icon: const Icon(Icons.calendar_today_outlined, size: 18),
                              label: Text(_customTo.isEmpty ? 'To date' : _customTo),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: <Widget>[
                          OutlinedButton.icon(
                            onPressed: () => _selectCustomDate(isStart: true),
                            icon: const Icon(Icons.calendar_today_outlined, size: 18),
                            label: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(_customFrom.isEmpty ? 'From date' : _customFrom),
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed:
                                _customFrom.isEmpty ? null : () => _selectCustomDate(isStart: false),
                            icon: const Icon(Icons.calendar_today_outlined, size: 18),
                            label: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(_customTo.isEmpty ? 'To date' : _customTo),
                            ),
                          ),
                        ],
                      ),
              ],
              const SizedBox(height: 12),
              statusRow,
            ],
          );
        },
      ),
    );
  }

  Widget _buildMeetingCard(MeetingFollowUpItem meeting) {
    final ThemeData theme = Theme.of(context);
    final Color badgeColor = _statusColor(meeting.status);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              theme.colorScheme.surface,
              theme.colorScheme.surfaceVariant.withOpacity(0.35),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: badgeColor.withOpacity(0.18)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: badgeColor.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildAvatar(meeting),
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
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                              _entityLabel(meeting),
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
                        '${meeting.city.isEmpty ? 'NA' : meeting.city} • '
                        '${meeting.contactPerson.isEmpty ? 'NA' : meeting.contactPerson}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildFollowUpBody(meeting),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(MeetingFollowUpItem meeting) {
    final String label = meeting.agentId.isNotEmpty
        ? _agentName(meeting.agentId)
        : _hotelName(meeting.hotelId);
    final List<String> parts = label
        .split(' ')
        .where((String word) => word.trim().isNotEmpty)
        .take(2)
        .toList();
    final String initials =
        parts.map((String word) => word[0]).join().toUpperCase();
    final bool isAgent = meeting.agentId.isNotEmpty && meeting.hotelId.isEmpty;
    final Color background = isAgent ? Colors.green.shade100 : Colors.blue.shade100;
    final Color foreground = isAgent ? Colors.green.shade800 : Colors.blue.shade800;

    return CircleAvatar(
      radius: 20,
      backgroundColor: background,
      child: Text(
        initials.isEmpty ? 'NA' : initials,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildFollowUpBody(MeetingFollowUpItem meeting) {
    if (_editingId == meeting.id) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _dateController,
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
            controller: _remarksController,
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
                onPressed: _saving ? null : () => _saveFollowUp(meeting),
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save, size: 18),
                label: Text(_saving ? 'Saving...' : 'Save'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _saving ? null : _cancelEdit,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      );
    }

    return InkWell(
      onTap: () => _startEdit(meeting),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Next Follow-up Date',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.outline),
            ),
            const SizedBox(height: 2),
            Text(
              meeting.nextFollowUpDate.trim().isEmpty
                  ? 'NA'
                  : meeting.nextFollowUpDate,
            ),
            const SizedBox(height: 8),
            Text(
              'Follow-up Remarks',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.outline),
            ),
            const SizedBox(height: 2),
            Text(
              meeting.remarks.trim().isEmpty
                  ? 'Tap to add follow-up remarks...'
                  : meeting.remarks,
              style: TextStyle(
                color: meeting.remarks.trim().isEmpty
                    ? Theme.of(context).colorScheme.outline
                    : null,
                fontStyle: meeting.remarks.trim().isEmpty
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.fact_check_outlined,
            size: 56, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Text(
          'No meeting follow ups found',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Adjust filters or pull to refresh.',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.outline),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, int index) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0E0E0),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 140,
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
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startEdit(MeetingFollowUpItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _dateController.text = meeting.nextFollowUpDate;
      _remarksController.text = meeting.remarks;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _dateController.clear();
      _remarksController.clear();
    });
  }

  Future<void> _saveFollowUp(MeetingFollowUpItem meeting) async {
    setState(() => _saving = true);
    try {
      await _service.updateFollowUp(
        meetingId: meeting.id,
        nextFollowUpDate: _dateController.text,
        remarks: _remarksController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _meetings = _meetings.map((MeetingFollowUpItem item) {
          if (item.id == meeting.id) {
            return item.copyWith(
              nextFollowUpDate: _dateController.text,
              remarks: _remarksController.text,
            );
          }
          return item;
        }).toList();
        _editingId = null;
        _dateController.clear();
        _remarksController.clear();
      });
      _showSnack('Meeting follow up updated');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _selectCustomDate({required bool isStart}) async {
    final DateTime initialDate =
        DateTime.tryParse(isStart ? _customFrom : _customTo) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(initialDate.year - 5),
      lastDate: DateTime(initialDate.year + 5),
    );
    if (picked == null) {
      return;
    }
    final String formatted =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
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

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime initialDate =
        DateTime.tryParse(_dateController.text) ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) {
      return;
    }
    final String formatted =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() => _dateController.text = formatted);
  }

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
