import 'package:flutter/material.dart';

import '../services/sales_executive_meetings_service.dart';

Future<SalesExecutiveMeetingPayload?> showSalesExecutiveAddMeetingDialog({
  required BuildContext context,
  required List<SalesExecutiveLookupItem> agents,
  required List<SalesExecutiveLookupItem> hotels,
  required bool actionLoading,
  String initialAgentId = '',
  String initialCity = '',
  String initialContactPerson = '',
  String initialHotelId = '',
}) async {
  return showDialog<SalesExecutiveMeetingPayload?>(
    context: context,
    builder: (BuildContext context) {
      return _AddMeetingDialog(
        agents: agents,
        hotels: hotels,
        actionLoading: actionLoading,
        initialAgentId: initialAgentId,
        initialCity: initialCity,
        initialContactPerson: initialContactPerson,
        initialHotelId: initialHotelId,
      );
    },
  );
}

class _AddMeetingDialog extends StatefulWidget {
  const _AddMeetingDialog({
    required this.agents,
    required this.hotels,
    required this.actionLoading,
    required this.initialAgentId,
    required this.initialCity,
    required this.initialContactPerson,
    required this.initialHotelId,
  });

  final List<SalesExecutiveLookupItem> agents;
  final List<SalesExecutiveLookupItem> hotels;
  final bool actionLoading;
  final String initialAgentId;
  final String initialCity;
  final String initialContactPerson;
  final String initialHotelId;

  @override
  State<_AddMeetingDialog> createState() => _AddMeetingDialogState();
}

class _AddMeetingDialogState extends State<_AddMeetingDialog> {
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
    _visitDateController = TextEditingController();
    _cityController = TextEditingController(text: widget.initialCity);
    _contactPersonController =
        TextEditingController(text: widget.initialContactPerson);
    _designationController = TextEditingController();
    _typeOfAgentController = TextEditingController();
    _purposeController = TextEditingController();
    _actionPointsController = TextEditingController();
    _clientProfileController = TextEditingController();
    _expectedRoomNightController = TextEditingController();
    _seasonController = TextEditingController();
    _specialRequirementsController = TextEditingController();
    _nextFollowUpController = TextEditingController();
    _remarksController = TextEditingController();
    _notesController = TextEditingController();
    _dueDateController = TextEditingController();
    _areaOfMeetingController = TextEditingController();
    _agendaController = TextEditingController();
    _minutesController = TextEditingController();

    _agentId = widget.initialAgentId;
    _hotelId = widget.initialHotelId;
    _competitorHotelId = '';
    _rateShared = 'no';
    _interestLevel = 'medium';
    _status = 'pending';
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
    final Size screenSize = MediaQuery.of(context).size;
    final bool isSmallScreen = screenSize.width < 600;
    final double dialogWidth = isSmallScreen
        ? screenSize.width * 0.9
        : (screenSize.width > 1200 ? 800.0 : 560.0);
    final double maxHeight = screenSize.height * 0.85;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(
          maxWidth: 900,
          maxHeight: maxHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with title and close button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add New Meeting',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: disableActions
                        ? null
                        : () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Responsive layout: use grid on larger screens
                    if (screenSize.width >= 900)
                      _buildResponsiveGrid([
                        _buildDateField(
                          label: 'Visit Date *',
                          controller: _visitDateController,
                          onTap: () => _pickDate(_visitDateController),
                        ),
                        _buildTextField(
                            label: 'City / Location',
                            controller: _cityController),
                        _buildDropdown(
                          label: 'Agent',
                          value: _agentId,
                          items: widget.agents,
                          allowNone: true,
                          onChanged:
                              (String value) => setState(() => _agentId = value),
                        ),
                        _buildTextField(
                            label: 'Contact Person',
                            controller: _contactPersonController),
                        _buildTextField(
                            label: 'Designation',
                            controller: _designationController),
                        _buildTextField(
                            label: 'Type of Agent',
                            controller: _typeOfAgentController),
                        _buildDropdown(
                          label: 'Hotel',
                          value: _hotelId,
                          items: widget.hotels,
                          allowNone: true,
                          onChanged:
                              (String value) => setState(() => _hotelId = value),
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
                        _buildTextField(
                            label: 'Client Profile',
                            controller: _clientProfileController),
                        _buildTextField(
                          label: 'Expected Room Nights',
                          controller: _expectedRoomNightController,
                          keyboardType: TextInputType.number,
                        ),
                        _buildTextField(
                            label: 'Season Discussed',
                            controller: _seasonController),
                        _buildSimpleDropdown(
                          label: 'Rate Shared',
                          value: _rateShared,
                          items: const <String>['yes', 'no'],
                          onChanged:
                              (String value) =>
                              setState(() => _rateShared = value),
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
                          onChanged:
                              (String value) =>
                              setState(() => _competitorHotelId = value),
                        ),
                        _buildSimpleDropdown(
                          label: 'Agent Interest Level',
                          value: _interestLevel,
                          items: const <String>['high', 'medium', 'low'],
                          onChanged:
                              (String value) =>
                              setState(() => _interestLevel = value),
                        ),
                        _buildDateField(
                          label: 'Next Follow-up Date',
                          controller: _nextFollowUpController,
                          onTap: () => _pickDate(_nextFollowUpController),
                        ),
                        _buildSimpleDropdown(
                          label: 'Status',
                          value: _status,
                          items: const <String>[
                            'pending',
                            'completed',
                            'cancelled'
                          ],
                          onChanged:
                              (String value) =>
                              setState(() => _status = value),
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
                      ])
                    else
                    // Single column layout for smaller screens
                      Column(
                        children: [
                          _buildDateField(
                            label: 'Visit Date *',
                            controller: _visitDateController,
                            onTap: () => _pickDate(_visitDateController),
                          ),
                          _buildTextField(
                              label: 'City / Location',
                              controller: _cityController),
                          _buildDropdown(
                            label: 'Agent',
                            value: _agentId,
                            items: widget.agents,
                            allowNone: true,
                            onChanged:
                                (String value) =>
                                setState(() => _agentId = value),
                          ),
                          _buildTextField(
                              label: 'Contact Person',
                              controller: _contactPersonController),
                          _buildTextField(
                              label: 'Designation',
                              controller: _designationController),
                          _buildTextField(
                              label: 'Type of Agent',
                              controller: _typeOfAgentController),
                          _buildDropdown(
                            label: 'Hotel',
                            value: _hotelId,
                            items: widget.hotels,
                            allowNone: true,
                            onChanged:
                                (String value) =>
                                setState(() => _hotelId = value),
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
                          _buildTextField(
                              label: 'Client Profile',
                              controller: _clientProfileController),
                          _buildTextField(
                            label: 'Expected Room Nights',
                            controller: _expectedRoomNightController,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                              label: 'Season Discussed',
                              controller: _seasonController),
                          _buildSimpleDropdown(
                            label: 'Rate Shared',
                            value: _rateShared,
                            items: const <String>['yes', 'no'],
                            onChanged:
                                (String value) =>
                                setState(() => _rateShared = value),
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
                            onChanged:
                                (String value) =>
                                setState(() => _competitorHotelId = value),
                          ),
                          _buildSimpleDropdown(
                            label: 'Agent Interest Level',
                            value: _interestLevel,
                            items: const <String>['high', 'medium', 'low'],
                            onChanged:
                                (String value) =>
                                setState(() => _interestLevel = value),
                          ),
                          _buildDateField(
                            label: 'Next Follow-up Date',
                            controller: _nextFollowUpController,
                            onTap: () => _pickDate(_nextFollowUpController),
                          ),
                          _buildSimpleDropdown(
                            label: 'Status',
                            value: _status,
                            items: const <String>[
                              'pending',
                              'completed',
                              'cancelled'
                            ],
                            onChanged:
                                (String value) =>
                                setState(() => _status = value),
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
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            // Action buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: disableActions
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: disableActions ? null : _handleSave,
                    child: const Text('Create Meeting'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build responsive grid layout
  Widget _buildResponsiveGrid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use 2 columns if width is sufficient
        final bool useTwoColumns = constraints.maxWidth >= 700;
        if (useTwoColumns) {
          final List<Widget> leftColumnItems = [];
          final List<Widget> rightColumnItems = [];
          for (int i = 0; i < children.length; i++) {
            if (i.isEven) {
              leftColumnItems.add(children[i]);
            } else {
              rightColumnItems.add(children[i]);
            }
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: leftColumnItems,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rightColumnItems,
                ),
              ),
            ],
          );
        } else {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
        }
      },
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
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
          suffixIcon: const Icon(Icons.calendar_today, size: 20),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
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
          child: Text(
            item.label,
            overflow: TextOverflow.ellipsis,
          ),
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items: dropdownItems,
        onChanged: (String? nextValue) => onChanged(nextValue ?? ''),
        isExpanded: true,
        menuMaxHeight: 300,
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items:
        items
            .map(
              (String item) => DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          ),
        )
            .toList(),
        onChanged: (String? nextValue) => onChanged(nextValue ?? value),
        isExpanded: true,
      ),
    );
  }
}