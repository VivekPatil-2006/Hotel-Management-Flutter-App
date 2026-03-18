import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Hotels/screens/admin_hotels_screen.dart';
import 'package:hotel_management_system/Admin/Hotels/services/services.dart';

class AdminHotelDetailsScreen extends StatefulWidget {
  const AdminHotelDetailsScreen({
    super.key,
    required this.hotelId,
  });

  final String hotelId;

  @override
  State<AdminHotelDetailsScreen> createState() => _AdminHotelDetailsScreenState();
}

class _AdminHotelDetailsScreenState extends State<AdminHotelDetailsScreen> {
  final HotelsService _service = const HotelsService();

  HotelItem? _hotel;
  List<RoomItem> _rooms = <RoomItem>[];
  List<MealItem> _meals = <MealItem>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

    try {
      final HotelItem hotel = await _service.fetchHotelById(widget.hotelId);
      final List<RoomItem> rooms = await _service.fetchRoomsByHotel(widget.hotelId);
      final List<MealItem> meals = await _service.fetchMealsByHotel(widget.hotelId);

      if (!mounted) {
        return;
      }

      setState(() {
        _hotel = hotel;
        _rooms = rooms;
        _meals = meals;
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const AdminHotelsScreen(),
                ),
              );
            },
          ),
          title: Text(_hotel?.name ?? 'Hotel Details'),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: <Tab>[
              Tab(icon: Icon(Icons.apartment, color: Colors.white), text: 'Basic Info'),
              Tab(icon: Icon(Icons.bed, color: Colors.white), text: 'Rooms'),
              Tab(icon: Icon(Icons.restaurant, color: Colors.white), text: 'Meals'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _hotel == null
                ? const Center(child: Text('Hotel not found'))
                : TabBarView(
                    children: <Widget>[
                      _basicInfoTab(context),
                      _roomsTab(context),
                      _mealsTab(context),
                    ],
                  ),
      ),
    );
  }

  Widget _basicInfoTab(BuildContext context) {
    final HotelItem hotel = _hotel!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                _row('Hotel Name', hotel.name),
                _row('Region', hotel.region),
                _row('City', hotel.city),
                _row('Street', hotel.street),
                _ratingRow(hotel.rating),
                _row('Contact Person', hotel.contactPerson),
                _row('Phone', hotel.phone),
                _row('Email', hotel.email),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _roomsTab(BuildContext context) {
    if (_rooms.isEmpty) {
      return const Center(child: Text('No rooms added yet'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _rooms.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final RoomItem room = _rooms[index];
        return Card(
          child: ListTile(
            title: Text(room.type),
            subtitle: Text('Count: ${room.count} • INR ${room.price.toStringAsFixed(0)}/day'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: List<Widget>.generate(
                room.rating,
                (int i) => const Icon(Icons.star, size: 14, color: Colors.amber),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _mealsTab(BuildContext context) {
    if (_meals.isEmpty) {
      return const Center(child: Text('No meals added yet'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _meals.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final MealItem meal = _meals[index];
        return Card(
          child: ListTile(
            title: Text(meal.dishName),
            subtitle: Text('${meal.mealType} • ${meal.category}'),
            trailing: Text(
              'INR ${meal.price.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
      },
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(value.isEmpty ? '-' : value),
          ),
        ],
      ),
    );
  }

  Widget _ratingRow(int rating) {
    final int safeRating = rating < 0 ? 0 : rating;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          const SizedBox(
            width: 110,
            child: Text('Rating', style: TextStyle(color: Colors.grey)),
          ),
          Wrap(
            spacing: 2,
            children: List<Widget>.generate(
              safeRating,
              (int index) => const Icon(Icons.star, size: 16, color: Colors.amber),
            ),
          ),
        ],
      ),
    );
  }
}
