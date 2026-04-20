import 'dart:convert';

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
  final TextEditingController _draftActionController = TextEditingController();
  final TextEditingController _draftAgendaController = TextEditingController();

  List<MeetingActionPointAgent> _agents = <MeetingActionPointAgent>[];
  List<MeetingActionPointHotel> _hotels = <MeetingActionPointHotel>[];
  List<MeetingActionPointItem> _meetings = <MeetingActionPointItem>[];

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
    _draftActionController.dispose();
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
        _service.getHotels(),
        _service.getMeetings(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _agents = results[0] as List<MeetingActionPointAgent>;
        _hotels = results[1] as List<MeetingActionPointHotel>;
        _meetings = results[2] as List<MeetingActionPointItem>;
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
    Iterable<MeetingActionPointItem> filtered = _meetings;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    if (_dateFilter == '7' || _dateFilter == '15') {
      final int days = _dateFilter == '7' ? 7 : 15;
      final DateTime from = today.subtract(Duration(days: days));
      filtered = filtered.where((MeetingActionPointItem meeting) {
        final DateTime? visit = DateTime.tryParse(meeting.visitDate);
        return visit != null && !visit.isBefore(from);
      });
    } else if (_dateFilter == 'custom' &&
        _customFrom.trim().isNotEmpty &&
        _customTo.trim().isNotEmpty) {
      final DateTime? from = DateTime.tryParse(_customFrom);
      final DateTime? to = DateTime.tryParse(_customTo);
      if (from != null && to != null) {
        filtered = filtered.where((MeetingActionPointItem meeting) {
          final DateTime? visit = DateTime.tryParse(meeting.visitDate);
          return visit != null && !visit.isBefore(from) && !visit.isAfter(to);
        });
      }
    }

    if (_entityFilter == 'agent') {
      filtered = filtered.where((MeetingActionPointItem meeting) => meeting.agentId.isNotEmpty);
    } else if (_entityFilter == 'hotel') {
      filtered = filtered.where((MeetingActionPointItem meeting) => meeting.hotelId.isNotEmpty);
    }

    if (_statusFilter != 'all') {
      filtered = filtered.where((MeetingActionPointItem meeting) => meeting.status == _statusFilter);
    }

    final String query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((MeetingActionPointItem meeting) {
        final String agentName = _agentName(meeting.agentId).toLowerCase();
        final String hotelName = _hotelName(meeting.hotelId).toLowerCase();
        final String haystack = <String>[
          meeting.id,
          meeting.visitDate,
          meeting.city,
          meeting.contactPerson,
          meeting.status,
          meeting.actionPoints,
          meeting.agenda,
          agentName,
          hotelName,
        ].join(' ').toLowerCase();
        return haystack.contains(query);
      });
    }

    final List<MeetingActionPointItem> sorted = filtered.toList()
      ..sort((MeetingActionPointItem a, MeetingActionPointItem b) => b.visitDate.compareTo(a.visitDate));
    return sorted;
  }

  Map<String, int> get _statusSummary {
    final Map<String, int> summary = <String, int>{
      'pending': 0,
      'completed': 0,
      'cancelled': 0,
    };

    for (final MeetingActionPointItem meeting in _meetings) {
      if (summary.containsKey(meeting.status)) {
        summary[meeting.status] = summary[meeting.status]! + 1;
      }
    }

    return summary;
  }

  void _startEdit(MeetingActionPointItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _draftActionController.text = meeting.actionPoints;
      _draftAgendaController.text = meeting.agenda;
    });
  }

  Future<void> _saveActionPoints(MeetingActionPointItem meeting) async {
    setState(() {
      _actionLoading = true;
    });

    try {
      final String nextActionPoints = _draftActionController.text;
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
        _draftActionController.clear();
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
      _draftActionController.clear();
      _draftAgendaController.clear();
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

    for (final MeetingActionPointAgent agent in _agents) {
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

    for (final MeetingActionPointHotel hotel in _hotels) {
      if (hotel.id == hotelId) {
        return hotel.name;
      }
    }

    return 'NA';
  }

  String _entityLabel(MeetingActionPointItem meeting) {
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

  IconData _statusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.verified_outlined;
      case 'cancelled':
        return Icons.block_outlined;
      case 'all':
        return Icons.all_inclusive;
      default:
        return Icons.timelapse;
    }
  }

  List<MapEntry<String, String>> _parseActionPoints(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return <MapEntry<String, String>>[];
    }

    try {
      final dynamic decoded = jsonDecode(trimmed);
      if (decoded is List<dynamic>) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> entry) {
              final String key = (entry['key'] as String?) ?? '';
              final String value = (entry['value'] as String?) ?? '';
              if (key.isEmpty) {
                return null;
              }
              return MapEntry<String, String>(key, value);
            })
            .whereType<MapEntry<String, String>>()
            .toList();
      }
    } catch (_) {
      // Fall back to legacy parsing
    }

    final List<MapEntry<String, String>> points = <MapEntry<String, String>>[];
    final List<String> segments = trimmed.split(';');
    for (final String segment in segments) {
      if (segment.trim().isEmpty) {
        continue;
      }
      final int colonIndex = segment.indexOf(':');
      if (colonIndex <= 0) {
        points.add(MapEntry<String, String>(segment.trim(), ''));
      } else {
        points.add(
          MapEntry<String, String>(
            segment.substring(0, colonIndex).trim(),
            segment.substring(colonIndex + 1).trim(),
          ),
        );
      }
    }
    if (points.isNotEmpty) {
      return points;
    }
    return <MapEntry<String, String>>[MapEntry<String, String>(trimmed, '')];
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
    final ThemeData theme = Theme.of(context);
    final bool hasQuery = _searchController.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Search by agent, hotel, city, status, or action point...',
          filled: true,
          fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.4),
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

    Widget buildDropdown({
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
      margin: const EdgeInsets.only(bottom: 12),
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
                      child: buildDropdown(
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
                      child: buildDropdown(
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
                    buildDropdown(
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
                    buildDropdown(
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
                children: _statusFilterOptions.map((String status) {
                  final bool selected = _statusFilter == status;
                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          _statusIcon(status),
                          size: 16,
                          color: selected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(_toTitle(status)),
                      ],
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _statusFilter = status),
                    selectedColor: theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.35),
                    labelStyle: TextStyle(
                      color: selected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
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
              Text(
                'Filters',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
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
                              style: OutlinedButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              ),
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
                              style: OutlinedButton.styleFrom(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                              ),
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
                            style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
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
                            style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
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

  Widget _buildHeroSection(int visibleMeetings) {
    final ThemeData theme = Theme.of(context);
    final Map<String, int> summary = _statusSummary;
    final int totalMeetings = _meetings.length;

    Widget buildStat(String label, int value, Color color) {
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
              value.toString(),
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
      width: double.infinity,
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
            'Meeting Action Points',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Stay on top of upcoming visits and commitments. Showing $visibleMeetings of $totalMeetings meetings.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onPrimary.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              buildStat('Pending', summary['pending'] ?? 0, Colors.orange.shade300),
              buildStat('Completed', summary['completed'] ?? 0, Colors.green.shade200),
              buildStat('Cancelled', summary['cancelled'] ?? 0, theme.colorScheme.error.withOpacity(0.9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntityAvatar(MeetingActionPointItem meeting) {
    final String label = meeting.agentId.isNotEmpty
        ? _agentName(meeting.agentId)
        : _hotelName(meeting.hotelId);
    final List<String> parts = label
        .split(' ')
        .where((String item) => item.trim().isNotEmpty)
        .take(2)
        .toList();
    final String initials = parts.map((String item) => item[0]).join().toUpperCase();

    final bool isAgent = meeting.agentId.isNotEmpty && meeting.hotelId.isEmpty;
    final Color background = isAgent ? Colors.green.shade100 : Colors.blue.shade100;
    final Color foreground = isAgent ? Colors.green.shade800 : Colors.blue.shade800;

    return CircleAvatar(
      radius: 20,
      backgroundColor: background,
      child: Text(
        initials.isEmpty ? 'NA' : initials,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionPointsView(MeetingActionPointItem meeting) {
    final List<MapEntry<String, String>> points = _parseActionPoints(meeting.actionPoints);
    if (points.isEmpty) {
      return Text(
        'No action points',
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: points.map((MapEntry<String, String> entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: <InlineSpan>[
                TextSpan(
                  text: '${entry.key}: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: entry.value.isEmpty ? 'Details unavailable' : entry.value),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAgendaView(MeetingActionPointItem meeting) {
    if (meeting.agenda.trim().isEmpty) {
      return Text(
        'No agenda provided',
        style: TextStyle(color: Theme.of(context).colorScheme.outline),
      );
    }
    return Text(
      meeting.agenda,
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }

  Widget _buildEditor(MeetingActionPointItem meeting, bool compact) {
    Widget buildActionEditor({bool expanded = false}) {
      final Widget content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Action Points', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _draftActionController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Enter action points (key:value; key:value)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      );

      return expanded ? Expanded(child: content) : content;
    }

    Widget buildAgendaEditor({bool expanded = false}) {
      final Widget content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Agenda', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _draftAgendaController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Enter meeting agenda',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      );

      return expanded ? Expanded(child: content) : content;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        compact
            ? Column(
                children: <Widget>[
                  buildActionEditor(),
                  const SizedBox(height: 16),
                  buildAgendaEditor(),
                ],
              )
            : Row(
                children: <Widget>[
                  buildActionEditor(expanded: true),
                  const SizedBox(width: 16),
                  buildAgendaEditor(expanded: true),
                ],
              ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            FilledButton.icon(
              onPressed: _actionLoading ? null : () => _saveActionPoints(meeting),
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

  Widget _buildMeetingCard(MeetingActionPointItem meeting) {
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
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool compact = constraints.maxWidth < 700;
                if (_editingId == meeting.id) {
                  return _buildEditor(meeting, compact);
                }

                Widget buildSection({required IconData icon, required String title, required Widget child}) {
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          theme.colorScheme.surface,
                          theme.colorScheme.surfaceVariant.withOpacity(0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withOpacity(0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(icon, color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        child,
                      ],
                    ),
                  );
                }

                final Widget sections = compact
                    ? Column(
                        children: <Widget>[
                          buildSection(
                            icon: Icons.fact_check_outlined,
                            title: 'Action Points',
                            child: _buildActionPointsView(meeting),
                          ),
                          const SizedBox(height: 12),
                          buildSection(
                            icon: Icons.list_alt_outlined,
                            title: 'Agenda',
                            child: _buildAgendaView(meeting),
                          ),
                        ],
                      )
                    : Row(
                        children: <Widget>[
                          Expanded(
                            child: buildSection(
                              icon: Icons.fact_check_outlined,
                              title: 'Action Points',
                              child: _buildActionPointsView(meeting),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildSection(
                              icon: Icons.list_alt_outlined,
                              title: 'Agenda',
                              child: _buildAgendaView(meeting),
                            ),
                          ),
                        ],
                      );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    sections,
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () => _startEdit(meeting),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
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
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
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
            Icons.fact_check_outlined,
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
            'Adjust your search or filters to discover more records.',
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

  Widget _buildMeetingCollection(
    List<MeetingActionPointItem> meetings,
    double maxWidth,
  ) {
    final double minCardWidth = 360;
    final int columns = maxWidth <= minCardWidth + 32
        ? 1
        : (maxWidth >= 1200
            ? 3
            : maxWidth >= 900
                ? 2
                : 1);
    final double spacing = 16;
    final double itemWidth = columns == 1
        ? maxWidth
        : (maxWidth - (columns - 1) * spacing) / columns;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: meetings
          .map(
            (MeetingActionPointItem meeting) => SizedBox(
              width: itemWidth.clamp(minCardWidth, maxWidth),
              child: _buildMeetingCard(meeting),
            ),
          )
          .toList(),
    );
  }

  Widget _buildContent(List<MeetingActionPointItem> filteredMeetings) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        return RefreshIndicator(
          onRefresh: _loadPageData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: <Widget>[
              _buildHeroSection(filteredMeetings.length),
              const SizedBox(height: 16),
              _buildSearchField(),
              const SizedBox(height: 8),
              _buildFilters(context),
              if (filteredMeetings.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: _buildEmptyState(),
                )
              else
                _buildMeetingCollection(filteredMeetings, maxWidth),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<MeetingActionPointItem> filteredMeetings = _filteredMeetings;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Meeting Action Points'),
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingActionPoints,
      ),
      body: SafeArea(
        child: _loading ? _buildLoadingState() : _buildContent(filteredMeetings),
      ),
    );
  }
}
