import 'package:flutter/material.dart';

import '../services/booking_manager_hotels_service.dart';

Future<BookingManagerHotelPayload?> showBookingManagerEditHotelDialog(
  BuildContext context,
  BookingManagerHotel editingHotel,
) async {
  final TextEditingController nameController =
      TextEditingController(text: editingHotel.name);
  final TextEditingController cityController =
      TextEditingController(text: editingHotel.city);
  final TextEditingController regionController =
      TextEditingController(text: editingHotel.region);
  final TextEditingController streetController =
      TextEditingController(text: editingHotel.street);
  final TextEditingController ratingController =
      TextEditingController(text: '${editingHotel.rating}');
  final TextEditingController contactController =
      TextEditingController(text: editingHotel.contactPerson);
  final TextEditingController phoneController =
      TextEditingController(text: editingHotel.phone);
  final TextEditingController emailController =
      TextEditingController(text: editingHotel.email);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final bool? shouldSave = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Edit Hotel'),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Hotel Name *'),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Hotel name is required';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(labelText: 'City *'),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'City is required';
                      }
                      return null;
                    },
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
                    controller: ratingController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Rating (0-5)'),
                  ),
                  TextFormField(
                    controller: contactController,
                    decoration: const InputDecoration(labelText: 'Contact Person'),
                  ),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone'),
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

  BookingManagerHotelPayload? payload;
  if (shouldSave == true) {
    payload = BookingManagerHotelPayload(
      name: nameController.text,
      city: cityController.text,
      region: regionController.text,
      street: streetController.text,
      rating: ratingController.text,
      contactPerson: contactController.text,
      phone: phoneController.text,
      email: emailController.text,
    );
  }

  nameController.dispose();
  cityController.dispose();
  regionController.dispose();
  streetController.dispose();
  ratingController.dispose();
  contactController.dispose();
  phoneController.dispose();
  emailController.dispose();

  return payload;
}
