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
  List<AmenityItem> _amenities = <AmenityItem>[];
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
      final List<AmenityItem> amenities = await _service.fetchAmenitiesByHotel(widget.hotelId);

      if (!mounted) {
        return;
      }

      setState(() {
        _hotel = hotel;
        _rooms = rooms;
        _meals = meals;
        _amenities = amenities;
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

  Future<void> _openRoomDialog([RoomItem? editingRoom]) async {
    final TextEditingController typeController =
        TextEditingController(text: editingRoom?.type ?? '');
    final TextEditingController countController =
        TextEditingController(text: editingRoom == null ? '' : editingRoom.count.toString());
    final TextEditingController priceController = TextEditingController(
      text: editingRoom == null ? '' : editingRoom.price.toStringAsFixed(0),
    );
    int rating = editingRoom?.rating == 0 ? 1 : (editingRoom?.rating ?? 1);
    final List<_FacilityEntry> facilities = editingRoom != null
        ? _entriesFromMap(editingRoom.facilities)
        : <_FacilityEntry>[const _FacilityEntry('', '')];

    final bool? shouldSave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(editingRoom == null ? 'Add Room' : 'Edit Room'),
              content: SizedBox(
                width: 600,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: typeController,
                        decoration: const InputDecoration(labelText: 'Room Type *'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: countController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Count *'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Price Per Day *'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        initialValue: rating,
                        decoration: const InputDecoration(labelText: 'Rating'),
                        items: <DropdownMenuItem<int>>[
                          for (int i = 1; i <= 5; i++)
                            DropdownMenuItem<int>(
                              value: i,
                              child: Text('$i Star${i > 1 ? 's' : ''}'),
                            ),
                        ],
                        onChanged: (int? value) {
                          setDialogState(() {
                            rating = value ?? 1;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Facilities',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: List<Widget>.generate(facilities.length, (int index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(labelText: 'Name'),
                                    initialValue: facilities[index].key,
                                    onChanged: (String value) {
                                      facilities[index] = _FacilityEntry(
                                        value,
                                        facilities[index].value,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    decoration: const InputDecoration(labelText: 'Value'),
                                    initialValue: facilities[index].value,
                                    onChanged: (String value) {
                                      facilities[index] = _FacilityEntry(
                                        facilities[index].key,
                                        value,
                                      );
                                    },
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setDialogState(() {
                                      if (facilities.length == 1) {
                                        facilities[0] = const _FacilityEntry('', '');
                                      } else {
                                        facilities.removeAt(index);
                                      }
                                    });
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              facilities.add(const _FacilityEntry('', ''));
                            });
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Facility'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(editingRoom == null ? 'Create' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (shouldSave != true) {
      return;
    }

    final String type = typeController.text.trim();
    final int? count = int.tryParse(countController.text.trim());
    final double? price = double.tryParse(priceController.text.trim());

    if (type.isEmpty || count == null || count <= 0 || price == null || price <= 0) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type, count and price are required')), 
      );
      return;
    }

    final RoomPayload payload = RoomPayload(
      hotelId: widget.hotelId,
      type: type,
      count: count,
      price: price,
      rating: rating,
      facilities: _facilityMapFromEntries(facilities),
    );

    try {
      if (editingRoom == null) {
        await _service.createRoom(payload);
      } else {
        await _service.updateRoom(editingRoom.id, payload);
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editingRoom == null ? 'Room added' : 'Room updated'),
        ),
      );
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _openMealDialog([MealItem? editingMeal]) async {
    final TextEditingController mealTypeController =
        TextEditingController(text: editingMeal?.mealType ?? '');
    final TextEditingController categoryController =
        TextEditingController(text: editingMeal?.category ?? '');
    final TextEditingController dishNameController =
        TextEditingController(text: editingMeal?.dishName ?? '');
    final TextEditingController priceController = TextEditingController(
      text: editingMeal == null ? '' : editingMeal.price.toStringAsFixed(0),
    );

    final bool? shouldSave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(editingMeal == null ? 'Add Meal' : 'Edit Meal'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextField(
                    controller: dishNameController,
                    decoration: const InputDecoration(labelText: 'Dish Name *'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: mealTypeController,
                          decoration: const InputDecoration(labelText: 'Meal Type'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: categoryController,
                          decoration: const InputDecoration(labelText: 'Category'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price *'),
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(editingMeal == null ? 'Create' : 'Update'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) {
      return;
    }

    final String dishName = dishNameController.text.trim();
    final double? price = double.tryParse(priceController.text.trim());

    if (dishName.isEmpty || price == null || price <= 0) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dish name and valid price are required')),
      );
      return;
    }

    final MealPayload payload = MealPayload(
      hotelId: widget.hotelId,
      mealType: mealTypeController.text.trim(),
      category: categoryController.text.trim(),
      dishName: dishName,
      price: price,
    );

    try {
      if (editingMeal == null) {
        await _service.createMeal(payload);
      } else {
        await _service.updateMeal(editingMeal.id, payload);
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editingMeal == null ? 'Meal added' : 'Meal updated'),
        ),
      );
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _openAmenityDialog([AmenityItem? editingAmenity]) async {
    final TextEditingController nameController =
        TextEditingController(text: editingAmenity?.name ?? '');
    final TextEditingController priceController = TextEditingController(
      text: editingAmenity == null ? '0' : editingAmenity.price.toStringAsFixed(0),
    );

    final bool? shouldSave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(editingAmenity == null ? 'Add Amenity' : 'Edit Amenity'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Amenity Name *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(editingAmenity == null ? 'Create' : 'Update'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) {
      return;
    }

    final String name = nameController.text.trim();
    final double? price = double.tryParse(priceController.text.trim());

    if (name.isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amenity name is required')),
      );
      return;
    }

    final AmenityPayload payload = AmenityPayload(
      hotelId: widget.hotelId,
      name: name,
      price: price == null || price < 0 ? 0 : price,
    );

    try {
      if (editingAmenity == null) {
        await _service.createAmenity(payload);
      } else {
        await _service.updateAmenity(editingAmenity.id, payload);
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editingAmenity == null ? 'Amenity added' : 'Amenity updated'),
        ),
      );
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteRoom(RoomItem room) async {
    final bool confirmed = await _confirmDelete('Delete room?');
    if (!confirmed) {
      return;
    }

    try {
      await _service.deleteRoom(room.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room deleted')),
      );
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteMeal(MealItem meal) async {
    final bool confirmed = await _confirmDelete('Delete meal?');
    if (!confirmed) {
      return;
    }

    try {
      await _service.deleteMeal(meal.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal deleted')),
      );
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteAmenity(AmenityItem amenity) async {
    final bool confirmed = await _confirmDelete('Delete amenity?');
    if (!confirmed) {
      return;
    }

    try {
      await _service.deleteAmenity(amenity.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amenity deleted')),
      );
      await _load();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<bool> _confirmDelete(String message) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text(message),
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

    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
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
              Tab(icon: Icon(Icons.local_offer, color: Colors.white), text: 'Amenities'),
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
                      _amenitiesTab(context),
                    ],
                  ),
      ),
    );
  }

  Widget _basicInfoTab(BuildContext context) {
    final HotelItem hotel = _hotel!;
    final String imageUrl = hotel.profileImageUrl.trim();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 38,
                  foregroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                  child: imageUrl.isEmpty
                      ? Text(
                          _initials(hotel.name),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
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
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => _openRoomDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add Room'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _rooms.isEmpty
              ? const Center(child: Text('No rooms added yet'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _rooms.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final RoomItem room = _rooms[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(room.type),
                              subtitle: Text(
                                'Count: ${room.count} • INR ${room.price.toStringAsFixed(0)}/day',
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (String value) {
                                  if (value == 'edit') {
                                    _openRoomDialog(room);
                                  } else if (value == 'delete') {
                                    _deleteRoom(room);
                                  }
                                },
                                itemBuilder: (BuildContext context) =>
                                    const <PopupMenuEntry<String>>[
                                  PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                            Wrap(
                              spacing: 2,
                              children: List<Widget>.generate(
                                room.rating,
                                (int i) => const Icon(
                                  Icons.star,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                              ),
                            ),
                            if (room.facilities.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: room.facilities.entries
                                    .map(
                                      (MapEntry<String, String> entry) => Chip(
                                        label: Text('${entry.key}: ${entry.value}'),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _mealsTab(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => _openMealDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add Meal'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _meals.isEmpty
              ? const Center(child: Text('No meals added yet'))
              : ListView.separated(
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
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'INR ${meal.price.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (String value) {
                                if (value == 'edit') {
                                  _openMealDialog(meal);
                                } else if (value == 'delete') {
                                  _deleteMeal(meal);
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  const <PopupMenuEntry<String>>[
                                PopupMenuItem<String>(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _amenitiesTab(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => _openAmenityDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add Amenity'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _amenities.isEmpty
              ? const Center(child: Text('No amenities added yet'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _amenities.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final AmenityItem amenity = _amenities[index];
                    return Card(
                      child: ListTile(
                        title: Text(amenity.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'INR ${amenity.price.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (String value) {
                                if (value == 'edit') {
                                  _openAmenityDialog(amenity);
                                } else if (value == 'delete') {
                                  _deleteAmenity(amenity);
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  const <PopupMenuEntry<String>>[
                                PopupMenuItem<String>(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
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

  List<_FacilityEntry> _entriesFromMap(Map<String, String> source) {
    if (source.isEmpty) {
      return <_FacilityEntry>[const _FacilityEntry('', '')];
    }

    return source.entries
        .map((MapEntry<String, String> entry) => _FacilityEntry(entry.key, entry.value))
        .toList();
  }

  Map<String, String> _facilityMapFromEntries(List<_FacilityEntry> entries) {
    final Map<String, String> parsed = <String, String>{};
    for (final _FacilityEntry entry in entries) {
      final String key = entry.key.trim();
      final String value = entry.value.trim();
      if (key.isNotEmpty && value.isNotEmpty) {
        parsed[key] = value;
      }
    }

    return parsed;
  }

  String _initials(String value) {
    final List<String> parts = value
        .split(' ')
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return 'H';
    }

    final String first = parts.first[0];
    final String second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }
}

class _FacilityEntry {
  const _FacilityEntry(this.key, this.value);

  final String key;
  final String value;
}
