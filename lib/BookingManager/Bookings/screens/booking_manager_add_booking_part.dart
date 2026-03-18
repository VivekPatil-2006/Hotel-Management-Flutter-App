import 'package:flutter/material.dart';

import '../services/booking_manager_bookings_service.dart';

Future<BookingManagerCreateBookingPayload?> showBookingManagerAddBookingDialog({
  required BuildContext context,
  required BookingManagerBookingsService service,
  required List<BookingManagerLookupItem> agents,
  required List<BookingManagerLookupItem> hotels,
  required String Function(int value) inrFormatter,
}) async {
  String customer = '';
  String agentId = '';
  String hotelId = '';
  String checkIn = '';
  String checkOut = '';
  String status = 'Pending';
  int adults = 1;
  int kids = 0;
  String remarks = '';

  bool loadingOptions = false;

  List<BookingManagerOptionItem> roomOptions = [];
  List<BookingManagerOptionItem> mealOptions = [];
  List<BookingManagerOptionItem> amenityOptions = [];

  List<String> selectedRoomIds = [];
  List<String> selectedMealIds = [];
  List<String> selectedAmenityIds = [];

  int nights() {
    if (checkIn.isEmpty || checkOut.isEmpty) return 1;
    final inDate = DateTime.tryParse(checkIn) ?? DateTime.now();
    final outDate = DateTime.tryParse(checkOut) ?? inDate;
    final diff = outDate.difference(inDate).inDays;
    return diff <= 0 ? 1 : diff;
  }

  int guestCount() {
    final count = adults + kids;
    return count <= 0 ? 1 : count;
  }

  int roomCost() {
    final sum = roomOptions
        .where((e) => selectedRoomIds.contains(e.id))
        .fold(0, (s, e) => s + e.price);
    return sum * nights();
  }

  int mealCost() {
    final sum = mealOptions
        .where((e) => selectedMealIds.contains(e.id))
        .fold(0, (s, e) => s + e.price);
    return sum * nights() * guestCount();
  }

  int amenityCost() {
    return amenityOptions
        .where((e) => selectedAmenityIds.contains(e.id))
        .fold(0, (s, e) => s + e.price);
  }

  int grandTotal() => roomCost() + mealCost() + amenityCost();

  bool isValid() {
    return customer.trim().isNotEmpty &&
        hotelId.trim().isNotEmpty &&
        checkIn.trim().isNotEmpty &&
        checkOut.trim().isNotEmpty;
  }

  Future<void> loadHotelMeta(StateSetter setState) async {
    if (hotelId.isEmpty) return;

    setState(() => loadingOptions = true);

    try {
      final rooms = await service.getHotelRooms(hotelId);
      final meals = await service.getHotelMeals(hotelId);
      final amenities = await service.getHotelAmenities(hotelId);

      setState(() {
        roomOptions = rooms;
        mealOptions = meals;
        amenityOptions = amenities;

        selectedRoomIds = [];
        selectedMealIds = [];
        selectedAmenityIds = [];
      });
    } finally {
      setState(() => loadingOptions = false);
    }
  }

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final width = MediaQuery.of(context).size.width;
          final isMobile = width < 600;

          return AlertDialog(
            insetPadding: const EdgeInsets.all(16),
            title: const Text('Create Booking'),

            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isMobile ? double.infinity : 600,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// Customer
                    TextFormField(
                      decoration:
                      const InputDecoration(labelText: 'Customer Name *'),
                      onChanged: (v) => customer = v,
                    ),

                    /// Agent
                    DropdownButtonFormField<String>(
                      value: agentId.isEmpty ? null : agentId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Agent'),
                      items: agents.map((e) {
                        return DropdownMenuItem(
                          value: e.id,
                          child: Text(e.label,
                              overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => agentId = v ?? ''),
                    ),

                    /// Hotel
                    DropdownButtonFormField<String>(
                      value: hotelId.isEmpty ? null : hotelId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Hotel *'),
                      items: hotels.map((e) {
                        return DropdownMenuItem(
                          value: e.id,
                          child: Text(e.label,
                              overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (v) async {
                        setState(() => hotelId = v ?? '');
                        await loadHotelMeta(setState);
                      },
                    ),

                    /// Dates
                    TextFormField(
                      decoration:
                      const InputDecoration(labelText: 'Check-in *'),
                      onChanged: (v) => checkIn = v,
                    ),
                    TextFormField(
                      decoration:
                      const InputDecoration(labelText: 'Check-out *'),
                      onChanged: (v) => checkOut = v,
                    ),

                    const SizedBox(height: 10),

                    /// Adults & Kids Responsive
                    isMobile
                        ? Column(
                      children: [
                        TextFormField(
                          decoration:
                          const InputDecoration(labelText: 'Adults'),
                          initialValue: '1',
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            adults = int.tryParse(v) ?? 1;
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          decoration:
                          const InputDecoration(labelText: 'Kids'),
                          initialValue: '0',
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            kids = int.tryParse(v) ?? 0;
                            setState(() {});
                          },
                        ),
                      ],
                    )
                        : Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Adults'),
                            initialValue: '1',
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              adults = int.tryParse(v) ?? 1;
                              setState(() {});
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Kids'),
                            initialValue: '0',
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              kids = int.tryParse(v) ?? 0;
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),

                    /// Status
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: ['Pending', 'Confirmed', 'Cancelled', 'Completed']
                          .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ))
                          .toList(),
                      onChanged: (v) => setState(() => status = v!),
                    ),

                    /// Remarks
                    TextFormField(
                      decoration:
                      const InputDecoration(labelText: 'Remarks'),
                      maxLines: 2,
                      onChanged: (v) => remarks = v,
                    ),

                    const SizedBox(height: 10),

                    /// Options
                    if (loadingOptions)
                      const LinearProgressIndicator()
                    else ...[
                      if (roomOptions.isNotEmpty)
                        _BookingOptionSection(
                          title: 'Rooms',
                          subtitle: 'Per day',
                          options: roomOptions,
                          selectedIds: selectedRoomIds,
                          onToggle: (id) {
                            setState(() {
                              selectedRoomIds.contains(id)
                                  ? selectedRoomIds.remove(id)
                                  : selectedRoomIds.add(id);
                            });
                          },
                          inrFormatter: inrFormatter,
                        ),

                      if (mealOptions.isNotEmpty)
                        _BookingOptionSection(
                          title: 'Meals',
                          subtitle: 'Per guest/day',
                          options: mealOptions,
                          selectedIds: selectedMealIds,
                          onToggle: (id) {
                            setState(() {
                              selectedMealIds.contains(id)
                                  ? selectedMealIds.remove(id)
                                  : selectedMealIds.add(id);
                            });
                          },
                          inrFormatter: inrFormatter,
                        ),

                      if (amenityOptions.isNotEmpty)
                        _BookingOptionSection(
                          title: 'Amenities',
                          subtitle: 'One-time',
                          options: amenityOptions,
                          selectedIds: selectedAmenityIds,
                          onToggle: (id) {
                            setState(() {
                              selectedAmenityIds.contains(id)
                                  ? selectedAmenityIds.remove(id)
                                  : selectedAmenityIds.add(id);
                            });
                          },
                          inrFormatter: inrFormatter,
                        ),

                      const SizedBox(height: 10),

                      /// Total
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Total: ${inrFormatter(grandTotal())}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed:
                isValid() ? () => Navigator.pop(dialogContext, true) : null,
                child: const Text('Create'),
              ),
            ],
          );
        },
      );
    },
  );

  if (result != true) return null;

  return BookingManagerCreateBookingPayload(
    customer: customer,
    agentId: agentId,
    hotelId: hotelId,
    checkIn: checkIn,
    checkOut: checkOut,
    status: status,
    adults: adults,
    kids: kids,
    roomIds: selectedRoomIds,
    mealIds: selectedMealIds,
    amenityIds: selectedAmenityIds,
    remarks: remarks,
  );
}

class _BookingOptionSection extends StatelessWidget {
  const _BookingOptionSection({
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selectedIds,
    required this.onToggle,
    required this.inrFormatter,
  });

  final String title;
  final String subtitle;
  final List<BookingManagerOptionItem> options;
  final List<String> selectedIds;
  final ValueChanged<String> onToggle;
  final String Function(int value) inrFormatter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 6),
          ...options.map((option) {
            final selected = selectedIds.contains(option.id);
            return CheckboxListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              value: selected,
              onChanged: (_) => onToggle(option.id),
              title:
              Text(option.name, style: const TextStyle(fontSize: 13)),
              subtitle: Text(inrFormatter(option.price),
                  style: const TextStyle(fontSize: 12)),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            );
          }),
        ],
      ),
    );
  }
}