import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_follow_ups_service.dart';

class SalesExecutiveMeetingReportsScreen extends StatefulWidget {
  const SalesExecutiveMeetingReportsScreen({super.key});

  @override
  State<SalesExecutiveMeetingReportsScreen> createState() =>
      _SalesExecutiveMeetingReportsScreenState();
}

class _SalesExecutiveMeetingReportsScreenState
    extends State<SalesExecutiveMeetingReportsScreen> {
  final SalesExecutiveMeetingFollowUpsService _service =
      const SalesExecutiveMeetingFollowUpsService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _agendaController = TextEditingController();
  final TextEditingController _discussionController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();

  List<MeetingFollowUpItem> _meetings = <MeetingFollowUpItem>[];
  List<MeetingFollowUpAgent> _agents = <MeetingFollowUpAgent>[];
  List<MeetingFollowUpHotel> _hotels = <MeetingFollowUpHotel>[];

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
    _agendaController.dispose();
    _discussionController.dispose();
    _minutesController.dispose();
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
      filtered = filtered.where((MeetingFollowUpItem meeting) => meeting.agentId.isNotEmpty);
    } else if (_entityFilter == 'hotel') {
      filtered = filtered.where((MeetingFollowUpItem meeting) => meeting.hotelId.isNotEmpty);
    }

    if (_statusFilter != 'all') {
      filtered = filtered.where((MeetingFollowUpItem meeting) => meeting.status == _statusFilter);
    }

    final String query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((MeetingFollowUpItem meeting) {
        final String agent = _agentName(meeting.agentId).toLowerCase();
        final String hotel = _hotelName(meeting.hotelId).toLowerCase();
        final String haystack = <String>[
          meeting.id,
          meeting.city,
          meeting.visitDate,
          meeting.agendaOfMeeting,
          meeting.keyDiscussionPoints,
          meeting.minutesOfMeeting,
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

  int get _agendaCompleteCount {
    return _meetings
        .where((MeetingFollowUpItem meeting) => meeting.agendaOfMeeting.trim().isNotEmpty)
        .length;
  }

  int get _actionItemsTrackedCount {
    return _meetings
        .where((MeetingFollowUpItem meeting) => meeting.keyDiscussionPoints.trim().isNotEmpty)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports of Meeting'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetingReports,
      ),
      body: _loading
          ? _buildLoadingState()
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: <Widget>[
                  _buildHeroSection(),
                  const SizedBox(height: 16),
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  _buildFilters(),
                  const SizedBox(height: 12),
                  if (_filteredMeetings.isEmpty)
                    _buildEmptyState()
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

  Widget _buildHeroSection() {
    final ThemeData theme = Theme.of(context);
    final int total = _meetings.length;
    final int agenda = _agendaCompleteCount;
    final int action = _actionItemsTrackedCount;

    Widget metric(String label, int value, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.16),
            borderRadius: BorderRadius.circular(20),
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
              const SizedBox(height: 8),
              Text(
                '$value / $total',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            theme.colorScheme.secondary,
            theme.colorScheme.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.2),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Meeting Intelligence',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Mirror the web reports stack with structured agendas, action items, and MOM summaries.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onPrimary.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              metric('Agenda Captured', agenda, Colors.lightBlueAccent.shade100),
              const SizedBox(width: 12),
              metric('Action Points', action, Colors.pinkAccent.shade100),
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
        hintText: 'Search by agenda, action points, city or stakeholder',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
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
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: <Color>[
            theme.colorScheme.surface,
            theme.colorScheme.surfaceVariant.withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.35)),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth > 640;

          final Widget dateDropdown = dropdown(
            label: 'Meeting Date Range',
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
          );

          final Widget entityDropdown = dropdown(
            label: 'Entity Type',
            value: _entityFilter,
            items: const <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(value: 'all', child: Text('All Entities')),
              DropdownMenuItem<String>(value: 'agent', child: Text('Agents Only')),
              DropdownMenuItem<String>(value: 'hotel', child: Text('Hotels Only')),
            ],
            onChanged: (String? value) {
              if (value == null) {
                return;
              }
              setState(() => _entityFilter = value);
            },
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
                spacing: 10,
                runSpacing: 10,
                children: _statusOptions.map((String status) {
                  final bool selected = _statusFilter == status;
                  return ChoiceChip(
                    label: Text(status == 'all' ? 'All' : status[0].toUpperCase() + status.substring(1)),
                    selected: selected,
                    onSelected: (_) => setState(() => _statusFilter = status),
                    selectedColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: selected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    surfaceTintColor: Colors.transparent,
                  );
                }).toList(),
              ),
            ],
          );

          Widget rangePickers() {
            final Widget fromButton = OutlinedButton.icon(
              onPressed: () => _selectCustomDate(isStart: true),
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Align(
                alignment: Alignment.centerLeft,
                child: Text(_customFrom.isEmpty ? 'From date' : _customFrom),
              ),
            );

            final Widget toButton = OutlinedButton.icon(
              onPressed: _customFrom.isEmpty ? null : () => _selectCustomDate(isStart: false),
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Align(
                alignment: Alignment.centerLeft,
                child: Text(_customTo.isEmpty ? 'To date' : _customTo),
              ),
            );

            if (wide) {
              return Row(
                children: <Widget>[
                  Expanded(child: fromButton),
                  const SizedBox(width: 12),
                  Expanded(child: toButton),
                ],
              );
            }

            return Column(
              children: <Widget>[
                fromButton,
                const SizedBox(height: 12),
                toButton,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Filters',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (wide)
                Row(
                  children: <Widget>[
                    Expanded(child: dateDropdown),
                    const SizedBox(width: 12),
                    Expanded(child: entityDropdown),
                  ],
                )
              else ...<Widget>[
                dateDropdown,
                const SizedBox(height: 12),
                entityDropdown,
              ],
              if (_dateFilter == 'custom') ...<Widget>[
                const SizedBox(height: 12),
                rangePickers(),
              ],
              const SizedBox(height: 16),
              statusRow,
            ],
          );
        },
      ),
    );
  }

  Widget _buildMeetingCard(MeetingFollowUpItem meeting) {
    final ThemeData theme = Theme.of(context);
    final String entityName = _entityLabel(meeting);
    final String profileImageUrl = meeting.agentId.isNotEmpty
      ? _agentProfileImage(meeting.agentId)
      : _hotelProfileImage(meeting.hotelId);
    final bool hasProfileImage = profileImageUrl.isNotEmpty;
    final String initials = entityName.isEmpty
      ? 'NA'
      : entityName
        .split(' ')
        .where((String part) => part.trim().isNotEmpty)
        .map((String part) => part[0])
        .take(2)
        .join()
        .toUpperCase();

    Widget labelChip(String text, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.18),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      );
    }

    Widget rowItem(String heading, String value) {
      final bool empty = value.trim().isEmpty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            heading,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.outline,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            empty ? 'Not captured yet.' : value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontStyle: empty ? FontStyle.italic : FontStyle.normal,
              color:
                  empty ? theme.colorScheme.outline : theme.colorScheme.onSurface,
            ),
          ),
        ],
      );
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: <Color>[
              theme.colorScheme.surface,
              theme.colorScheme.surfaceVariant.withOpacity(0.4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withOpacity(0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 22,
                  backgroundColor: hasProfileImage
                      ? theme.colorScheme.surfaceVariant
                      : theme.colorScheme.primary.withOpacity(0.15),
                  foregroundImage: hasProfileImage ? NetworkImage(profileImageUrl) : null,
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entityName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meeting.visitDate.isEmpty ? 'NA' : meeting.visitDate} • '
                        '${meeting.city.isEmpty ? 'NA' : meeting.city}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                labelChip(
                  meeting.agentId.isNotEmpty ? 'Agent' : 'Hotel',
                  theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(Icons.description_outlined),
                  tooltip: 'Edit report',
                  onPressed: () => _startEdit(meeting),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_editingId == meeting.id)
              _buildEditor()
            else ...<Widget>[
              rowItem('Agenda', meeting.agendaOfMeeting),
              const SizedBox(height: 12),
              rowItem('Key Discussion Points / Action Items', meeting.keyDiscussionPoints),
              const SizedBox(height: 12),
              rowItem('Minutes Summary', meeting.minutesOfMeeting),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          controller: _agendaController,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Agenda of Meeting',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _discussionController,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Key Discussion Points / Action Items',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _minutesController,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Minutes Summary',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            FilledButton.icon(
              onPressed: _saving ? null : _saveReport,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Saving...' : 'Publish Report'),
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

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: <Widget>[
          Icon(Icons.description_outlined,
              size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            'No reports available',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Refresh to pull the latest meetings from the API.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  void _startEdit(MeetingFollowUpItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _agendaController.text = meeting.agendaOfMeeting;
      _discussionController.text = meeting.keyDiscussionPoints;
      _minutesController.text = meeting.minutesOfMeeting;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _agendaController.clear();
      _discussionController.clear();
      _minutesController.clear();
    });
  }

  Future<void> _saveReport() async {
    final String? editingId = _editingId;
    if (editingId == null) {
      return;
    }
    setState(() => _saving = true);
    try {
      await _service.updateReportFields(
        meetingId: editingId,
        agenda: _agendaController.text.trim(),
        actionPoints: _discussionController.text.trim(),
        minutesOfMeeting: _minutesController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _meetings = _meetings.map((MeetingFollowUpItem item) {
          if (item.id == editingId) {
            return item.copyWith(
              agendaOfMeeting: _agendaController.text.trim(),
              keyDiscussionPoints: _discussionController.text.trim(),
              minutesOfMeeting: _minutesController.text.trim(),
            );
          }
          return item;
        }).toList();
        _editingId = null;
        _agendaController.clear();
        _discussionController.clear();
        _minutesController.clear();
      });
      _showSnack('Report updated successfully');
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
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
    if (meeting.agentId.isNotEmpty) {
      return _agentName(meeting.agentId);
    }
    if (meeting.hotelId.isNotEmpty) {
      return _hotelName(meeting.hotelId);
    }
    return 'NA';
  }

  String _agentProfileImage(String id) {
    for (final MeetingFollowUpAgent agent in _agents) {
      if (agent.id == id) {
        return agent.profileImage;
      }
    }
    return '';
  }

  String _hotelProfileImage(String id) {
    for (final MeetingFollowUpHotel hotel in _hotels) {
      if (hotel.id == id) {
        return hotel.profileImage;
      }
    }
    return '';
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

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
