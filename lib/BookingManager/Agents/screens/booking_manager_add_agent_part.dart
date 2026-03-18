import 'package:flutter/material.dart';

import '../services/booking_manager_agents_service.dart';

Future<BookingManagerAgentPayload?> showBookingManagerAddAgentDialog(
  BuildContext context,
) async {
  final TextEditingController agencyController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController regionController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final bool? shouldSave = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Add Agent'),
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
