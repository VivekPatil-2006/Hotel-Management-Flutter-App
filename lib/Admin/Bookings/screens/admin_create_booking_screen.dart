import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Bookings/services/services.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';

class AdminCreateBookingScreen extends StatefulWidget {
  const AdminCreateBookingScreen({
    super.key,
    required this.agents,
    required this.hotels,
  });

  final List<Map<String, String>> agents;
  final List<Map<String, String>> hotels;

  @override
  State<AdminCreateBookingScreen> createState() => _AdminCreateBookingScreenState();
}

class _AdminCreateBookingScreenState extends State<AdminCreateBookingScreen> {
  final BookingsService _service = const BookingsService();

  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  String _agentId = '';
  String _hotelId = '';
  String _status = 'Pending';
  DateTime? _checkIn;
  DateTime? _checkOut;
  int _adults = 1;
  int _kids = 0;
  bool _isSaving = false;

  List<BookingOption> _roomOptions = <BookingOption>[];
  List<BookingOption> _mealOptions = <BookingOption>[];
  final Set<String> _selectedRoomIds = <String>{};
  final Set<String> _selectedMealIds = <String>{};

  @override
  void dispose() {
    _customerController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadHotelMeta() async {
    if (_hotelId.isEmpty) {
      setState(() {
        _roomOptions = <BookingOption>[];
        _mealOptions = <BookingOption>[];
        _selectedRoomIds.clear();
        _selectedMealIds.clear();
      });
      return;
    }

    try {
      final List<BookingOption> rooms = await _service.fetchRoomsByHotel(_hotelId);
      final List<BookingOption> meals = await _service.fetchMealsByHotel(_hotelId);

      if (!mounted) {
        return;
      }

      setState(() {
        _roomOptions = rooms;
        _mealOptions = meals;
        _selectedRoomIds.removeWhere(
          (String id) => !_roomOptions.any((BookingOption option) => option.id == id),
        );
        _selectedMealIds.removeWhere(
          (String id) => !_mealOptions.any((BookingOption option) => option.id == id),
        );
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _roomOptions = <BookingOption>[];
        _mealOptions = <BookingOption>[];
        _selectedRoomIds.clear();
        _selectedMealIds.clear();
      });
    }
  }

  Future<void> _selectDate({required bool isCheckIn}) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isCheckIn
        ? (_checkIn ?? now)
        : (_checkOut ?? _checkIn ?? now.add(const Duration(days: 1)));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isCheckIn) {
        _checkIn = picked;
      } else {
        _checkOut = picked;
      }
    });
  }

  int get _nights {
    if (_checkIn == null || _checkOut == null) {
      return 1;
    }

    final int diff = _checkOut!.difference(_checkIn!).inDays;
    return diff > 0 ? diff : 1;
  }

  double get _roomCost {
    return _roomOptions
            .where((BookingOption option) => _selectedRoomIds.contains(option.id))
            .fold<double>(0, (double sum, BookingOption option) => sum + option.price) *
        _nights;
  }

  double get _mealCost {
    final int guests = (_adults + _kids) > 0 ? (_adults + _kids) : 1;
    return _mealOptions
            .where((BookingOption option) => _selectedMealIds.contains(option.id))
            .fold<double>(0, (double sum, BookingOption option) => sum + option.price) *
        _nights *
        guests;
  }

  Future<void> _create() async {
    if (_customerController.text.trim().isEmpty ||
        _hotelId.isEmpty ||
        _checkIn == null ||
        _checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer, hotel, and dates are required'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final CreateBookingPayload payload = CreateBookingPayload(
      customer: _customerController.text.trim(),
      agentId: _agentId,
      hotelId: _hotelId,
      checkIn: _toYmd(_checkIn!),
      checkOut: _toYmd(_checkOut!),
      status: _status,
      adults: _adults,
      kids: _kids,
      roomIds: _selectedRoomIds.toList(),
      mealIds: _selectedMealIds.toList(),
      remarks: _remarksController.text.trim(),
    );

    try {
      await _service.createBooking(payload);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking created')),
      );
      Navigator.of(context).pop(true);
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
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double grandTotal = _roomCost + _mealCost;

    return Scaffold(
      appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,title: const Text('Create Booking')),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeBookings),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _customerController,
            decoration: const InputDecoration(
              labelText: 'Customer Name *',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _agentId.isEmpty ? null : _agentId,
            decoration: const InputDecoration(
              labelText: 'Agent',
              border: OutlineInputBorder(),
            ),
            items: widget.agents
                .map(
                  (Map<String, String> agent) => DropdownMenuItem<String>(
                    value: agent['id'],
                    child: Text(agent['name'] ?? ''),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              setState(() {
                _agentId = value ?? '';
              });
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _hotelId.isEmpty ? null : _hotelId,
            decoration: const InputDecoration(
              labelText: 'Hotel *',
              border: OutlineInputBorder(),
            ),
            items: widget.hotels
                .map(
                  (Map<String, String> hotel) => DropdownMenuItem<String>(
                    value: hotel['id'],
                    child: Text(hotel['name'] ?? ''),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              setState(() {
                _hotelId = value ?? '';
              });
              _loadHotelMeta();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(isCheckIn: true),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_checkIn == null ? 'Check-in *' : _toYmd(_checkIn!)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(isCheckIn: false),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_checkOut == null ? 'Check-out *' : _toYmd(_checkOut!)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  initialValue: '1',
                  decoration: const InputDecoration(
                    labelText: 'Adults',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (String value) {
                    setState(() {
                      _adults = int.tryParse(value) ?? 1;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: '0',
                  decoration: const InputDecoration(
                    labelText: 'Kids',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (String value) {
                    setState(() {
                      _kids = int.tryParse(value) ?? 0;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
            ),
            items: const <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(value: 'Pending', child: Text('Pending')),
              DropdownMenuItem<String>(value: 'Confirmed', child: Text('Confirmed')),
              DropdownMenuItem<String>(value: 'Cancelled', child: Text('Cancelled')),
              DropdownMenuItem<String>(value: 'Completed', child: Text('Completed')),
            ],
            onChanged: (String? value) {
              setState(() {
                _status = value ?? 'Pending';
              });
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Room Selection',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _roomOptions
                .map(
                  (BookingOption option) => FilterChip(
                    label: Text('${option.name} (INR ${option.price.toStringAsFixed(0)}/day)'),
                    selected: _selectedRoomIds.contains(option.id),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedRoomIds.add(option.id);
                        } else {
                          _selectedRoomIds.remove(option.id);
                        }
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Meal Selection',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _mealOptions
                .map(
                  (BookingOption option) => FilterChip(
                    label: Text('${option.name} (INR ${option.price.toStringAsFixed(0)}/person)'),
                    selected: _selectedMealIds.contains(option.id),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedMealIds.add(option.id);
                        } else {
                          _selectedMealIds.remove(option.id);
                        }
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _remarksController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Remarks',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: <Widget>[
                  _costRow('Room Cost', _roomCost),
                  _costRow('Meal Cost', _mealCost),
                  const Divider(),
                  _costRow('Grand Total', grandTotal, isTotal: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _create,
              child: Text(_isSaving ? 'Creating...' : 'Create'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _costRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label),
          Text(
            'INR ${value.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _toYmd(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
