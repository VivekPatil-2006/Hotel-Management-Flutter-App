import 'package:flutter/material.dart';

import '../services/booking_manager_hotels_service.dart';

class BookingManagerHotelsListingPart extends StatelessWidget {
  const BookingManagerHotelsListingPart({
    super.key,
    required this.hotels,
    required this.search,
    required this.onSearchChanged,
    required this.onAddHotel,
    required this.onEditHotel,
    required this.onDeleteHotel,
    required this.saving,
  });

  final List<BookingManagerHotel> hotels;
  final String search;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAddHotel;
  final ValueChanged<BookingManagerHotel> onEditHotel;
  final ValueChanged<BookingManagerHotel> onDeleteHotel;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search hotels by name or city',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: saving ? null : onAddHotel,
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (saving)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(),
          ),
        Text(
          'Total Hotels: ${hotels.length}',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (hotels.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No hotels found'),
            ),
          )
        else
          ...hotels.map(
            (BookingManagerHotel hotel) => _HotelCard(
              hotel: hotel,
              saving: saving,
              onEdit: onEditHotel,
              onDelete: onDeleteHotel,
            ),
          ),
      ],
    );
  }
}

class _HotelCard extends StatelessWidget {
  const _HotelCard({
    required this.hotel,
    required this.saving,
    required this.onEdit,
    required this.onDelete,
  });

  final BookingManagerHotel hotel;
  final bool saving;
  final ValueChanged<BookingManagerHotel> onEdit;
  final ValueChanged<BookingManagerHotel> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    hotel.name.isEmpty ? 'N/A' : hotel.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Rating: ${hotel.rating}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('City: ${hotel.city.isEmpty ? 'N/A' : hotel.city}'),
            Text('Region: ${hotel.region.isEmpty ? 'N/A' : hotel.region}'),
            Text('Street: ${hotel.street.isEmpty ? 'N/A' : hotel.street}'),
            const SizedBox(height: 8),
            Text(
              'Contact: ${hotel.contactPerson.isEmpty ? 'N/A' : hotel.contactPerson}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Phone: ${hotel.phone.isEmpty ? 'N/A' : hotel.phone}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            Text(
              'Email: ${hotel.email.isEmpty ? 'N/A' : hotel.email}',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: saving ? null : () => onEdit(hotel),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: saving ? null : () => onDelete(hotel),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
