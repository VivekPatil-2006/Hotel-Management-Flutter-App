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

  String _statusFilter = 'all';
  String _hotelFilter = 'all';
  String _roomTypeFilter = 'all';
  DateTime? _fromDate;
  DateTime? _toDate;

  static const List<_StatusFilter> _statusFilters = <_StatusFilter>[
    _StatusFilter(label: 'All', value: 'all'),
    _StatusFilter(label: 'Pending', value: 'pending'),
    _StatusFilter(label: 'Confirmed', value: 'confirmed'),
    _StatusFilter(label: 'Completed', value: 'completed'),
    _StatusFilter(label: 'Cancelled', value: 'cancelled'),
  ];

  static const List<String> _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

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

        if (_hotelFilter != 'all' &&
            !_hotels.any((Map<String, String> hotel) => hotel['id'] == _hotelFilter)) {
          _hotelFilter = 'all';
        }

        final List<String> availableRooms = _roomTypesFrom(bookings);
        if (_roomTypeFilter != 'all' && !availableRooms.contains(_roomTypeFilter)) {
          _roomTypeFilter = 'all';
        }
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
    final List<BookingItem> matches = _bookings.where((BookingItem booking) {
      final bool matchesSearch = query.isEmpty ||
          booking.customer.toLowerCase().contains(query) ||
          booking.hotel.toLowerCase().contains(query) ||
          booking.agent.toLowerCase().contains(query) ||
          booking.code.toLowerCase().contains(query);

      final bool matchesStatus =
          _statusFilter == 'all' || booking.status.toLowerCase() == _statusFilter;

      final bool matchesHotel =
          _hotelFilter == 'all' || booking.hotelId == _hotelFilter;

      final bool matchesRoom = _roomTypeFilter == 'all' ||
          booking.rooms.any((String room) => room.toLowerCase() == _roomTypeFilter.toLowerCase());

      final bool matchesDate = _matchesDateRange(booking);

      return matchesSearch && matchesStatus && matchesHotel && matchesRoom && matchesDate;
    }).toList()
      ..sort((BookingItem a, BookingItem b) => _compareDates(b.checkIn, a.checkIn));

    return matches;
  }

  double get _totalRevenue {
    return _bookings.fold<double>(0, (double sum, BookingItem booking) => sum + booking.grandTotal);
  }

  Map<String, int> get _statusBreakdown {
    final Map<String, int> counts = <String, int>{
      'pending': 0,
      'confirmed': 0,
      'completed': 0,
      'cancelled': 0,
    };

    for (final BookingItem booking in _bookings) {
      final String key = booking.status.toLowerCase();
      counts[key] = (counts[key] ?? 0) + 1;
    }

    counts['total'] = _bookings.length;
    return counts;
  }

  bool get _hasAdvancedFilters {
    return !(_statusFilter == 'all' &&
        _hotelFilter == 'all' &&
        _roomTypeFilter == 'all' &&
        _fromDate == null &&
        _toDate == null);
  }

  List<String> get _roomTypes => _roomTypesFrom(_bookings);

  List<String> _roomTypesFrom(List<BookingItem> source) {
    final Set<String> values = <String>{};
    for (final BookingItem booking in source) {
      for (final String room in booking.rooms) {
        final String trimmed = room.trim();
        if (trimmed.isNotEmpty) {
          values.add(trimmed);
        }
      }
    }
    final List<String> sorted = values.toList()
      ..sort((String a, String b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return sorted;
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
                value: selected,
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

  Future<void> _cancelBooking(BookingItem booking) async {
    if (booking.status.toLowerCase() == 'cancelled') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking already cancelled')),
      );
      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel booking'),
          content: const Text('This will mark the booking as Cancelled. Continue?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep booking'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cancel booking'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await _service.updateStatus(bookingId: booking.id, status: 'Cancelled');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled')),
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
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _BookingDetailsSheet(
          booking: booking,
          currencyFormatter: _formatCurrency,
          onUpdateStatus: () {
            Navigator.of(context).pop();
            _updateStatus(booking);
          },
          onCancel: () {
            Navigator.of(context).pop();
            _cancelBooking(booking);
          },
          onDelete: () {
            Navigator.of(context).pop();
            _deleteBooking(booking);
          },
        );
      },
    );
  }

  bool _matchesDateRange(BookingItem booking) {
    if (_fromDate == null && _toDate == null) {
      return true;
    }

    final DateTime? start = _parseDate(booking.checkIn);
    final DateTime? end = _parseDate(booking.checkOut.isEmpty ? booking.checkIn : booking.checkOut);
    if (start == null) {
      return false;
    }

    final DateTime effectiveEnd = end ?? start;
    final DateTime from = _fromDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final DateTime to = _toDate ?? DateTime(9999, 12, 31);

    return !effectiveEnd.isBefore(from) && !start.isAfter(to);
  }

  DateTime? _parseDate(String raw) {
    if (raw.isEmpty) {
      return null;
    }
    return DateTime.tryParse(raw);
  }

  int _compareDates(String a, String b) {
    final DateTime? dateA = _parseDate(a);
    final DateTime? dateB = _parseDate(b);
    if (dateA == null && dateB == null) {
      return 0;
    }
    if (dateA == null) {
      return -1;
    }
    if (dateB == null) {
      return 1;
    }
    return dateA.compareTo(dateB);
  }

  Future<void> _pickDateRange() async {
    final DateTime now = DateTime.now();
    final DateTime initialStart = _fromDate ?? now.subtract(const Duration(days: 7));
    final DateTime initialEnd = _toDate ?? now.add(const Duration(days: 7));

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 3),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _fromDate = picked.start;
      _toDate = picked.end;
    });
  }

  void _clearFilters() {
    setState(() {
      _statusFilter = 'all';
      _hotelFilter = 'all';
      _roomTypeFilter = 'all';
      _fromDate = null;
      _toDate = null;
    });
  }

  String _formatShortDate(DateTime date) {
    final String month = _monthNames[date.month - 1];
    final String day = date.day.toString().padLeft(2, '0');
    return '$day $month ${date.year}';
  }

  String get _dateRangeLabel {
    if (_fromDate == null && _toDate == null) {
      return 'Any dates';
    }

    if (_fromDate != null && _toDate != null) {
      return '${_formatShortDate(_fromDate!)} - ${_formatShortDate(_toDate!)}';
    }

    if (_fromDate != null) {
      return 'From ${_formatShortDate(_fromDate!)}';
    }

    return 'Until ${_formatShortDate(_toDate!)}';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green.shade600;
      case 'completed':
        return Colors.blueGrey.shade600;
      case 'cancelled':
        return Colors.red.shade600;
      default:
        return Colors.orange.shade700;
    }
  }

  String _formatCurrency(double value) {
    final int rounded = value.round();
    final String digits = rounded.abs().toString();
    if (digits.length <= 3) {
      return 'INR ${rounded < 0 ? '-$digits' : digits}';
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
    final String formatted = parts.join(',');
    final String joined = formatted.isEmpty ? last3 : '$formatted,$last3';
    return 'INR ${rounded < 0 ? '-$joined' : joined}';
  }

  Widget _buildSearchAndActions(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Manage all bookings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by code, customer, agent or hotel',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _openCreate,
                  icon: const Icon(Icons.add),
                  label: const Text('New Booking'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme) {
    final Map<String, int> counts = _statusBreakdown;
    final List<_SummaryCardData> cards = <_SummaryCardData>[
      _SummaryCardData(
        label: 'Total bookings',
        value: '${counts['total'] ?? 0}',
        icon: Icons.playlist_add_check_circle_outlined,
        color: theme.colorScheme.primary,
      ),
      _SummaryCardData(
        label: 'Confirmed',
        value: '${counts['confirmed'] ?? 0}',
        icon: Icons.verified_outlined,
        color: Colors.green.shade600,
      ),
      _SummaryCardData(
        label: 'Pending',
        value: '${counts['pending'] ?? 0}',
        icon: Icons.pending_actions_outlined,
        color: Colors.orange.shade700,
      ),
      _SummaryCardData(
        label: 'Revenue',
        value: _formatCurrency(_totalRevenue),
        icon: Icons.currency_rupee,
        color: Colors.indigo.shade600,
        isEmphasised: true,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final double halfWidth = (maxWidth - 12) / 2;
        double cardWidth;
        if (maxWidth < 360) {
          cardWidth = maxWidth;
        } else {
          cardWidth = halfWidth.clamp(150, 260);
        }

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards
              .map(
                (_SummaryCardData data) => SizedBox(
                  width: cardWidth,
                  child: _SummaryCard(data: data),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildStatusFilterChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _statusFilters.map((_StatusFilter status) {
        final bool selected = _statusFilter == status.value;
        return ChoiceChip(
          label: Text(status.label),
          selected: selected,
          onSelected: (bool value) {
            if (!value) {
              return;
            }
            setState(() {
              _statusFilter = status.value;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildAdvancedFilters(BuildContext context) {
    final List<DropdownMenuItem<String>> hotelItems = <DropdownMenuItem<String>>[
      const DropdownMenuItem<String>(
        value: 'all',
        child: Text('All hotels'),
      ),
      ..._hotels.map((Map<String, String> hotel) {
        final String id = hotel['id'] ?? '';
        final String name = hotel['name'] ?? 'Hotel $id';
        return DropdownMenuItem<String>(
          value: id,
          child: Text(name),
        );
      }),
    ];

    final List<DropdownMenuItem<String>> roomItems = <DropdownMenuItem<String>>[
      const DropdownMenuItem<String>(
        value: 'all',
        child: Text('All room types'),
      ),
      ..._roomTypes.map(
        (String room) => DropdownMenuItem<String>(
          value: room,
          child: Text(room),
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= 640;

        Widget buildDropdowns() {
          final List<Widget> children = <Widget>[
            DropdownButtonFormField<String>(
              value: _hotelFilter,
              decoration: const InputDecoration(
                labelText: 'Hotel',
                border: OutlineInputBorder(),
              ),
              items: hotelItems,
              onChanged: (String? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _hotelFilter = value;
                });
              },
            ),
            DropdownButtonFormField<String>(
              value: _roomTypeFilter,
              decoration: const InputDecoration(
                labelText: 'Room type',
                border: OutlineInputBorder(),
              ),
              items: roomItems,
              onChanged: (String? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _roomTypeFilter = value;
                });
              },
            ),
          ];

          if (isWide) {
            return Row(
              children: <Widget>[
                Expanded(child: children[0]),
                const SizedBox(width: 12),
                Expanded(child: children[1]),
              ],
            );
          }

          return Column(
            children: <Widget>[
              children[0],
              const SizedBox(height: 12),
              children[1],
            ],
          );
        }

        Widget buildDateRow() {
          final Widget dateButton = OutlinedButton.icon(
            onPressed: _pickDateRange,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(_dateRangeLabel),
          );

          final Widget? clearButton = _hasAdvancedFilters
              ? TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear filters'),
                )
              : null;

          if (isWide) {
            return Row(
              children: <Widget>[
                Expanded(child: dateButton),
                const SizedBox(width: 12),
                if (clearButton != null)
                  clearButton,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              dateButton,
              if (clearButton != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: clearButton,
                ),
            ],
          );
        }

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                buildDropdowns(),
                const SizedBox(height: 12),
                buildDateRow(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingCard(BookingItem booking) {
    final Color statusColor = _statusColor(booking.status);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        booking.code,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${booking.customer} • ${booking.agent}'),
                      Text(
                        booking.hotel,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (String value) {
                    switch (value) {
                      case 'view':
                        _showDetails(booking);
                        break;
                      case 'status':
                        _updateStatus(booking);
                        break;
                      case 'cancel':
                        _cancelBooking(booking);
                        break;
                      case 'delete':
                        _deleteBooking(booking);
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    final List<PopupMenuEntry<String>> items = <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'view',
                        child: ListTile(
                          leading: Icon(Icons.visibility_outlined),
                          title: Text('View details'),
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'status',
                        child: ListTile(
                          leading: Icon(Icons.sync_alt_outlined),
                          title: Text('Update status'),
                        ),
                      ),
                    ];

                    if (booking.status.toLowerCase() != 'cancelled') {
                      items.add(
                        const PopupMenuItem<String>(
                          value: 'cancel',
                          child: ListTile(
                            leading: Icon(Icons.cancel_outlined),
                            title: Text('Cancel booking'),
                          ),
                        ),
                      );
                    }

                    items.add(
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('Delete booking'),
                        ),
                      ),
                    );

                    return items;
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${booking.checkIn} → ${booking.checkOut.isEmpty ? booking.checkIn : booking.checkOut}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('Guests: ${booking.adults} adults · ${booking.kids} kids'),
            if (booking.rooms.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: booking.rooms
                      .map(
                        (String room) => _Pill(text: room),
                      )
                      .toList(),
                ),
              ),
            if (booking.meals.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: booking.meals
                      .map(
                        (String meal) => _Pill(text: meal, icon: Icons.restaurant_outlined),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Room: ${_formatCurrency(booking.totalRoomCost)}'),
                    Text('Meal: ${_formatCurrency(booking.totalMealCost)}'),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    const Text('Grand total', style: TextStyle(color: Colors.grey)),
                    Text(
                      _formatCurrency(booking.grandTotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                TextButton.icon(
                  onPressed: () => _showDetails(booking),
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('View details'),
                ),
                if (booking.status.toLowerCase() != 'cancelled')
                  TextButton.icon(
                    onPressed: () => _cancelBooking(booking),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancel booking'),
                  ),
                TextButton.icon(
                  onPressed: () => _updateStatus(booking),
                  icon: const Icon(Icons.sync_alt_outlined),
                  label: const Text('Update status'),
                ),
              ],
            ),
            if (booking.remarks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Notes: ${booking.remarks}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<BookingItem> filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Bookings'),
        actions: <Widget>[
          IconButton(
            onPressed: _openCreate,
            icon: const Icon(Icons.add),
            tooltip: 'Create Booking',
          ),
          IconButton(
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeBookings),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _buildSearchAndActions(context),
                          const SizedBox(height: 12),
                          _buildSummaryCards(theme),
                          const SizedBox(height: 12),
                          _buildStatusFilterChips(),
                          const SizedBox(height: 12),
                          _buildAdvancedFilters(context),
                        ],
                      ),
                    ),
                  ),
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const <Widget>[
                            Icon(Icons.event_busy, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('No bookings found'),
                            SizedBox(height: 4),
                            Text('Try adjusting your filters or create a new booking'),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: index == filtered.length - 1 ? 0 : 12,
                              ),
                              child: _buildBookingCard(filtered[index]),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Create Booking'),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: Colors.grey.shade600),
            const SizedBox(width: 4),
          ],
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _SummaryCardData {
  const _SummaryCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isEmphasised = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isEmphasised;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data});

  final _SummaryCardData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      elevation: data.isEmphasised ? 2 : 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(data.icon, color: data.color),
            const SizedBox(height: 12),
            Text(
              data.value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: data.isEmphasised ? data.color : null,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              data.label,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilter {
  const _StatusFilter({required this.label, required this.value});

  final String label;
  final String value;
}

class _BookingDetailsSheet extends StatelessWidget {
  const _BookingDetailsSheet({
    required this.booking,
    required this.currencyFormatter,
    required this.onUpdateStatus,
    required this.onCancel,
    required this.onDelete,
  });

  final BookingItem booking;
  final String Function(double value) currencyFormatter;
  final VoidCallback onUpdateStatus;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      minChildSize: 0.5,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (BuildContext context, ScrollController controller) {
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  blurRadius: 20,
                  color: Colors.black26,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: <Widget>[
                const SizedBox(height: 12),
                Container(
                  width: 50,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                    children: <Widget>[
                      Text(
                        booking.code,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text('${booking.customer} • ${booking.agent}'),
                      Text(
                        booking.hotel,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(label: 'Status', value: booking.status),
                      _DetailRow(label: 'Stay', value: '${booking.checkIn} → ${booking.checkOut.isEmpty ? booking.checkIn : booking.checkOut}'),
                      _DetailRow(label: 'Guests', value: '${booking.adults} adults, ${booking.kids} kids'),
                      _DetailRow(label: 'Agent', value: booking.agent.isEmpty ? '-' : booking.agent),
                      _DetailRow(label: 'Hotel', value: booking.hotel.isEmpty ? '-' : booking.hotel),
                      const SizedBox(height: 16),
                      const Text('Financials', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _DetailRow(label: 'Rooms', value: currencyFormatter(booking.totalRoomCost)),
                      _DetailRow(label: 'Meals', value: currencyFormatter(booking.totalMealCost)),
                      _DetailRow(label: 'Grand total', value: currencyFormatter(booking.grandTotal), bold: true),
                      if (booking.rooms.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 16),
                        const Text('Rooms', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: booking.rooms.map((String room) => _Pill(text: room)).toList(),
                        ),
                      ],
                      if (booking.meals.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 16),
                        const Text('Meals', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: booking.meals
                              .map((String meal) => _Pill(text: meal, icon: Icons.restaurant_outlined))
                              .toList(),
                        ),
                      ],
                      if (booking.remarks.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 16),
                        const Text('Remarks', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(booking.remarks),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final bool vertical = constraints.maxWidth < 520;

                      final Widget updateButton = OutlinedButton.icon(
                        onPressed: onUpdateStatus,
                        icon: const Icon(Icons.sync_alt_outlined),
                        label: const Text('Update status'),
                      );

                      final Widget cancelButton = OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Cancel booking'),
                      );

                      final Widget deleteButton = FilledButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete booking'),
                      );

                      if (vertical) {
                        return Column(
                          children: <Widget>[
                            SizedBox(width: double.infinity, child: updateButton),
                            const SizedBox(height: 12),
                            SizedBox(width: double.infinity, child: cancelButton),
                            const SizedBox(height: 12),
                            SizedBox(width: double.infinity, child: deleteButton),
                          ],
                        );
                      }

                      return Row(
                        children: <Widget>[
                          Expanded(child: updateButton),
                          const SizedBox(width: 12),
                          Expanded(child: cancelButton),
                          const SizedBox(width: 12),
                          Expanded(child: deleteButton),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
