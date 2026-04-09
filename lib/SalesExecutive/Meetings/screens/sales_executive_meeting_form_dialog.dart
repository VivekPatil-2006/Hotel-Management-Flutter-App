import 'package:flutter/material.dart';
import '../services/sales_executive_meetings_service.dart';

Future<bool?> showMeetingFormDialog({
  required BuildContext context,
  SalesExecutiveMeeting? meeting,
  required List<SalesExecutiveLookupItem> agents,
  required List<SalesExecutiveLookupItem> hotels,
  required Future<bool> Function({
  required SalesExecutiveMeetingPayload payload,
  String? meetingId,
  }) onSave,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _MeetingFormDialog(
      meeting: meeting,
      agents: agents,
      hotels: hotels,
      onSave: onSave,
    ),
  );
}

class _MeetingFormDialog extends StatefulWidget {
  const _MeetingFormDialog({
    this.meeting,
    required this.agents,
    required this.hotels,
    required this.onSave,
  });

  final SalesExecutiveMeeting? meeting;
  final List<SalesExecutiveLookupItem> agents;
  final List<SalesExecutiveLookupItem> hotels;
  final Future<bool> Function({
  required SalesExecutiveMeetingPayload payload,
  String? meetingId,
  }) onSave;

  @override
  State<_MeetingFormDialog> createState() => _MeetingFormDialogState();
}

class _MeetingFormDialogState extends State<_MeetingFormDialog> {
  final TextEditingController _visitDate = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _contact = TextEditingController();

  String _status = 'pending';
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final m = widget.meeting;
    if (m != null) {
      _visitDate.text = m.visitDate;
      _city.text = m.city;
      _contact.text = m.contactPerson;
      _status = m.status;
    }
  }

  Future<void> _save() async {
    if (_visitDate.text.isEmpty) return;

    setState(() => _loading = true);

    final payload = SalesExecutiveMeetingPayload(
      visitDate: _visitDate.text,
      city: _city.text,
      agentId: '',
      contactPerson: _contact.text,
      designation: '',
      typeOfAgent: '',
      hotelId: '',
      purposeOfVisit: '',
      keyDiscussionPoints: '',
      clientProfile: '',
      expectedRoomNight: '',
      season: '',
      rateShared: 'no',
      specialRequirements: '',
      competitorHotelId: '',
      agentInterestLevel: 'medium',
      nextFollowUpDate: '',
      remarks: '',
      status: _status,
      description: '',
      dueDate: '', areaOfMeeting: '', agendaOfMeeting: '', minutesOfMeeting: '',
    );

    final success = await widget.onSave(
      payload: payload,
      meetingId: widget.meeting?.id,
    );

    setState(() => _loading = false);

    if (success) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.meeting == null ? "Add Meeting" : "Edit Meeting"),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _visitDate,
                decoration: const InputDecoration(labelText: "Visit Date"),
              ),
              TextField(
                controller: _city,
                decoration: const InputDecoration(labelText: "City"),
              ),
              TextField(
                controller: _contact,
                decoration: const InputDecoration(labelText: "Contact"),
              ),
              DropdownButtonFormField(
                value: _status,
                items: ['pending', 'completed', 'cancelled']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
                decoration: const InputDecoration(labelText: "Status"),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: _loading ? null : _save,
          child: _loading
              ? const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text("Save"),
        ),
      ],
    );
  }
}