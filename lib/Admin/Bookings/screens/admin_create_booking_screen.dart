import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Bookings/services/services.dart';
// Removed drawer import since we're using back button instead
// import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';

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

  void _goBack() {
    // Navigate back to the previous screen (Bookings screen)
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final bool isLargeScreen = screenSize.width >= 900;
    final bool isMediumScreen = screenSize.width >= 600 && screenSize.width < 900;
    final EdgeInsets screenPadding = EdgeInsets.symmetric(
      horizontal: isLargeScreen ? 32 : (isMediumScreen ? 24 : 16),
      vertical: 16,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        // Add leading back button
        leading: IconButton(
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Bookings',
        ),
        title: const Text('Create Booking'),
        elevation: 2,
      ),
      // Remove the drawer
      // drawer: const AdminDrawer(currentRoute: AdminDrawer.routeBookings),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isLargeScreen ? 1200 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main content - responsive layout
                      if (isLargeScreen)
                        _buildTwoColumnLayout()
                      else
                        _buildSingleColumnLayout(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTwoColumnLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCustomerAndAgentSection(),
              const SizedBox(height: 16),
              _buildHotelAndDatesSection(),
              const SizedBox(height: 16),
              _buildAdultsAndKidsSection(),
              const SizedBox(height: 16),
              _buildStatusSection(),
              const SizedBox(height: 16),
              _buildRemarksSection(),
              const SizedBox(height: 16),
              _buildSubmitButton(),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildRoomSelectionSection(),
              const SizedBox(height: 24),
              _buildMealSelectionSection(),
              const SizedBox(height: 24),
              _buildCostCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSingleColumnLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCustomerAndAgentSection(),
        const SizedBox(height: 16),
        _buildHotelAndDatesSection(),
        const SizedBox(height: 16),
        _buildAdultsAndKidsSection(),
        const SizedBox(height: 16),
        _buildStatusSection(),
        const SizedBox(height: 16),
        _buildRoomSelectionSection(),
        const SizedBox(height: 16),
        _buildMealSelectionSection(),
        const SizedBox(height: 16),
        _buildRemarksSection(),
        const SizedBox(height: 16),
        _buildCostCard(),
        const SizedBox(height: 16),
        _buildSubmitButton(),
      ],
    );
  }

  Widget _buildCustomerAndAgentSection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isRowLayout = screenWidth >= 700;

    if (isRowLayout) {
      return Row(
        children: [
          Expanded(
            child: TextField(
              controller: _customerController,
              decoration: const InputDecoration(
                labelText: 'Customer Name *',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _agentId.isEmpty ? null : _agentId,
              decoration: const InputDecoration(
                labelText: 'Agent',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              items: widget.agents
                  .map(
                    (Map<String, String> agent) => DropdownMenuItem<String>(
                  value: agent['id'],
                  child: Text(
                    agent['name'] ?? '',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
                  .toList(),
              onChanged: (String? value) {
                setState(() {
                  _agentId = value ?? '';
                });
              },
              isExpanded: true,
              menuMaxHeight: 300,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        TextField(
          controller: _customerController,
          decoration: const InputDecoration(
            labelText: 'Customer Name *',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _agentId.isEmpty ? null : _agentId,
          decoration: const InputDecoration(
            labelText: 'Agent',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          items: widget.agents
              .map(
                (Map<String, String> agent) => DropdownMenuItem<String>(
              value: agent['id'],
              child: Text(
                agent['name'] ?? '',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
              .toList(),
          onChanged: (String? value) {
            setState(() {
              _agentId = value ?? '';
            });
          },
          isExpanded: true,
          menuMaxHeight: 300,
        ),
      ],
    );
  }

  Widget _buildHotelAndDatesSection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isRowLayout = screenWidth >= 700;

    if (isRowLayout) {
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              initialValue: _hotelId.isEmpty ? null : _hotelId,
              decoration: const InputDecoration(
                labelText: 'Hotel *',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              items: widget.hotels
                  .map(
                    (Map<String, String> hotel) => DropdownMenuItem<String>(
                  value: hotel['id'],
                  child: Text(
                    hotel['name'] ?? '',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
                  .toList(),
              onChanged: (String? value) {
                setState(() {
                  _hotelId = value ?? '';
                });
                _loadHotelMeta();
              },
              isExpanded: true,
              menuMaxHeight: 300,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(isCheckIn: true),
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      _checkIn == null ? 'Check-in *' : _toYmd(_checkIn!),
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(isCheckIn: false),
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      _checkOut == null ? 'Check-out *' : _toYmd(_checkOut!),
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: _hotelId.isEmpty ? null : _hotelId,
          decoration: const InputDecoration(
            labelText: 'Hotel *',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          items: widget.hotels
              .map(
                (Map<String, String> hotel) => DropdownMenuItem<String>(
              value: hotel['id'],
              child: Text(
                hotel['name'] ?? '',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
              .toList(),
          onChanged: (String? value) {
            setState(() {
              _hotelId = value ?? '';
            });
            _loadHotelMeta();
          },
          isExpanded: true,
          menuMaxHeight: 300,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _selectDate(isCheckIn: true),
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(
                  _checkIn == null ? 'Check-in *' : _toYmd(_checkIn!),
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _selectDate(isCheckIn: false),
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(
                  _checkOut == null ? 'Check-out *' : _toYmd(_checkOut!),
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdultsAndKidsSection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isRowLayout = screenWidth >= 500;

    if (isRowLayout) {
      return Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: '1',
              decoration: const InputDecoration(
                labelText: 'Adults',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              keyboardType: TextInputType.number,
              onChanged: (String value) {
                setState(() {
                  _adults = int.tryParse(value) ?? 1;
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              initialValue: '0',
              decoration: const InputDecoration(
                labelText: 'Kids',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
      );
    }

    return Column(
      children: [
        TextFormField(
          initialValue: '1',
          decoration: const InputDecoration(
            labelText: 'Adults',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          keyboardType: TextInputType.number,
          onChanged: (String value) {
            setState(() {
              _adults = int.tryParse(value) ?? 1;
            });
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: '0',
          decoration: const InputDecoration(
            labelText: 'Kids',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
          keyboardType: TextInputType.number,
          onChanged: (String value) {
            setState(() {
              _kids = int.tryParse(value) ?? 0;
            });
          },
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    return DropdownButtonFormField<String>(
      initialValue: _status,
      decoration: const InputDecoration(
        labelText: 'Status',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
      isExpanded: true,
    );
  }

  Widget _buildRoomSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Room Selection',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (_roomOptions.isEmpty && _hotelId.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('No rooms available for this hotel'),
            ),
          )
        else if (_roomOptions.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('Select a hotel to view rooms'),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _roomOptions.map((BookingOption option) {
              return FilterChip(
                label: Text(
                  '${option.name} (₹${option.price.toStringAsFixed(0)}/day)',
                  overflow: TextOverflow.ellipsis,
                ),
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
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildMealSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Meal Selection',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (_mealOptions.isEmpty && _hotelId.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('No meal plans available for this hotel'),
            ),
          )
        else if (_mealOptions.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('Select a hotel to view meal plans'),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _mealOptions.map((BookingOption option) {
              return FilterChip(
                label: Text(
                  '${option.name} (₹${option.price.toStringAsFixed(0)}/person)',
                  overflow: TextOverflow.ellipsis,
                ),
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
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildRemarksSection() {
    return TextField(
      controller: _remarksController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Remarks',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildCostCard() {
    final double grandTotal = _roomCost + _mealCost;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cost Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _costRow('Room Cost', _roomCost),
            _costRow('Meal Cost', _mealCost),
            const Divider(height: 24),
            _costRow('Grand Total', grandTotal, isTotal: true),
            if (_nights > 1) ...[
              const SizedBox(height: 8),
              Text(
                'Based on $_nights night(s)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _costRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '₹${value.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? Theme.of(context).colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _create,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          _isSaving ? 'Creating Booking...' : 'Create Booking',
          style: const TextStyle(fontSize: 16),
        ),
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