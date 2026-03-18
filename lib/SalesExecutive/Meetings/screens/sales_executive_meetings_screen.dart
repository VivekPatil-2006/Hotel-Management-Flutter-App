import 'package:flutter/material.dart';

import '../../Drawer/widgets/sales_executive_drawer.dart';
import '../services/sales_executive_meetings_service.dart';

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
    final List<SalesExecutiveMeeting> sorted = <SalesExecutiveMeeting>[
      ..._meetings,
    ]..sort(
        (SalesExecutiveMeeting a, SalesExecutiveMeeting b) =>
            b.visitDate.compareTo(a.visitDate),
      );

    if (query.isEmpty) {
      return sorted;
    }

    return sorted.where((SalesExecutiveMeeting meeting) {
      final String agentName = _lookupLabel(_agents, meeting.agentId).toLowerCase();
      final String hotelName = _lookupLabel(_hotels, meeting.hotelId).toLowerCase();

      return meeting.id.toLowerCase().contains(query) ||
          meeting.city.toLowerCase().contains(query) ||
          meeting.contactPerson.toLowerCase().contains(query) ||
          meeting.status.toLowerCase().contains(query) ||
          agentName.contains(query) ||
          hotelName.contains(query);
    }).toList();
  }

  Future<void> _openMeetingForm([SalesExecutiveMeeting? meeting]) async {
    final bool? refresh = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return _MeetingFormDialog(
          meeting: meeting,
          agents: _agents,
          hotels: _hotels,
          actionLoading: _actionLoading,
          onSave: _saveMeeting,
        );
      },
    );

    if (refresh == true) {
      await _loadPageData();
    }
  }

  Future<bool> _saveMeeting({
    required SalesExecutiveMeetingPayload payload,
    String? meetingId,
  }) async {
    setState(() {
      _actionLoading = true;
    });

    try {
      if (meetingId == null || meetingId.isEmpty) {
        await _service.createMeeting(payload);
        _showSnack('Meeting added successfully');
      } else {
        await _service.updateMeeting(id: meetingId, payload: payload);
        _showSnack('Meeting updated successfully');
      }

      return true;
    } catch (e) {
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _actionLoading = false;
        });
      }
    }
  }

  Future<void> _deleteMeeting(SalesExecutiveMeeting meeting) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Meeting'),
          content: const Text('Are you sure? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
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
      await _service.deleteMeeting(meeting.id);
      _showSnack('Meeting deleted successfully');
      await _loadPageData();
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

  Future<void> _showMeetingDetails(SalesExecutiveMeeting meeting) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Meeting Details'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _detailRow('Visit Date', meeting.visitDate),
                  _detailRow('City', meeting.city),
                  _detailRow('Agent', _lookupLabel(_agents, meeting.agentId)),
                  _detailRow('Contact Person', meeting.contactPerson),
                  _detailRow('Designation', meeting.designation),
                  _detailRow('Type of Agent', meeting.typeOfAgent),
                  _detailRow('Hotel', _lookupLabel(_hotels, meeting.hotelId)),
                  _detailRow('Purpose of Visit', meeting.purposeOfVisit),
                  _detailRow('Action Points', meeting.keyDiscussionPoints),
                  _detailRow('Client Profile', meeting.clientProfile),
                  _detailRow('Expected Room Night', meeting.expectedRoomNight),
                  _detailRow('Season', meeting.season),
                  _detailRow('Rate Shared', meeting.rateShared),
                  _detailRow('Special Requirements', meeting.specialRequirements),
                  _detailRow(
                    'Competitor Hotel',
                    _lookupLabel(_hotels, meeting.competitorHotelId),
                  ),
                  _detailRow('Agent Interest Level', meeting.agentInterestLevel),
                  _detailRow('Next Follow-up Date', meeting.nextFollowUpDate),
                  _detailRow('Status', meeting.status),
                  _detailRow('Due Date', meeting.dueDate),
                  _detailRow('Remarks', meeting.remarks),
                  _detailRow('Notes', meeting.description),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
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

  String _lookupLabel(
    List<SalesExecutiveLookupItem> items,
    String id,
  ) {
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

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 2),
          Text(value.trim().isEmpty ? 'NA' : value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<SalesExecutiveMeeting> filtered = _filteredMeetings;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Meetings'),
        actions: <Widget>[
          IconButton(
            onPressed: _actionLoading ? null : () => _openMeetingForm(),
            icon: const Icon(Icons.add),
            tooltip: 'Add Meeting',
          ),
        ],
      ),
      drawer: const SalesExecutiveDrawer(
        currentRoute: SalesExecutiveDrawer.routeMeetings,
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
                hintText: 'Search by city, agent, hotel or id...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No meetings found'))
                    : RefreshIndicator(
                        onRefresh: _loadPageData,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (BuildContext context, int index) {
                            final SalesExecutiveMeeting meeting = filtered[index];
                            final Color statusColor =
                                _statusColor(context, meeting.status);

                            return Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _showMeetingDetails(meeting),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  _lookupLabel(
                                                    _agents,
                                                    meeting.agentId,
                                                  ),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium,
                                                ),
                                                const SizedBox(height: 6),
                                                Wrap(
                                                  spacing: 8,
                                                  runSpacing: 6,
                                                  children: <Widget>[
                                                    _infoChip(meeting.visitDate),
                                                    _infoChip(
                                                      meeting.city.isEmpty
                                                          ? 'NA'
                                                          : meeting.city,
                                                    ),
                                                    _infoChip(
                                                      meeting.contactPerson.isEmpty
                                                          ? 'NA'
                                                          : meeting.contactPerson,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              meeting.status.isEmpty
                                                  ? 'pending'
                                                  : meeting.status,
                                              style: TextStyle(
                                                color: statusColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Hotel: ${_lookupLabel(_hotels, meeting.hotelId)}',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Interest: ${meeting.agentInterestLevel.isEmpty ? 'NA' : meeting.agentInterestLevel} • Next Follow-up: ${meeting.nextFollowUpDate.isEmpty ? 'Not set' : meeting.nextFollowUpDate}',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Expected RN: ${meeting.expectedRoomNight.isEmpty ? 'NA' : meeting.expectedRoomNight}',
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Wrap(
                                          spacing: 4,
                                          children: <Widget>[
                                            IconButton(
                                              onPressed: _actionLoading
                                                  ? null
                                                  : () => _openMeetingForm(meeting),
                                              icon: const Icon(Icons.edit_outlined),
                                              tooltip: 'Edit',
                                            ),
                                            IconButton(
                                              onPressed: _actionLoading
                                                  ? null
                                                  : () => _deleteMeeting(meeting),
                                              icon: const Icon(Icons.delete_outline),
                                              tooltip: 'Delete',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _actionLoading ? null : () => _openMeetingForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Meeting'),
      ),
    );
  }

  Widget _infoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

class _MeetingFormDialog extends StatefulWidget {
  const _MeetingFormDialog({
    required this.meeting,
    required this.agents,
    required this.hotels,
    required this.actionLoading,
    required this.onSave,
  });

  final SalesExecutiveMeeting? meeting;
  final List<SalesExecutiveLookupItem> agents;
  final List<SalesExecutiveLookupItem> hotels;
  final bool actionLoading;
  final Future<bool> Function({
    required SalesExecutiveMeetingPayload payload,
    String? meetingId,
  }) onSave;

  @override
  State<_MeetingFormDialog> createState() => _MeetingFormDialogState();
}

class _MeetingFormDialogState extends State<_MeetingFormDialog> {
  late final TextEditingController _visitDateController;
  late final TextEditingController _cityController;
  late final TextEditingController _contactPersonController;
  late final TextEditingController _designationController;
  late final TextEditingController _typeOfAgentController;
  late final TextEditingController _purposeController;
  late final TextEditingController _actionPointsController;
  late final TextEditingController _clientProfileController;
  late final TextEditingController _expectedRoomNightController;
  late final TextEditingController _seasonController;
  late final TextEditingController _specialRequirementsController;
  late final TextEditingController _nextFollowUpController;
  late final TextEditingController _remarksController;
  late final TextEditingController _notesController;
  late final TextEditingController _dueDateController;

  late String _agentId;
  late String _hotelId;
  late String _competitorHotelId;
  late String _rateShared;
  late String _interestLevel;
  late String _status;
  bool _saving = false;

  bool get _isEditing => widget.meeting != null;

  @override
  void initState() {
    super.initState();
    final SalesExecutiveMeeting? meeting = widget.meeting;

    _visitDateController = TextEditingController(text: meeting?.visitDate ?? '');
    _cityController = TextEditingController(text: meeting?.city ?? '');
    _contactPersonController =
        TextEditingController(text: meeting?.contactPerson ?? '');
    _designationController =
        TextEditingController(text: meeting?.designation ?? '');
    _typeOfAgentController =
        TextEditingController(text: meeting?.typeOfAgent ?? '');
    _purposeController =
        TextEditingController(text: meeting?.purposeOfVisit ?? '');
    _actionPointsController =
        TextEditingController(text: meeting?.keyDiscussionPoints ?? '');
    _clientProfileController =
        TextEditingController(text: meeting?.clientProfile ?? '');
    _expectedRoomNightController =
        TextEditingController(text: meeting?.expectedRoomNight ?? '');
    _seasonController = TextEditingController(text: meeting?.season ?? '');
    _specialRequirementsController =
        TextEditingController(text: meeting?.specialRequirements ?? '');
    _nextFollowUpController =
        TextEditingController(text: meeting?.nextFollowUpDate ?? '');
    _remarksController = TextEditingController(text: meeting?.remarks ?? '');
    _notesController = TextEditingController(text: meeting?.description ?? '');
    _dueDateController = TextEditingController(text: meeting?.dueDate ?? '');

    _agentId = meeting?.agentId ?? '';
    _hotelId = meeting?.hotelId ?? '';
    _competitorHotelId = meeting?.competitorHotelId ?? '';
    _rateShared = (meeting?.rateShared ?? 'no').isEmpty
        ? 'no'
        : (meeting?.rateShared ?? 'no');
    _interestLevel = (meeting?.agentInterestLevel ?? 'medium').isEmpty
        ? 'medium'
        : (meeting?.agentInterestLevel ?? 'medium');
    _status = (meeting?.status ?? 'pending').isEmpty
        ? 'pending'
        : (meeting?.status ?? 'pending');
  }

  @override
  void dispose() {
    _visitDateController.dispose();
    _cityController.dispose();
    _contactPersonController.dispose();
    _designationController.dispose();
    _typeOfAgentController.dispose();
    _purposeController.dispose();
    _actionPointsController.dispose();
    _clientProfileController.dispose();
    _expectedRoomNightController.dispose();
    _seasonController.dispose();
    _specialRequirementsController.dispose();
    _nextFollowUpController.dispose();
    _remarksController.dispose();
    _notesController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = _parseDate(controller.text) ?? now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }

    controller.text = _toYmd(picked);
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _handleSave() async {
    if (_visitDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visit date is required')),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    final SalesExecutiveMeetingPayload payload = SalesExecutiveMeetingPayload(
      visitDate: _visitDateController.text.trim(),
      city: _cityController.text.trim(),
      agentId: _agentId,
      contactPerson: _contactPersonController.text.trim(),
      designation: _designationController.text.trim(),
      typeOfAgent: _typeOfAgentController.text.trim(),
      hotelId: _hotelId,
      purposeOfVisit: _purposeController.text.trim(),
      keyDiscussionPoints: _actionPointsController.text.trim(),
      clientProfile: _clientProfileController.text.trim(),
      expectedRoomNight: _expectedRoomNightController.text.trim(),
      season: _seasonController.text.trim(),
      rateShared: _rateShared,
      specialRequirements: _specialRequirementsController.text.trim(),
      competitorHotelId: _competitorHotelId,
      agentInterestLevel: _interestLevel,
      nextFollowUpDate: _nextFollowUpController.text.trim(),
      remarks: _remarksController.text.trim(),
      status: _status,
      description: _notesController.text.trim(),
      dueDate: _dueDateController.text.trim(),
    );

    final bool success = await widget.onSave(
      payload: payload,
      meetingId: widget.meeting?.id,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _saving = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  DateTime? _parseDate(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  String _toYmd(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final bool disableActions = _saving || widget.actionLoading;

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Meeting' : 'Add New Meeting'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildDateField(
                label: 'Visit Date *',
                controller: _visitDateController,
                onTap: () => _pickDate(_visitDateController),
              ),
              _buildTextField(
                label: 'City / Location',
                controller: _cityController,
              ),
              _buildDropdown(
                label: 'Agent',
                value: _agentId,
                items: widget.agents,
                allowNone: true,
                onChanged: (String value) {
                  setState(() {
                    _agentId = value;
                  });
                },
              ),
              _buildTextField(
                label: 'Contact Person',
                controller: _contactPersonController,
              ),
              _buildTextField(
                label: 'Designation',
                controller: _designationController,
              ),
              _buildTextField(
                label: 'Type of Agent',
                controller: _typeOfAgentController,
              ),
              _buildDropdown(
                label: 'Hotel',
                value: _hotelId,
                items: widget.hotels,
                allowNone: true,
                onChanged: (String value) {
                  setState(() {
                    _hotelId = value;
                  });
                },
              ),
              _buildTextField(
                label: 'Purpose of Visit',
                controller: _purposeController,
                maxLines: 2,
              ),
              _buildTextField(
                label: 'Action Points',
                controller: _actionPointsController,
                maxLines: 3,
              ),
              _buildTextField(
                label: 'Client Profile',
                controller: _clientProfileController,
              ),
              _buildTextField(
                label: 'Expected Room Nights',
                controller: _expectedRoomNightController,
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                label: 'Season Discussed',
                controller: _seasonController,
              ),
              _buildSimpleDropdown(
                label: 'Rate Shared',
                value: _rateShared,
                items: const <String>['yes', 'no'],
                onChanged: (String value) {
                  setState(() {
                    _rateShared = value;
                  });
                },
              ),
              _buildTextField(
                label: 'Special Requirements',
                controller: _specialRequirementsController,
              ),
              _buildDropdown(
                label: 'Competitor Hotel',
                value: _competitorHotelId,
                items: widget.hotels,
                allowNone: true,
                onChanged: (String value) {
                  setState(() {
                    _competitorHotelId = value;
                  });
                },
              ),
              _buildSimpleDropdown(
                label: 'Agent Interest Level',
                value: _interestLevel,
                items: const <String>['high', 'medium', 'low'],
                onChanged: (String value) {
                  setState(() {
                    _interestLevel = value;
                  });
                },
              ),
              _buildDateField(
                label: 'Next Follow-up Date',
                controller: _nextFollowUpController,
                onTap: () => _pickDate(_nextFollowUpController),
              ),
              _buildSimpleDropdown(
                label: 'Status',
                value: _status,
                items: const <String>['pending', 'completed', 'cancelled'],
                onChanged: (String value) {
                  setState(() {
                    _status = value;
                  });
                },
              ),
              _buildDateField(
                label: 'Due Date',
                controller: _dueDateController,
                onTap: () => _pickDate(_dueDateController),
              ),
              _buildTextField(
                label: 'Remarks',
                controller: _remarksController,
                maxLines: 3,
              ),
              _buildTextField(
                label: 'Notes',
                controller: _notesController,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: disableActions ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: disableActions ? null : _handleSave,
          child: Text(_saving ? 'Saving...' : (_isEditing ? 'Update Meeting' : 'Create Meeting')),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<SalesExecutiveLookupItem> items,
    required ValueChanged<String> onChanged,
    bool allowNone = false,
  }) {
    final List<DropdownMenuItem<String>> dropdownItems = <DropdownMenuItem<String>>[
      if (allowNone)
        const DropdownMenuItem<String>(
          value: '',
          child: Text('None'),
        ),
      ...items.map(
        (SalesExecutiveLookupItem item) => DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.label),
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value.isEmpty ? (allowNone ? '' : null) : value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: dropdownItems,
        onChanged: (String? nextValue) => onChanged(nextValue ?? ''),
      ),
    );
  }

  Widget _buildSimpleDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items
            .map(
              (String item) => DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              ),
            )
            .toList(),
        onChanged: (String? nextValue) => onChanged(nextValue ?? value),
      ),
    );
  }
}
