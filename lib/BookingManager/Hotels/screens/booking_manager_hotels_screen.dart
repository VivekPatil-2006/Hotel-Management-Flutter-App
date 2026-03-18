import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';

import 'booking_manager_add_hotel_part.dart';
import 'booking_manager_edit_hotel_part.dart';
import 'booking_manager_hotels_listing_part.dart';
import '../services/booking_manager_hotels_service.dart';

class BookingManagerHotelsScreen extends StatefulWidget {
  const BookingManagerHotelsScreen({super.key});

  @override
  State<BookingManagerHotelsScreen> createState() =>
      _BookingManagerHotelsScreenState();
}

class _BookingManagerHotelsScreenState extends State<BookingManagerHotelsScreen> {
  final BookingManagerHotelsService _service =
      const BookingManagerHotelsService();

  bool _loading = true;
  bool _saving = false;
  List<BookingManagerHotel> _hotels = <BookingManagerHotel>[];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  Future<void> _loadHotels() async {
    setState(() => _loading = true);

    try {
      final List<BookingManagerHotel> result = await _service.getHotels();
      if (!mounted) return;

      setState(() => _hotels = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openAddHotelForm() async {
    final BookingManagerHotelPayload? payload =
        await showBookingManagerAddHotelDialog(context);

    if (payload == null) {
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.createHotel(payload);

      if (!mounted) return;
      await _loadHotels();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hotel created successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openEditHotelForm(BookingManagerHotel editingHotel) async {
    final BookingManagerHotelPayload? payload =
        await showBookingManagerEditHotelDialog(context, editingHotel);

    if (payload == null) {
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.updateHotel(id: editingHotel.id, payload: payload);

      if (!mounted) return;
      await _loadHotels();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hotel updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteHotel(BookingManagerHotel hotel) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Hotel'),
          content: Text('Delete "${hotel.name}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.deleteHotel(hotel.id);
      if (!mounted) return;
      await _loadHotels();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hotel deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  List<BookingManagerHotel> get _filteredHotels {
    final String query = _search.trim().toLowerCase();
    if (query.isEmpty) {
      return _hotels;
    }

    return _hotels.where((BookingManagerHotel hotel) {
      return hotel.name.toLowerCase().contains(query) ||
          hotel.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hotels'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routeHotels,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadHotels,
              child: BookingManagerHotelsListingPart(
                hotels: _filteredHotels,
                search: _search,
                onSearchChanged: (String value) {
                  setState(() => _search = value);
                },
                onAddHotel: _openAddHotelForm,
                onEditHotel: _openEditHotelForm,
                onDeleteHotel: _deleteHotel,
                saving: _saving,
              ),
            ),
    );
  }
}
