import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meetings_service.dart';
import 'sales_executive_add_meeting_part.dart';
import 'sales_executive_edit_meeting_part.dart';
import 'sales_executive_meetings_listing_part.dart';

class SalesExecutiveMeetingsScreen extends StatefulWidget {
  const SalesExecutiveMeetingsScreen({super.key});

  @override
  State<SalesExecutiveMeetingsScreen> createState() =>
      _SalesExecutiveMeetingsScreenState();
}

class _SalesExecutiveMeetingsScreenState
    extends State<SalesExecutiveMeetingsScreen> {
  final SalesExecutiveMeetingsService _service =
      const SalesExecutiveMeetingsService();
  final TextEditingController _searchController = TextEditingController();

  List<SalesExecutiveMeeting> _meetings = <SalesExecutiveMeeting>[];
  List<SalesExecutiveLookupItem> _agents = <SalesExecutiveLookupItem>[];
  List<SalesExecutiveLookupItem> _hotels = <SalesExecutiveLookupItem>[];

  bool _loading = true;
  bool _actionLoading = false;

  String _dateFilter = 'all';
  String _customFrom = '';
  String _customTo = '';
  String _entityFilter = 'all';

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
        _service.getMeetings(),
        _service.getAgents(),
        _service.getHotels(),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _meetings = results[0] as List<SalesExecutiveMeeting>;
        _agents = results[1] as List<SalesExecutiveLookupItem>;
        _hotels = results[2] as List<SalesExecutiveLookupItem>;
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

  List<SalesExecutiveMeeting> get _filteredMeetings {
    final String query = _searchController.text.trim().toLowerCase();
    Iterable<SalesExecutiveMeeting> filtered = _meetings;

    if (_dateFilter != 'all') {
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);

      if (_dateFilter == '7') {
        final DateTime from = today.subtract(const Duration(days: 7));
        filtered = filtered.where((SalesExecutiveMeeting meeting) {
          final DateTime? date = DateTime.tryParse(meeting.visitDate);
          return date != null && !date.isBefore(from);
        });
      } else if (_dateFilter == '15') {
        final DateTime from = today.subtract(const Duration(days: 15));
        filtered = filtered.where((SalesExecutiveMeeting meeting) {
          final DateTime? date = DateTime.tryParse(meeting.visitDate);
          return date != null && !date.isBefore(from);
        });
      } else if (_dateFilter == 'custom' &&
          _customFrom.trim().isNotEmpty &&
          _customTo.trim().isNotEmpty) {
        final DateTime? from = DateTime.tryParse(_customFrom);
        final DateTime? to = DateTime.tryParse(_customTo);
        if (from != null && to != null) {
          filtered = filtered.where((SalesExecutiveMeeting meeting) {
            final DateTime? date = DateTime.tryParse(meeting.visitDate);
            return date != null &&
                !date.isBefore(from) &&
                !date.isAfter(to);
          });
        }
      }
    }

    if (_entityFilter == 'agent') {
      filtered = filtered.where((SalesExecutiveMeeting m) => m.agentId.isNotEmpty);
    } else if (_entityFilter == 'hotel') {
      filtered = filtered.where((SalesExecutiveMeeting m) => m.hotelId.isNotEmpty);
    }

    if (query.isNotEmpty) {
      filtered = filtered.where((SalesExecutiveMeeting meeting) {
        final String agentName = _lookupLabel(_agents, meeting.agentId).toLowerCase();
        final String hotelName = _lookupLabel(_hotels, meeting.hotelId).toLowerCase();

        return meeting.id.toLowerCase().contains(query) ||
            meeting.city.toLowerCase().contains(query) ||
            meeting.contactPerson.toLowerCase().contains(query) ||
            meeting.status.toLowerCase().contains(query) ||
            agentName.contains(query) ||
            hotelName.contains(query);
      });
    }

    final List<SalesExecutiveMeeting> sorted = filtered.toList()
      ..sort(
        (SalesExecutiveMeeting a, SalesExecutiveMeeting b) =>
            b.visitDate.compareTo(a.visitDate),
      );

    return sorted;
  }

  Future<void> _openAddMeetingDialog() async {
    final SalesExecutiveMeetingPayload? payload =
        await showSalesExecutiveAddMeetingDialog(
      context: context,
      agents: _agents,
      hotels: _hotels,
      actionLoading: _actionLoading,
    );

    if (payload == null) {
      return;
    }

    setState(() => _actionLoading = true);

    try {
      await _service.createMeeting(payload);
      if (!mounted) return;
      await _loadPageData();
      if (!mounted) return;
      _showSnack('Meeting added successfully');
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _openEditMeetingDialog(SalesExecutiveMeeting meeting) async {
    final SalesExecutiveMeetingPayload? payload =
        await showSalesExecutiveEditMeetingDialog(
      context: context,
      meeting: meeting,
      agents: _agents,
      hotels: _hotels,
      actionLoading: _actionLoading,
    );

    if (payload == null) {
      return;
    }

    setState(() => _actionLoading = true);

    try {
      await _service.updateMeeting(id: meeting.id, payload: payload);
      if (!mounted) return;
      await _loadPageData();
      if (!mounted) return;
      _showSnack('Meeting updated successfully');
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _deleteMeeting(SalesExecutiveMeeting meeting) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Meeting'),
          content: const Text('Are you sure you want to delete this meeting?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    setState(() => _actionLoading = true);

    try {
      await _service.deleteMeeting(meeting.id);
      if (!mounted) return;
      await _loadPageData();
      if (!mounted) return;
      _showSnack('Meeting deleted successfully');
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _showMeetingDetails(SalesExecutiveMeeting meeting) async {
    String value(String input) => input.trim().isEmpty ? 'NA' : input;

    final String agentOrHotel = meeting.agentId.isNotEmpty
        ? _lookupLabel(_agents, meeting.agentId)
        : _lookupLabel(_hotels, meeting.hotelId);

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Meeting Details'),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _detailRow('Visit Date', value(meeting.visitDate)),
                  _detailRow('City', value(meeting.city)),
                  _detailRow('Agent', value(agentOrHotel)),
                  _detailRow('Contact Person', value(meeting.contactPerson)),
                  _detailRow('Designation', value(meeting.designation)),
                  _detailRow('Type of Agent', value(meeting.typeOfAgent)),
                  _detailRow('Hotel', value(_lookupLabel(_hotels, meeting.hotelId))),
                  _detailRow('Expected Room Night', value(meeting.expectedRoomNight)),
                  _detailRow('Season', value(meeting.season)),
                  _detailRow('Rate Shared', value(meeting.rateShared)),
                  _detailRow('Agent Interest Level', value(meeting.agentInterestLevel)),
                  _detailRow('Status', value(meeting.status)),
                  _detailRow('Next Follow-up Date', value(meeting.nextFollowUpDate)),
                  _detailRow('Due Date', value(meeting.dueDate)),
                  _detailRow('Area of Meeting', value(meeting.areaOfMeeting)),
                  _detailRow('Purpose of Visit', value(meeting.purposeOfVisit)),
                  _detailRow('Action Points', value(meeting.keyDiscussionPoints)),
                  _detailRow('Client Profile', value(meeting.clientProfile)),
                  _detailRow('Special Requirements', value(meeting.specialRequirements)),
                  _detailRow(
                    'Competitor Hotel',
                    value(_lookupLabel(_hotels, meeting.competitorHotelId)),
                  ),
                  _detailRow('Remarks', value(meeting.remarks)),
                  _detailRow('Notes', value(meeting.description)),
                  _detailRow('Agenda of Meeting', value(meeting.agendaOfMeeting)),
                  _detailRow('Minutes of Meeting (MOM)', value(meeting.minutesOfMeeting)),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showSnack(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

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

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 2),
          Text(value),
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
        title: const Text('Meetings'),
        actions: <Widget>[
          IconButton(
            onPressed: _actionLoading ? null : _openAddMeetingDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Add Meeting',
          ),
        ],
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetings,
      ),
      body: SalesExecutiveMeetingsListingPart(
        meetings: _filteredMeetings,
        loading: _loading,
        searchController: _searchController,
        onSearchChanged: (_) => setState(() {}),
        dateFilter: _dateFilter,
        customFrom: _customFrom,
        customTo: _customTo,
        entityFilter: _entityFilter,
        onDateFilterChanged: (String value) => setState(() => _dateFilter = value),
        onCustomFromChanged: (String value) => setState(() => _customFrom = value),
        onCustomToChanged: (String value) => setState(() => _customTo = value),
        onEntityFilterChanged: (String value) => setState(() => _entityFilter = value),
        onAddMeeting: _openAddMeetingDialog,
        onEditMeeting: _openEditMeetingDialog,
        onDeleteMeeting: _deleteMeeting,
        onViewDetails: _showMeetingDetails,
        onRefresh: _loadPageData,
        agents: _agents,
        hotels: _hotels,
        actionLoading: _actionLoading,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _actionLoading ? null : _openAddMeetingDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Meeting'),
      ),
    );
  }
}
