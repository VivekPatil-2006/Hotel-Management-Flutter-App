import 'package:flutter/material.dart';

import '../services/sales_executive_meetings_service.dart';

class SalesExecutiveMeetingsListingPart extends StatelessWidget {
  const SalesExecutiveMeetingsListingPart({
    super.key,
    required this.meetings,
    required this.loading,
    required this.searchController,
    required this.onSearchChanged,
    required this.dateFilter,
    required this.customFrom,
    required this.customTo,
    required this.entityFilter,
    required this.onDateFilterChanged,
    required this.onCustomFromChanged,
    required this.onCustomToChanged,
    required this.onEntityFilterChanged,
    required this.onAddMeeting,
    required this.onEditMeeting,
    required this.onDeleteMeeting,
    required this.onViewDetails,
    required this.onRefresh,
    required this.agents,
    required this.hotels,
    required this.actionLoading,
  });

  final List<SalesExecutiveMeeting> meetings;
  final bool loading;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final String dateFilter;
  final String customFrom;
  final String customTo;
  final String entityFilter;
  final ValueChanged<String> onDateFilterChanged;
  final ValueChanged<String> onCustomFromChanged;
  final ValueChanged<String> onCustomToChanged;
  final ValueChanged<String> onEntityFilterChanged;
  final VoidCallback onAddMeeting;
  final Function(SalesExecutiveMeeting) onEditMeeting;
  final Function(SalesExecutiveMeeting) onDeleteMeeting;
  final Function(SalesExecutiveMeeting) onViewDetails;
  final Future<void> Function() onRefresh;
  final List<SalesExecutiveLookupItem> agents;
  final List<SalesExecutiveLookupItem> hotels;
  final bool actionLoading;

  static const List<_FilterOption> _dateFilterOptions = <_FilterOption>[
    _FilterOption(label: 'All Dates', value: 'all'),
    _FilterOption(label: 'Last 7 Days', value: '7'),
    _FilterOption(label: 'Last 15 Days', value: '15'),
    _FilterOption(label: 'Custom Range', value: 'custom'),
  ];

  static const List<_FilterOption> _entityFilterOptions = <_FilterOption>[
    _FilterOption(label: 'All Entities', value: 'all', icon: Icons.inbox_outlined),
    _FilterOption(label: 'Agent Only', value: 'agent', icon: Icons.people_outline),
    _FilterOption(label: 'Hotel Only', value: 'hotel', icon: Icons.apartment_outlined),
  ];

  String _lookupLabel(List<SalesExecutiveLookupItem> items, String id) {
    if (id.trim().isEmpty) {
      return 'NA';
    }
    for (final SalesExecutiveLookupItem item in items) {
      if (item.id == id) {
        return item.label;
      }
    }
    return 'NA';
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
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
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            sliver: SliverToBoxAdapter(child: _buildHeroHeader(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _buildSearchBar(context)),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _buildFilterSection(context)),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (loading)
            _buildLoadingSliver()
          else if (meetings.isEmpty)
            _buildEmptySliver(context)
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) {
                    if (index.isOdd) {
                      return const SizedBox(height: 12);
                    }
                    final int itemIndex = index ~/ 2;
                    return _buildMeetingCard(context, meetings[itemIndex]);
                  },
                  childCount: (meetings.length * 2) - 1,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int totalMeetings = meetings.length;
    final int pendingMeetings = meetings
        .where((SalesExecutiveMeeting meeting) => meeting.status.toLowerCase() != 'completed')
        .length;
    final int agentMeetings = meetings.where((SalesExecutiveMeeting meeting) => meeting.agentId.isNotEmpty).length;
    final int hotelMeetings = meetings.where((SalesExecutiveMeeting meeting) => meeting.hotelId.isNotEmpty).length;

    final List<_StatTileData> stats = <_StatTileData>[
      _StatTileData(label: 'Total Meetings', value: '$totalMeetings', icon: Icons.event_note_outlined),
      _StatTileData(label: 'Pending', value: '$pendingMeetings', icon: Icons.pending_actions_outlined),
      _StatTileData(label: 'Agent Visits', value: '$agentMeetings', icon: Icons.people_outline),
      _StatTileData(label: 'Hotel Visits', value: '$hotelMeetings', icon: Icons.apartment_outlined),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: <Color>[
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.75),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Meetings Overview',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Track agent and hotel conversations, agenda points, and follow-ups in one place.',
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withOpacity(0.85)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: theme.colorScheme.primary,
                ),
                onPressed: actionLoading ? null : onAddMeeting,
                icon: const Icon(Icons.add),
                label: const Text('Add Meeting'),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: actionLoading ? null : () { onRefresh(); },
                icon: const Icon(Icons.refresh),
                color: Colors.white,
                tooltip: 'Refresh list',
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = constraints.maxWidth;
              final int columns = width >= 1000
                  ? 4
                  : width >= 720
                      ? 2
                      : 1;
              final double spacing = 12;
              final double tileWidth = columns == 1
                  ? width
                  : (width - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: stats
                    .map(
                      (_StatTileData stat) => SizedBox(
                        width: tileWidth,
                        child: _statTile(
                          context,
                          label: stat.label,
                          value: stat.value,
                          icon: stat.icon,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statTile(BuildContext context, {required String label, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final bool hasQuery = searchController.text.trim().isNotEmpty;
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 0.6),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search meetings by keyword, contact, or location...',
                border: InputBorder.none,
              ),
            ),
          ),
          if (hasQuery)
            IconButton(
              onPressed: () {
                searchController.clear();
                onSearchChanged('');
              },
              icon: const Icon(Icons.close),
              tooltip: 'Clear search',
            ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Quick Filters',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _dateFilterOptions
                .map(
                  (_FilterOption option) => ChoiceChip(
                    selectedColor: theme.colorScheme.primary.withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: dateFilter == option.value
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                    label: Text(option.label),
                    selected: dateFilter == option.value,
                    onSelected: (_) => onDateFilterChanged(option.value),
                  ),
                )
                .toList(),
          ),
          if (dateFilter == 'custom') ...<Widget>[
            const SizedBox(height: 12),
            _buildCustomRangeRow(context),
          ],
          const Divider(height: 32),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _entityFilterOptions
                .map(
                  (_FilterOption option) => ChoiceChip(
                    avatar: option.icon == null
                        ? null
                        : Icon(
                            option.icon,
                            size: 18,
                            color: entityFilter == option.value
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                    selectedColor: theme.colorScheme.secondaryContainer.withOpacity(0.6),
                    labelStyle: TextStyle(
                      color: entityFilter == option.value
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                    ),
                    label: Text(option.label),
                    selected: entityFilter == option.value,
                    onSelected: (_) => onEntityFilterChanged(option.value),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomRangeRow(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDate(context, customFrom, onCustomFromChanged),
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(customFrom.isEmpty ? 'From date' : customFrom),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDate(context, customTo, onCustomToChanged),
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(customTo.isEmpty ? 'To date' : customTo),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    String currentValue,
    ValueChanged<String> onChanged,
  ) async {
    final DateTime now = DateTime.now();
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
    onChanged('${picked.year}-$month-$day');
  }

  SliverPadding _buildLoadingSliver() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 18,
                      width: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(minHeight: 6, color: Colors.grey.shade300),
                  ],
                ),
              ),
            );
          },
          childCount: 4,
        ),
      ),
    );
  }

  SliverFillRemaining _buildEmptySliver(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 80),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.6)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.event_available_outlined, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'No meetings match your filters',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your filters or add a fresh meeting to keep your pipeline full.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: actionLoading ? null : onAddMeeting,
                icon: const Icon(Icons.add),
                label: const Text('Create Meeting'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMeetingCard(BuildContext context, SalesExecutiveMeeting meeting) {
    final bool isHotelOnly = meeting.hotelId.isNotEmpty && meeting.agentId.isEmpty;
    final bool isAgentOnly = meeting.agentId.isNotEmpty && meeting.hotelId.isEmpty;
    final Color accentColor = isHotelOnly
        ? Colors.blue.shade500
        : isAgentOnly
            ? Colors.green.shade500
            : Theme.of(context).colorScheme.primary;
    final IconData accentIcon = isHotelOnly
        ? Icons.apartment
        : isAgentOnly
            ? Icons.person_outline
            : Icons.handshake_outlined;
    final String entityLabel = isHotelOnly
        ? 'Hotel'
        : isAgentOnly
            ? 'Agent'
            : 'Entity';
    final String primaryName = meeting.agentId.isNotEmpty
        ? _lookupLabel(agents, meeting.agentId)
        : _lookupLabel(hotels, meeting.hotelId);
    final Color statusColor = _statusColor(context, meeting.status);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => onViewDetails(meeting),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: accentColor.withOpacity(0.12),
                    child: Icon(accentIcon, color: accentColor),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          primaryName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          entityLabel,
                          style: TextStyle(color: accentColor, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          meeting.status.isEmpty ? 'pending' : meeting.status,
                          style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _metaRow(
                context,
                label: 'Hotel',
                value: _lookupLabel(hotels, meeting.hotelId),
                icon: Icons.bed_outlined,
              ),
              const SizedBox(height: 6),
              _metaRow(
                context,
                label: 'Interest / Next Follow-up',
                value:
                    '${meeting.agentInterestLevel.isEmpty ? 'NA' : meeting.agentInterestLevel} • ${meeting.nextFollowUpDate.isEmpty ? 'Not set' : meeting.nextFollowUpDate}',
                icon: Icons.trending_up,
              ),
              const SizedBox(height: 6),
              _metaRow(
                context,
                label: 'Expected Room Nights',
                value: meeting.expectedRoomNight.isEmpty ? 'NA' : meeting.expectedRoomNight,
                icon: Icons.nights_stay_outlined,
              ),
              const SizedBox(height: 6),
              _metaRow(
                context,
                label: 'Agenda',
                value: meeting.agendaOfMeeting.isEmpty ? 'NA' : meeting.agendaOfMeeting,
                icon: Icons.list_alt,
              ),
              const SizedBox(height: 6),
              _metaRow(
                context,
                label: 'Action Points',
                value: meeting.keyDiscussionPoints.isEmpty ? 'NA' : meeting.keyDiscussionPoints,
                icon: Icons.flag_outlined,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton.icon(
                    onPressed: actionLoading ? null : () => onEditMeeting(meeting),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: actionLoading ? null : () => onDeleteMeeting(meeting),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaRow(BuildContext context, {required String label, required String value, required IconData icon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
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
}

class _FilterOption {
  const _FilterOption({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;
}

class _StatTileData {
  const _StatTileData({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;
}
