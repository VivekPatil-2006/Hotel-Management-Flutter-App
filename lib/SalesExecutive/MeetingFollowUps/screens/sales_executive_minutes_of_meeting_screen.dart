import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meeting_follow_ups_service.dart';

class SalesExecutiveMinutesOfMeetingScreen extends StatefulWidget {
  const SalesExecutiveMinutesOfMeetingScreen({super.key});

  @override
  State<SalesExecutiveMinutesOfMeetingScreen> createState() =>
      _SalesExecutiveMinutesOfMeetingScreenState();
}

class _SalesExecutiveMinutesOfMeetingScreenState
    extends State<SalesExecutiveMinutesOfMeetingScreen> {
  final SalesExecutiveMeetingFollowUpsService _service =
      const SalesExecutiveMeetingFollowUpsService();
  final TextEditingController _searchController = TextEditingController();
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
        return <String>[
          meeting.id,
          meeting.city,
          meeting.visitDate,
          meeting.minutesOfMeeting,
          meeting.contactPerson,
          meeting.status,
          agent,
          hotel,
        ].join(' ').toLowerCase().contains(query);
      });
    }

    final List<MeetingFollowUpItem> sorted = filtered.toList()
      ..sort((MeetingFollowUpItem a, MeetingFollowUpItem b) {
        final String nameA = _entityLabel(a).toLowerCase();
        final String nameB = _entityLabel(b).toLowerCase();
        final int nameCompare = nameA.compareTo(nameB);
        if (nameCompare != 0) {
          return nameCompare;
        }
        return a.visitDate.compareTo(b.visitDate);
      });
    return sorted;
  }

  List<MeetingFollowUpItem> get _completedAnalyses {
    final List<MeetingFollowUpItem> completed = _meetings
        .where((MeetingFollowUpItem meeting) => meeting.minutesOfMeeting.trim().isNotEmpty)
        .toList()
      ..sort((MeetingFollowUpItem a, MeetingFollowUpItem b) =>
          _entityLabel(a).toLowerCase().compareTo(_entityLabel(b).toLowerCase()));
    return completed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minutes of Meeting'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMinutesOfMeeting,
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
    final List<MeetingFollowUpItem> completedMeetings = _completedAnalyses;
    final int completed = completedMeetings.length;
    final int pending = total - completed;

    Widget statCard({required String label, required int value, required Color color}) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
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
                '$value',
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
            'Minutes Tracker',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Capture every discussion and keep your pipeline synced with the web workspace.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onPrimary.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              statCard(
                label: 'Completed Analysis',
                value: completed,
                color: Colors.greenAccent.shade100,
              ),
              const SizedBox(width: 12),
              statCard(
                label: 'Pending',
                value: pending,
                color: Colors.orangeAccent.shade100,
              ),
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
        hintText: 'Search by agent, hotel, city or notes',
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
            label: 'Visit Date Range',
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
    final Color statusColor = _statusColor(meeting.status);
    final Color accentColor = theme.colorScheme.secondary;
    final String initials = entityName.isNotEmpty
        ? entityName
            .split(' ')
            .where((String word) => word.trim().isNotEmpty)
            .map((String word) => word[0])
            .take(2)
            .join()
            .toUpperCase()
        : 'NA';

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
              theme.colorScheme.surfaceVariant.withOpacity(0.35),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withOpacity(0.35),
          ),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth > 520;
            final bool hasProfileImage = profileImageUrl.isNotEmpty;
            final Widget avatar = CircleAvatar(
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
            );
            final Widget infoColumn = Column(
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
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Contact: ${meeting.contactPerson.isEmpty ? 'NA' : meeting.contactPerson}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            );
            final Widget tagSection = _buildTagSection(
              meeting: meeting,
              theme: theme,
              accentColor: accentColor,
              statusColor: statusColor,
              alignment: isWide ? WrapAlignment.end : WrapAlignment.start,
            );
            final Widget editButton = IconButton(
              icon: const Icon(Icons.edit_note),
              tooltip: 'Edit minutes',
              onPressed: () => _startEdit(meeting),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      avatar,
                      const SizedBox(width: 12),
                      Expanded(child: infoColumn),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          editButton,
                          const SizedBox(height: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 260),
                            child: tagSection,
                          ),
                        ],
                      ),
                    ],
                  )
                else ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      avatar,
                      const SizedBox(width: 12),
                      Expanded(child: infoColumn),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: editButton,
                  ),
                  const SizedBox(height: 8),
                  tagSection,
                ],
                SizedBox(height: isWide ? 16 : 12),
                _editingId == meeting.id
                    ? _buildEditor(meeting)
                    : _buildMinutesPreview(meeting.minutesOfMeeting),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMinutesPreview(String value) {
    final ThemeData theme = Theme.of(context);
    final bool hasValue = value.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.4)),
      ),
      child: Text(
        hasValue ? value : 'Tap the edit icon to capture minutes for this meeting.',
        style: TextStyle(
          color: hasValue
              ? theme.colorScheme.onSurface
              : theme.colorScheme.onSurfaceVariant,
          fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildEditor(MeetingFollowUpItem meeting) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          controller: _minutesController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Minutes of Meeting',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            FilledButton.icon(
              onPressed: _saving ? null : () => _saveMinutes(meeting),
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Saving...' : 'Save Minutes'),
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
          Icon(Icons.note_alt_outlined,
              size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            'No meetings found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Sync with the latest data from the drawer refresh.',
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
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  void _startEdit(MeetingFollowUpItem meeting) {
    setState(() {
      _editingId = meeting.id;
      _minutesController.text = meeting.minutesOfMeeting;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _minutesController.clear();
    });
  }

  Future<void> _saveMinutes(MeetingFollowUpItem meeting) async {
    setState(() => _saving = true);
    try {
      await _service.updateMinutesOfMeeting(
        meetingId: meeting.id,
        minutesOfMeeting: _minutesController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _meetings = _meetings.map((MeetingFollowUpItem item) {
          if (item.id == meeting.id) {
            return item.copyWith(minutesOfMeeting: _minutesController.text.trim());
          }
          return item;
        }).toList();
        _editingId = null;
        _minutesController.clear();
      });
      _showSnack('Minutes updated successfully');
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

  Widget _buildTagSection({
    required MeetingFollowUpItem meeting,
    required ThemeData theme,
    required Color accentColor,
    required Color statusColor,
    required WrapAlignment alignment,
  }) {
    final List<Widget> chips = <Widget>[
      if (meeting.agentId.isNotEmpty)
        _tagChip(
          icon: Icons.person_outline,
          label: 'Agent • ${_agentName(meeting.agentId)}',
          color: theme.colorScheme.primary,
        ),
      if (meeting.hotelId.isNotEmpty)
        _tagChip(
          icon: Icons.hotel_class_outlined,
          label: 'Hotel • ${_hotelName(meeting.hotelId)}',
          color: accentColor,
        ),
      _tagChip(
        icon: Icons.flag_circle_outlined,
        label: _capitalize(meeting.status),
        color: statusColor,
      ),
    ];

    final Alignment wrapAlignment =
        alignment == WrapAlignment.end ? Alignment.centerRight : Alignment.centerLeft;

    return Align(
      alignment: wrapAlignment,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: alignment,
        runAlignment: alignment,
        children: chips,
      ),
    );
  }

  Widget _tagChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'done':
        return Colors.green.shade600;
      case 'in-progress':
      case 'ongoing':
        return Colors.orange.shade700;
      case 'pending':
      case 'scheduled':
        return Colors.blue.shade700;
      case 'cancelled':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade700;
    }
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return 'NA';
    }
    final String normalized = value.replaceAll('_', ' ').replaceAll('-', ' ');
    return normalized
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .map((String word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
