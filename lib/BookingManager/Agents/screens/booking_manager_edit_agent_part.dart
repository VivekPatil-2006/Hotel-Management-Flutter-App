import 'package:flutter/material.dart';

import '../services/booking_manager_agents_service.dart';

Future<BookingManagerAgentPayload?> showBookingManagerEditAgentDialog(
  BuildContext context,
  BookingManagerAgent editingAgent,
) async {
  final TextEditingController agencyController =
      TextEditingController(text: editingAgent.agency);
  final TextEditingController cityController =
      TextEditingController(text: editingAgent.city);
  final TextEditingController regionController =
      TextEditingController(text: editingAgent.region);
  final TextEditingController streetController =
      TextEditingController(text: editingAgent.street);
  final TextEditingController contactController =
      TextEditingController(text: editingAgent.contactPerson);
  final TextEditingController phoneController =
      TextEditingController(text: editingAgent.phone);
  final TextEditingController designationController =
      TextEditingController(text: editingAgent.designation);
  final TextEditingController emailController =
      TextEditingController(text: editingAgent.email);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final bool? shouldSave = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Edit Agent'),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    controller: agencyController,
                    decoration: const InputDecoration(labelText: 'Agency *'),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Agency is required';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                  ),
                  TextFormField(
                    controller: regionController,
                    decoration: const InputDecoration(labelText: 'Region'),
                  ),
                  TextFormField(
                    controller: streetController,
                    decoration: const InputDecoration(labelText: 'Street'),
                  ),
                  TextFormField(
                    controller: contactController,
                    decoration: const InputDecoration(labelText: 'Contact Person *'),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Contact person is required';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  TextFormField(
                    controller: designationController,
                    decoration: const InputDecoration(labelText: 'Designation'),
                  ),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) {
                return;
              }
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );

  BookingManagerAgentPayload? payload;
  if (shouldSave == true) {
    payload = BookingManagerAgentPayload(
      agency: agencyController.text,
      city: cityController.text,
      region: regionController.text,
      street: streetController.text,
      contactPerson: contactController.text,
      phone: phoneController.text,
      designation: designationController.text,
      email: emailController.text,
    );
  }

  agencyController.dispose();
  cityController.dispose();
  regionController.dispose();
  streetController.dispose();
  contactController.dispose();
  phoneController.dispose();
  designationController.dispose();
  emailController.dispose();

  return payload;
}
