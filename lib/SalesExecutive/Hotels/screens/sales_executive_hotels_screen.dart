import 'dart:math';

import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../../Meetings/screens/sales_executive_add_meeting_part.dart';
import '../../Meetings/services/sales_executive_meetings_service.dart';
import '../models/sales_executive_hotel.dart';
import '../services/sales_executive_hotels_service.dart';

class SalesExecutiveHotelsScreen extends StatefulWidget {
  const SalesExecutiveHotelsScreen({super.key});

  @override
  State<SalesExecutiveHotelsScreen> createState() =>
      _SalesExecutiveHotelsScreenState();
}

class _SalesExecutiveHotelsScreenState
    extends State<SalesExecutiveHotelsScreen> {
  final SalesExecutiveHotelsService _hotelsService =
      const SalesExecutiveHotelsService();
  final SalesExecutiveMeetingsService _meetingsService =
      const SalesExecutiveMeetingsService();
  final TextEditingController _searchController = TextEditingController();

  bool _loading = true;
  bool _actionLoading = false;
  bool _meetingLoaderVisible = false;

  List<SalesExecutiveHotel> _hotels = <SalesExecutiveHotel>[];
  List<SalesExecutiveLookupItem> _agentLookups =
      <SalesExecutiveLookupItem>[];
  List<SalesExecutiveLookupItem> _hotelLookups =
      <SalesExecutiveLookupItem>[];

  final Map<String, List<SalesExecutiveMeeting>> _meetingsCache =
      <String, List<SalesExecutiveMeeting>>{};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    try {
      final List<dynamic> results = await Future.wait<dynamic>(
        <Future<dynamic>>[
          _hotelsService.fetchHotels(),
          _meetingsService.getAgents(),
        ],
      );

      if (!mounted) {
        return;
      }

      final List<SalesExecutiveHotel> hotels =
          results[0] as List<SalesExecutiveHotel>;
      final List<SalesExecutiveLookupItem> hotelLookups = hotels
          .map(
            (SalesExecutiveHotel hotel) => SalesExecutiveLookupItem(
              id: hotel.id,
              label: hotel.displayName,
            ),
          )
          .toList();

      setState(() {
        _hotels = hotels;
        _hotelLookups = hotelLookups;
        _agentLookups = results[1] as List<SalesExecutiveLookupItem>;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<SalesExecutiveHotel> get _filteredHotels {
    final String query = _searchController.text.trim().toLowerCase();
    final List<SalesExecutiveHotel> filtered = query.isEmpty
        ? List<SalesExecutiveHotel>.from(_hotels)
        : _hotels.where((SalesExecutiveHotel hotel) {
            return hotel.displayName.toLowerCase().contains(query) ||
                hotel.city.toLowerCase().contains(query);
          }).toList();

    filtered.sort((SalesExecutiveHotel a, SalesExecutiveHotel b) =>
        a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    return filtered;
  }

  Future<void> _openHotelDetails(SalesExecutiveHotel hotel) async {
    final List<SalesExecutiveMeeting> meetings =
        await _getMeetingsForHotel(hotel.id);
    if (!mounted) {
      return;
    }

    final SalesExecutiveMeeting? upcoming = _findUpcomingMeeting(meetings);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: _HotelDetailsSheet(
              hotel: hotel,
              meetings: meetings,
              upcomingMeeting: upcoming,
              disableCreate: _actionLoading || upcoming != null,
              onCreateMeeting: () {
                Navigator.of(sheetContext).pop();
                _createMeetingFromHotel(hotel);
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _openMeetingHistory(SalesExecutiveHotel hotel) async {
    final List<SalesExecutiveMeeting> meetings =
        await _getMeetingsForHotel(hotel.id);
    if (!mounted) {
      return;
    }

    final List<SalesExecutiveMeeting> history =
        _pastMeetings(meetings);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: _MeetingHistorySheet(
            hotelName: hotel.displayName,
            meetings: history,
          ),
        );
      },
    );
  }

  Future<void> _createMeetingFromHotel(SalesExecutiveHotel hotel) async {
    final SalesExecutiveHotelContact? primaryContact = hotel.primaryContact;

    final SalesExecutiveMeetingPayload? payload =
        await showSalesExecutiveAddMeetingDialog(
      context: context,
      agents: _agentLookups,
      hotels: _hotelLookups,
      actionLoading: _actionLoading,
      initialHotelId: hotel.id,
      initialCity: hotel.city,
      initialContactPerson:
          primaryContact?.contactPerson ?? hotel.contactPerson,
    );

    if (payload == null) {
      return;
    }

    setState(() => _actionLoading = true);

    try {
      await _meetingsService.createMeeting(payload);
      if (!mounted) {
        return;
      }
      _showSnack('Meeting created successfully');
      _meetingsCache.remove(hotel.id);
    } catch (e) {
      if (!mounted) {
        return;
      }
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _actionLoading = false);
      }
    }
  }

  Future<List<SalesExecutiveMeeting>> _getMeetingsForHotel(
      String hotelId) async {
    if (_meetingsCache.containsKey(hotelId)) {
      return _meetingsCache[hotelId]!;
    }

    if (!mounted) {
      return <SalesExecutiveMeeting>[];
    }

    _showBlockingLoader();
    try {
      final List<SalesExecutiveMeeting> meetings =
          await _meetingsService.getMeetings(hotelId: hotelId);
      final List<SalesExecutiveMeeting> filtered = meetings
          .where((SalesExecutiveMeeting meeting) => meeting.hotelId == hotelId)
          .toList();
      _meetingsCache[hotelId] = filtered;
      return filtered;
    } catch (e) {
      if (mounted) {
        _showSnack(e.toString().replaceFirst('Exception: ', ''));
      }
      return <SalesExecutiveMeeting>[];
    } finally {
      _hideBlockingLoader();
    }
  }

  void _showBlockingLoader() {
    if (_meetingLoaderVisible || !mounted) {
      return;
    }
    _meetingLoaderVisible = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  void _hideBlockingLoader() {
    if (!_meetingLoaderVisible || !mounted) {
      return;
    }
    Navigator.of(context, rootNavigator: true).pop();
    _meetingLoaderVisible = false;
  }

  SalesExecutiveMeeting? _findUpcomingMeeting(
      List<SalesExecutiveMeeting> meetings) {
    final DateTime today = DateTime.now();
    final DateTime todayOnly = DateTime(today.year, today.month, today.day);

    final List<SalesExecutiveMeeting> upcoming = meetings
        .where((SalesExecutiveMeeting meeting) {
          final DateTime? visit = _parseDate(meeting.visitDate);
          if (visit == null) {
            return false;
          }
          final DateTime normalized =
              DateTime(visit.year, visit.month, visit.day);
          return !normalized.isBefore(todayOnly);
        })
        .toList()
      ..sort((SalesExecutiveMeeting a, SalesExecutiveMeeting b) {
        final DateTime visitA =
            _parseDate(a.visitDate) ?? DateTime.now();
        final DateTime visitB =
            _parseDate(b.visitDate) ?? DateTime.now();
        return visitA.compareTo(visitB);
      });

    if (upcoming.isEmpty) {
      return null;
    }

    return upcoming.first;
  }

  List<SalesExecutiveMeeting> _pastMeetings(
      List<SalesExecutiveMeeting> meetings) {
    final DateTime today = DateTime.now();
    final DateTime todayOnly = DateTime(today.year, today.month, today.day);

    final List<SalesExecutiveMeeting> history = meetings
        .where((SalesExecutiveMeeting meeting) {
          final DateTime? visit = _parseDate(meeting.visitDate);
          if (visit == null) {
            return false;
          }
          final DateTime normalized =
              DateTime(visit.year, visit.month, visit.day);
          return normalized.isBefore(todayOnly);
        })
        .toList()
      ..sort((SalesExecutiveMeeting a, SalesExecutiveMeeting b) {
        final DateTime visitA =
            _parseDate(a.visitDate) ?? DateTime.now();
        final DateTime visitB =
            _parseDate(b.visitDate) ?? DateTime.now();
        return visitB.compareTo(visitA);
      });

    return history;
  }

  DateTime? _parseDate(String raw) {
    if (raw.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw.trim());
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
        title: const Text('Hotels List'),
        actions: <Widget>[
          IconButton(
            onPressed: _loading ? null : _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeHotels,
      ),
      body: Column(
        children: <Widget>[
          _SearchHeader(
            controller: _searchController,
            totalHotels: _hotels.length,
            onChanged: () => setState(() {}),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: _buildListView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView() {
    if (_loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 120),
        children: const <Widget>[
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final List<SalesExecutiveHotel> hotels = _filteredHotels;
    if (hotels.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
        children: const <Widget>[
          _EmptyState(),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: hotels.length,
      itemBuilder: (BuildContext context, int index) {
        final SalesExecutiveHotel hotel = hotels[index];
        return _HotelCard(
          hotel: hotel,
          disableActions: _actionLoading,
          onViewDetails: () => _openHotelDetails(hotel),
          onViewHistory: () => _openMeetingHistory(hotel),
          onCreateMeeting: () => _createMeetingFromHotel(hotel),
        );
      },
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({
    required this.controller,
    required this.totalHotels,
    required this.onChanged,
  });

  final TextEditingController controller;
  final int totalHotels;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: controller,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              hintText: 'Search by hotel or city',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.clear();
                        onChanged();
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Total Hotels: $totalHotels',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _HotelCard extends StatelessWidget {
  const _HotelCard({
    required this.hotel,
    required this.disableActions,
    required this.onViewDetails,
    required this.onViewHistory,
    required this.onCreateMeeting,
  });

  final SalesExecutiveHotel hotel;
  final bool disableActions;
  final VoidCallback onViewDetails;
  final VoidCallback onViewHistory;
  final VoidCallback onCreateMeeting;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final SalesExecutiveHotelContact? primaryContact = hotel.primaryContact;
    final String contactName =
        primaryContact?.contactPerson ?? hotel.contactPerson;
    final String contactPhone =
        primaryContact?.contactNumber ?? hotel.phone;
    final String contactEmail = primaryContact?.email ?? hotel.email;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _Avatar(hotel: hotel),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        hotel.displayName,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hotel.city.isEmpty ? 'City NA' : hotel.city,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.hotel, size: 16),
                  label: Text(
                    hotel.rating <= 0 ? 'NR' : '${hotel.rating} ★',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                _InfoChip(
                  icon: Icons.person_outline,
                  label: contactName.isEmpty ? 'Contact NA' : contactName,
                ),
                _InfoChip(
                  icon: Icons.call,
                  label: contactPhone.isEmpty ? 'Phone NA' : contactPhone,
                ),
                _InfoChip(
                  icon: Icons.mail_outline,
                  label: contactEmail.isEmpty ? 'Email NA' : contactEmail,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: disableActions ? null : onViewDetails,
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('View Details'),
                ),
                OutlinedButton.icon(
                  onPressed: disableActions ? null : onViewHistory,
                  icon: const Icon(Icons.history),
                  label: const Text('History'),
                ),
                FilledButton.icon(
                  onPressed: disableActions ? null : onCreateMeeting,
                  icon: const Icon(Icons.add),
                  label: const Text('Create Meeting'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.hotel});

  final SalesExecutiveHotel hotel;

  @override
  Widget build(BuildContext context) {
    final Color fallbackColor =
        Theme.of(context).colorScheme.primary.withOpacity(0.12);

    if (hotel.profileImageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 24,
        backgroundColor: fallbackColor,
        backgroundImage: NetworkImage(hotel.profileImageUrl),
      );
    }

    return CircleAvatar(
      radius: 24,
      backgroundColor: fallbackColor,
      child: Text(
        hotel.initials,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(
          Icons.hotel_outlined,
          size: 64,
          color: Colors.grey.shade400,
        ),
        const SizedBox(height: 12),
        Text(
          'No hotels match your search',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        const Text(
          'Try adjusting the filters or refresh the list.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _HotelDetailsSheet extends StatelessWidget {
  const _HotelDetailsSheet({
    required this.hotel,
    required this.meetings,
    required this.upcomingMeeting,
    required this.disableCreate,
    required this.onCreateMeeting,
  });

  final SalesExecutiveHotel hotel;
  final List<SalesExecutiveMeeting> meetings;
  final SalesExecutiveMeeting? upcomingMeeting;
  final bool disableCreate;
  final VoidCallback onCreateMeeting;

  @override
  Widget build(BuildContext context) {
    final SalesExecutiveHotelContact? primaryContact = hotel.primaryContact;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _Avatar(hotel: hotel),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        hotel.displayName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(hotel.city.isEmpty ? 'City NA' : hotel.city),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Hotel Information',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _DetailRow(
              label: 'Primary Contact',
              value: primaryContact?.contactPerson ?? hotel.contactPerson,
            ),
            _DetailRow(
              label: 'Phone',
              value: primaryContact?.contactNumber ?? hotel.phone,
            ),
            _DetailRow(
              label: 'Email',
              value: primaryContact?.email ?? hotel.email,
            ),
            const SizedBox(height: 12),
            Text(
              'All Contacts',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (hotel.contacts.isEmpty)
              const Text('No contacts available')
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: hotel.contacts
                    .map(
                      (SalesExecutiveHotelContact contact) => _ContactCard(
                        contact: contact,
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 16),
            if (upcomingMeeting != null)
              _UpcomingMeetingCard(meeting: upcomingMeeting!)
            else
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Text('No upcoming meetings scheduled'),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: disableCreate ? null : onCreateMeeting,
              icon: const Icon(Icons.add),
              label: const Text('Create Meeting'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 2),
          Text(value.isEmpty ? 'NA' : value),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final SalesExecutiveHotelContact contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: min(MediaQuery.of(context).size.width - 60, 280),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  contact.contactPerson.isEmpty
                      ? 'Contact NA'
                      : contact.contactPerson,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (contact.isPrimary)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Primary',
                    style: TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(contact.designation.isEmpty ? 'Designation NA' : contact.designation),
          const SizedBox(height: 4),
          Text(contact.contactNumber.isEmpty ? 'Phone NA' : contact.contactNumber),
          const SizedBox(height: 4),
          Text(contact.email.isEmpty ? 'Email NA' : contact.email),
        ],
      ),
    );
  }
}

class _UpcomingMeetingCard extends StatelessWidget {
  const _UpcomingMeetingCard({required this.meeting});

  final SalesExecutiveMeeting meeting;

  Color _statusColor(BuildContext context) {
    switch (meeting.status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Upcoming Meeting',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _DetailRow(label: 'Date', value: meeting.visitDate),
          _DetailRow(label: 'Purpose', value: meeting.purposeOfVisit),
          _DetailRow(label: 'Contact', value: meeting.contactPerson),
          Row(
            children: <Widget>[
              const Text('Status: '),
              Text(
                meeting.status.isEmpty ? 'NA' : meeting.status,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _statusColor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MeetingHistorySheet extends StatelessWidget {
  const _MeetingHistorySheet({
    required this.hotelName,
    required this.meetings,
  });

  final String hotelName;
  final List<SalesExecutiveMeeting> meetings;

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = min(
      MediaQuery.of(context).size.height * 0.8,
      520,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Meeting History — $hotelName',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (meetings.isEmpty)
            SizedBox(
              height: maxHeight,
              child: const Center(
                child: Text('No past meetings found'),
              ),
            )
          else
            SizedBox(
              height: maxHeight,
              child: ListView.separated(
                itemCount: meetings.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final SalesExecutiveMeeting meeting = meetings[index];
                  return ListTile(
                    title: Text(meeting.visitDate.isEmpty
                        ? 'Date NA'
                        : meeting.visitDate),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(meeting.purposeOfVisit.isEmpty
                            ? 'Purpose NA'
                            : meeting.purposeOfVisit),
                        const SizedBox(height: 2),
                        Text(meeting.contactPerson.isEmpty
                            ? 'Contact NA'
                            : meeting.contactPerson),
                      ],
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: _statusColor(meeting.status).withOpacity(0.1),
                      ),
                      child: Text(
                        meeting.status.isEmpty ? 'NA' : meeting.status,
                        style: TextStyle(
                          color: _statusColor(meeting.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
