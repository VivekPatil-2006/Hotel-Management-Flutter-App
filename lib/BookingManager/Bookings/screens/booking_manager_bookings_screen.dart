import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';

import 'booking_manager_add_booking_part.dart';
import 'booking_manager_bookings_listing_part.dart';
import 'booking_manager_edit_booking_part.dart';
import '../services/booking_manager_bookings_service.dart';

class BookingManagerBookingsScreen extends StatefulWidget {
  const BookingManagerBookingsScreen({super.key});

  @override
  State<BookingManagerBookingsScreen> createState() =>
      _BookingManagerBookingsScreenState();
}

class _BookingManagerBookingsScreenState
    extends State<BookingManagerBookingsScreen> {
  final BookingManagerBookingsService _service =
      const BookingManagerBookingsService();

  bool _loading = true;
  bool _saving = false;

  List<BookingManagerBooking> _bookings = <BookingManagerBooking>[];
  List<BookingManagerLookupItem> _agents = <BookingManagerLookupItem>[];
  List<BookingManagerLookupItem> _hotels = <BookingManagerLookupItem>[];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadBaseData();
  }

  Future<void> _loadBaseData() async {
    setState(() => _loading = true);

    try {
      final List<BookingManagerLookupItem> agents = await _service.getAgents();
      final List<BookingManagerLookupItem> hotels = await _service.getHotels();
      final List<BookingManagerBooking> bookings = await _service.getBookings();

      if (!mounted) return;

      setState(() {
        _agents = agents;
        _hotels = hotels;
        _bookings = bookings;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadBookingsOnly() async {
    try {
      final List<BookingManagerBooking> bookings = await _service.getBookings();
      if (!mounted) return;
      setState(() => _bookings = bookings);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  String _inr(int value) {
    final String digits = value.toString();
    if (digits.length <= 3) {
      return 'INR $digits';
    }

    final String last3 = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    final List<String> parts = <String>[];

    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return 'INR ${parts.join(',')},$last3';
  }

  List<BookingManagerBooking> get _filteredBookings {
    final String query = _search.trim().toLowerCase();
    if (query.isEmpty) {
      return _bookings;
    }

    return _bookings.where((BookingManagerBooking item) {
      return item.code.toLowerCase().contains(query) ||
          item.customer.toLowerCase().contains(query) ||
          item.hotel.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openEditDialog(BookingManagerBooking booking) async {
    final String? nextStatus =
        await showBookingManagerEditBookingDialog(context, booking);

    if (nextStatus == null) {
      return;
    }

    setState(() => _saving = true);
    try {
      await _service.updateBookingStatus(id: booking.id, status: nextStatus);
      if (!mounted) return;
      await _loadBookingsOnly();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking updated successfully')),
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

  Future<void> _cancelBooking(BookingManagerBooking booking) async {
    final bool? shouldCancel = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Cancel Booking'),
          content: Text('Cancel booking ${booking.code}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true) {
      return;
    }

    setState(() => _saving = true);
    try {
      await _service.cancelBooking(booking.id);
      if (!mounted) return;
      await _loadBookingsOnly();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled successfully')),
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

  Future<void> _deleteBooking(BookingManagerBooking booking) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Booking'),
          content: Text('Delete booking ${booking.code}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.of(dialogContext).pop(true),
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
      await _service.deleteBooking(booking.id);
      if (!mounted) return;
      await _loadBookingsOnly();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking deleted successfully')),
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

  Future<void> _showBookingDetails(BookingManagerBooking booking) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Booking ${booking.code}'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Customer: ${booking.customer.isEmpty ? '-' : booking.customer}'),
                  Text('Agent: ${booking.agent.isEmpty ? '-' : booking.agent}'),
                  Text('Hotel: ${booking.hotel.isEmpty ? '-' : booking.hotel}'),
                  Text('Check-in: ${booking.checkIn.isEmpty ? '-' : booking.checkIn}'),
                  Text('Check-out: ${booking.checkOut.isEmpty ? '-' : booking.checkOut}'),
                  Text('Status: ${booking.status}'),
                  Text('Adults: ${booking.adults}  Kids: ${booking.kids}'),
                  const SizedBox(height: 8),
                  Text('Rooms: ${booking.rooms.isEmpty ? 'N/A' : booking.rooms.join(', ')}'),
                  const SizedBox(height: 4),
                  Text('Meals: ${booking.meals.isEmpty ? 'N/A' : booking.meals.join(', ')}'),
                  const SizedBox(height: 8),
                  Text('Room Cost: ${_inr(booking.totalRoomCost)}'),
                  Text('Meal Cost: ${_inr(booking.totalMealCost)}'),
                  Text(
                    'Grand Total: ${_inr(booking.grandTotal)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (booking.remarks.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    Text('Remarks: ${booking.remarks}'),
                  ],
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openCreateDialog() async {
    final BookingManagerCreateBookingPayload? payload =
        await showBookingManagerAddBookingDialog(
      context: context,
      service: _service,
      agents: _agents,
      hotels: _hotels,
      inrFormatter: _inr,
    );

    if (payload == null) {
      return;
    }

    setState(() => _saving = true);
    try {
      await _service.createBooking(payload);

      if (!mounted) return;
      await _loadBookingsOnly();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking created successfully')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routeBookings,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBaseData,
              child: BookingManagerBookingsListingPart(
                bookings: _filteredBookings,
                saving: _saving,
                onSearchChanged: (String value) {
                  setState(() => _search = value);
                },
                onCreateBooking: _openCreateDialog,
                onViewBooking: _showBookingDetails,
                onEditBooking: _openEditDialog,
                onCancelBooking: _cancelBooking,
                onDeleteBooking: _deleteBooking,
                inrFormatter: _inr,
              ),
            ),
    );
  }
}
