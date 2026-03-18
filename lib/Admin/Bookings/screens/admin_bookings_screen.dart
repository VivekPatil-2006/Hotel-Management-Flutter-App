import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Bookings/screens/admin_create_booking_screen.dart';
import 'package:hotel_management_system/Admin/Bookings/services/services.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final BookingsService _service = const BookingsService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, String>> _agents = <Map<String, String>>[];
  List<Map<String, String>> _hotels = <Map<String, String>>[];
  List<BookingItem> _bookings = <BookingItem>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
    });

    try {
      final List<Map<String, String>> agents = await _service.fetchAgents();
      final List<Map<String, String>> hotels = await _service.fetchHotels();
      final List<BookingItem> bookings =
          await _service.fetchBookings(agents: agents);

      if (!mounted) {
        return;
      }

      setState(() {
        _agents = agents;
        _hotels = hotels;
        _bookings = bookings;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  List<BookingItem> get _filtered {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _bookings;
    }

    return _bookings.where((BookingItem booking) {
      return booking.customer.toLowerCase().contains(query) ||
          booking.hotel.toLowerCase().contains(query) ||
          booking.code.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openCreate() async {
    final bool? refresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminCreateBookingScreen(
          agents: _agents,
          hotels: _hotels,
        ),
      ),
    );

    if (refresh == true) {
      await _loadAll();
    }
  }

  Future<void> _deleteBooking(BookingItem booking) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Booking'),
          content: const Text('Are you sure? This cannot be undone.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await _service.deleteBooking(booking.id);
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking removed')),
      );
      await _loadAll();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _updateStatus(BookingItem booking) async {
    String selected = booking.status;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Update Booking Status'),
              content: DropdownButtonFormField<String>(
                initialValue: selected,
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: 'Pending',
                    child: Text('Pending'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'Confirmed',
                    child: Text('Confirmed'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'Cancelled',
                    child: Text('Cancelled'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'Completed',
                    child: Text('Completed'),
                  ),
                ],
                onChanged: (String? value) {
                  setDialogState(() {
                    selected = value ?? booking.status;
                  });
                },
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await _service.updateStatus(bookingId: booking.id, status: selected);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking status updated')),
      );
      await _loadAll();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _showDetails(BookingItem booking) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Booking Details'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _detailRow('Booking ID', booking.code),
                  _detailRow('Status', booking.status),
                  _detailRow('Customer', booking.customer),
                  _detailRow('Agent', booking.agent),
                  _detailRow('Hotel', booking.hotel),
                  _detailRow('Guests', '${booking.adults} Adults, ${booking.kids} Kids'),
                  _detailRow('Check-in', booking.checkIn),
                  _detailRow('Check-out', booking.checkOut),
                  _detailRow('Rooms', booking.rooms.join(', ')),
                  _detailRow('Meals', booking.meals.join(', ')),
                  _detailRow('Remarks', booking.remarks),
                  const SizedBox(height: 8),
                  _detailRow(
                    'Room Cost',
                    'INR ${booking.totalRoomCost.toStringAsFixed(0)}',
                  ),
                  _detailRow(
                    'Meal Cost',
                    'INR ${booking.totalMealCost.toStringAsFixed(0)}',
                  ),
                  _detailRow(
                    'Grand Total',
                    'INR ${booking.grandTotal.toStringAsFixed(0)}',
                    isBold: true,
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<BookingItem> filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Bookings'),
        actions: <Widget>[
          IconButton(
            onPressed: _openCreate,
            icon: const Icon(Icons.add),
            tooltip: 'Create Booking',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeBookings),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search bookings...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No bookings found'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: filtered.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final BookingItem booking = filtered[index];

                          return Card(
                            child: ListTile(
                              title: Text('${booking.code} • ${booking.customer}'),
                              subtitle: Text(
                                '${booking.hotel}\n${booking.checkIn} to ${booking.checkOut}',
                              ),
                              isThreeLine: true,
                              trailing: Wrap(
                                spacing: 4,
                                children: <Widget>[
                                  TextButton(
                                    onPressed: () => _updateStatus(booking),
                                    child: Text(booking.status),
                                  ),
                                  IconButton(
                                    onPressed: () => _showDetails(booking),
                                    icon: const Icon(Icons.visibility_outlined),
                                    tooltip: 'View',
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteBooking(booking),
                                    icon: const Icon(Icons.delete_outline),
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Create Booking'),
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(fontWeight: isBold ? FontWeight.w700 : FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
