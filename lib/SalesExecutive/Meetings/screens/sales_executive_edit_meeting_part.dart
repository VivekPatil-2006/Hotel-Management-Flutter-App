import 'package:flutter/material.dart';

import '../services/sales_executive_meetings_service.dart';

Future<SalesExecutiveMeetingPayload?> showSalesExecutiveEditMeetingDialog({
  required BuildContext context,
  required SalesExecutiveMeeting meeting,
  required List<SalesExecutiveLookupItem> agents,
  required List<SalesExecutiveLookupItem> hotels,
  required bool actionLoading,
}) async {
  return showDialog<SalesExecutiveMeetingPayload?>(
    context: context,
    builder: (BuildContext context) {
      return _EditMeetingDialog(
        meeting: meeting,
        agents: agents,
        hotels: hotels,
        actionLoading: actionLoading,
      );
    },
  );
}

class _EditMeetingDialog extends StatefulWidget {
  const _EditMeetingDialog({
    required this.meeting,
    required this.agents,
    required this.hotels,
    required this.actionLoading,
  });

  final SalesExecutiveMeeting meeting;
  final List<SalesExecutiveLookupItem> agents;
  final List<SalesExecutiveLookupItem> hotels;
  final bool actionLoading;

  @override
  State<_EditMeetingDialog> createState() => _EditMeetingDialogState();
}

class _EditMeetingDialogState extends State<_EditMeetingDialog> {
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
  late final TextEditingController _areaOfMeetingController;
  late final TextEditingController _agendaController;
  late final TextEditingController _minutesController;

  late String _agentId;
  late String _hotelId;
  late String _competitorHotelId;
  late String _rateShared;
  late String _interestLevel;
  late String _status;

  @override
  void initState() {
    super.initState();
    final SalesExecutiveMeeting meeting = widget.meeting;

    _visitDateController = TextEditingController(text: meeting.visitDate);
    _cityController = TextEditingController(text: meeting.city);
    _contactPersonController =
        TextEditingController(text: meeting.contactPerson);
    _designationController =
        TextEditingController(text: meeting.designation);
    _typeOfAgentController =
        TextEditingController(text: meeting.typeOfAgent);
    _purposeController =
        TextEditingController(text: meeting.purposeOfVisit);
    _actionPointsController =
        TextEditingController(text: meeting.keyDiscussionPoints);
    _clientProfileController =
        TextEditingController(text: meeting.clientProfile);
    _expectedRoomNightController =
        TextEditingController(text: meeting.expectedRoomNight);
    _seasonController = TextEditingController(text: meeting.season);
    _specialRequirementsController =
        TextEditingController(text: meeting.specialRequirements);
    _nextFollowUpController =
        TextEditingController(text: meeting.nextFollowUpDate);
    _remarksController = TextEditingController(text: meeting.remarks);
    _notesController = TextEditingController(text: meeting.description);
    _dueDateController = TextEditingController(text: meeting.dueDate);
    _areaOfMeetingController = TextEditingController(text: meeting.areaOfMeeting);
    _agendaController = TextEditingController(text: meeting.agendaOfMeeting);
    _minutesController = TextEditingController(text: meeting.minutesOfMeeting);

    _agentId = meeting.agentId;
    _hotelId = meeting.hotelId;
    _competitorHotelId = meeting.competitorHotelId;
    _rateShared = (meeting.rateShared).isEmpty ? 'no' : meeting.rateShared;
    _interestLevel = (meeting.agentInterestLevel).isEmpty
        ? 'medium'
        : meeting.agentInterestLevel;
    _status = (meeting.status).isEmpty ? 'pending' : meeting.status;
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
    _areaOfMeetingController.dispose();
    _agendaController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = DateTime.tryParse(controller.text) ?? now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }

    final String month = picked.month.toString().padLeft(2, '0');
    final String day = picked.day.toString().padLeft(2, '0');
    controller.text = '${picked.year}-$month-$day';
    if (mounted) {
      setState(() {});
    }
  }

  void _handleSave() {
    if (_visitDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visit date is required')),
      );
      return;
    }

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
      areaOfMeeting: _areaOfMeetingController.text.trim(),
      agendaOfMeeting: _agendaController.text.trim(),
      minutesOfMeeting: _minutesController.text.trim(),
    );

    Navigator.of(context).pop(payload);
  }

  @override
  Widget build(BuildContext context) {
    final bool disableActions = widget.actionLoading;

    return AlertDialog(
      title: const Text('Edit Meeting'),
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
              _buildTextField(label: 'City / Location', controller: _cityController),
              _buildDropdown(
                label: 'Agent',
                value: _agentId,
                items: widget.agents,
                allowNone: true,
                onChanged: (String value) => setState(() => _agentId = value),
              ),
              _buildTextField(label: 'Contact Person', controller: _contactPersonController),
              _buildTextField(label: 'Designation', controller: _designationController),
              _buildTextField(label: 'Type of Agent', controller: _typeOfAgentController),
              _buildDropdown(
                label: 'Hotel',
                value: _hotelId,
                items: widget.hotels,
                allowNone: true,
                onChanged: (String value) => setState(() => _hotelId = value),
              ),
              _buildTextField(
                label: 'Area of Meeting',
                controller: _areaOfMeetingController,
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
              _buildTextField(label: 'Client Profile', controller: _clientProfileController),
              _buildTextField(
                label: 'Expected Room Nights',
                controller: _expectedRoomNightController,
                keyboardType: TextInputType.number,
              ),
              _buildTextField(label: 'Season Discussed', controller: _seasonController),
              _buildSimpleDropdown(
                label: 'Rate Shared',
                value: _rateShared,
                items: const <String>['yes', 'no'],
                onChanged: (String value) => setState(() => _rateShared = value),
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
                onChanged: (String value) =>
                    setState(() => _competitorHotelId = value),
              ),
              _buildSimpleDropdown(
                label: 'Agent Interest Level',
                value: _interestLevel,
                items: const <String>['high', 'medium', 'low'],
                onChanged: (String value) => setState(() => _interestLevel = value),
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
                onChanged: (String value) => setState(() => _status = value),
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
              _buildTextField(
                label: 'Agenda of Meeting',
                controller: _agendaController,
                maxLines: 2,
              ),
              _buildTextField(
                label: 'Minutes of Meeting (MOM)',
                controller: _minutesController,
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
          child: const Text('Update Meeting'),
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
    final List<DropdownMenuItem<String>> dropdownItems =
        <DropdownMenuItem<String>>[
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
