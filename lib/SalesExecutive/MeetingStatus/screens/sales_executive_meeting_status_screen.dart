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
  List<MeetingStatusHotel> _hotels = <MeetingStatusHotel>[];
  List<MeetingStatusItem> _meetings = <MeetingStatusItem>[];

  bool _loading = true;
  bool _actionLoading = false;

  static const List<String> _statusOptions = <String>[
    'pending',
    'completed',
    'cancelled',
  ];

  static const List<String> _statusFilterOptions = <String>[
    'all',
    'pending',
    'completed',
    'cancelled',
  ];

  String _dateFilter = 'all';
  String _customFrom = '';
  String _customTo = '';
  String _entityFilter = 'all';
  String _statusFilter = 'all';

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
        _service.getHotels(),
        _service.getMeetings(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _agents = results[0] as List<MeetingStatusAgent>;
        _hotels = results[1] as List<MeetingStatusHotel>;
        _meetings = results[2] as List<MeetingStatusItem>;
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
    Iterable<MeetingStatusItem> filtered = _meetings;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    if (_dateFilter == '7' || _dateFilter == '15') {
      final int days = _dateFilter == '7' ? 7 : 15;
      final DateTime from = today.subtract(Duration(days: days));
      filtered = filtered.where((MeetingStatusItem meeting) {
        final DateTime? date = DateTime.tryParse(meeting.visitDate);
        return date != null && !date.isBefore(from);
      });
    } else if (_dateFilter == 'custom' &&
        _customFrom.trim().isNotEmpty &&
        _customTo.trim().isNotEmpty) {
      final DateTime? from = DateTime.tryParse(_customFrom);
      final DateTime? to = DateTime.tryParse(_customTo);
      if (from != null && to != null) {
        filtered = filtered.where((MeetingStatusItem meeting) {
          final DateTime? date = DateTime.tryParse(meeting.visitDate);
          return date != null && !date.isBefore(from) && !date.isAfter(to);
        });
      }
    }

    if (_entityFilter == 'agent') {
      filtered = filtered.where((MeetingStatusItem meeting) => meeting.agentId.isNotEmpty);
    } else if (_entityFilter == 'hotel') {
      filtered = filtered.where((MeetingStatusItem meeting) => meeting.hotelId.isNotEmpty);
    }

    if (_statusFilter != 'all') {
      filtered = filtered.where((MeetingStatusItem meeting) => meeting.status == _statusFilter);
    }

    final String query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((MeetingStatusItem meeting) {
        final String agentName = _agentName(meeting.agentId).toLowerCase();
        final String hotelName = _hotelName(meeting.hotelId).toLowerCase();
        final String haystack = <String>[
          meeting.id,
          meeting.visitDate,
          meeting.city,
          meeting.contactPerson,
          meeting.status,
          meeting.agendaOfMeeting,
          meeting.minutesOfMeeting,
          meeting.keyDiscussionPoints,
          agentName,
          hotelName,
        ].join(' ').toLowerCase();
        return haystack.contains(query);
      });
    }

    final List<MeetingStatusItem> sorted = filtered.toList()
      ..sort(
        (MeetingStatusItem a, MeetingStatusItem b) => b.visitDate.compareTo(a.visitDate),
      );

    return sorted;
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

  String _hotelName(String hotelId) {
    if (hotelId.trim().isEmpty) {
      return 'NA';
    }

    for (final MeetingStatusHotel hotel in _hotels) {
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
          hintText: 'Search by agent, hotel, city, or status...',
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
                    onPressed: () => _selectCustomDate(isStart: false),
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
          Text(
            'Status',
            style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _statusFilterOptions.map((String option) {
              return ChoiceChip(
                label: Text(_toTitle(option)),
                selectedColor: theme.colorScheme.primary.withOpacity(0.12),
                labelStyle: TextStyle(
                  color: _statusFilter == option
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
                selected: _statusFilter == option,
                onSelected: (_) => setState(() => _statusFilter = option),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyList(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.6)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.event_available_outlined, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'No meetings match the selected filters',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Try updating the status filter or resetting the date range to see more records.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loading ? null : _loadPageData,
                icon: const Icon(Icons.refresh),
                label: const Text('Reload'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMeetingCard(BuildContext context, MeetingStatusItem meeting) {
    final bool isAgentOnly = meeting.agentId.isNotEmpty && meeting.hotelId.isEmpty;
    final bool isHotelOnly = meeting.hotelId.isNotEmpty && meeting.agentId.isEmpty;
    final Color accentColor = isHotelOnly
        ? Colors.blue.shade500
        : isAgentOnly
            ? Colors.green.shade500
            : Theme.of(context).colorScheme.primary;
    final IconData accentIcon = isHotelOnly
        ? Icons.apartment_outlined
        : isAgentOnly
            ? Icons.person_outline
            : Icons.handshake_outlined;
    final String agentLabel = _agentName(meeting.agentId);
    final String hotelLabel = _hotelName(meeting.hotelId);
    final String primaryLabel = isAgentOnly
      ? agentLabel
      : isHotelOnly
        ? hotelLabel
        : agentLabel != 'NA'
          ? agentLabel
          : hotelLabel;
    final String secondaryLabel = isAgentOnly
      ? hotelLabel
      : isHotelOnly
        ? agentLabel
        : (agentLabel != 'NA' && hotelLabel != 'NA')
          ? hotelLabel
          : 'NA';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showMeetingDetails(meeting),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: accentColor.withOpacity(0.12),
                    child: Icon(accentIcon, color: accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          primaryLabel,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (secondaryLabel != 'NA')
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              secondaryLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            _metaChip(
                              context,
                              icon: Icons.calendar_today_outlined,
                              label: meeting.visitDate.isEmpty ? 'NA' : meeting.visitDate,
                            ),
                            _metaChip(
                              context,
                              icon: Icons.place_outlined,
                              label: meeting.city.isEmpty ? 'NA' : meeting.city,
                            ),
                            _metaChip(
                              context,
                              icon: Icons.person_outline,
                              label: meeting.contactPerson.isEmpty ? 'NA' : meeting.contactPerson,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _statusBadge(meeting.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: meeting.status,
                      decoration: const InputDecoration(
                        labelText: 'Update Status',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: _statusOptions
                          .map(
                            (String option) => DropdownMenuItem<String>(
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
                              _requestStatusChange(meeting, value);
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton.icon(
                    onPressed: () => _showMeetingDetails(meeting),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Details'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    final Color color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _toTitle(status),
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _metaChip(BuildContext context, {required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Future<void> _selectCustomDate({required bool isStart}) async {
    final DateTime now = DateTime.now();
    final String currentValue = isStart ? _customFrom : _customTo;
    final DateTime initial = DateTime.tryParse(currentValue) ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }

    final String month = picked.month.toString().padLeft(2, '0');
    final String day = picked.day.toString().padLeft(2, '0');
    final String formatted = '${picked.year}-$month-$day';

    setState(() {
      if (isStart) {
        _customFrom = formatted;
      } else {
        _customTo = formatted;
      }
    });
  }

  void _showMeetingDetails(MeetingStatusItem meeting) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Meeting Details',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _detailTile('Visit Date', meeting.visitDate),
                  _detailTile('City', meeting.city),
                  _detailTile('Agent', _agentName(meeting.agentId)),
                  _detailTile('Hotel', _hotelName(meeting.hotelId)),
                  _detailTile('Contact Person', meeting.contactPerson),
                  _detailTile('Status', _toTitle(meeting.status)),
                  _detailTile('Agenda of Meeting', meeting.agendaOfMeeting),
                  _detailTile('Minutes of Meeting', meeting.minutesOfMeeting),
                  _detailTile('Action Points', meeting.keyDiscussionPoints),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailTile(String label, String value) {
    final String resolved = value.trim().isEmpty ? 'NA' : value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(resolved, style: Theme.of(context).textTheme.bodyMedium),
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
        title: const Text('Meeting Status'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingStatus,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _buildSearchField(),
            _buildFilters(context),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadPageData,
                      child: Builder(
                        builder: (BuildContext context) {
                          final List<MeetingStatusItem> meetings = _filteredMeetings;
                          if (meetings.isEmpty) {
                            return _buildEmptyList(context);
                          }
                          return ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            itemCount: meetings.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (BuildContext context, int index) {
                              final MeetingStatusItem meeting = meetings[index];
                              return _buildMeetingCard(context, meeting);
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
