import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';
import 'package:hotel_management_system/Admin/Hotels/screens/admin_hotel_details_screen.dart';
import 'package:hotel_management_system/Admin/Hotels/services/services.dart';

class AdminHotelsScreen extends StatefulWidget {
  const AdminHotelsScreen({super.key});

  @override
  State<AdminHotelsScreen> createState() => _AdminHotelsScreenState();
}

class _AdminHotelsScreenState extends State<AdminHotelsScreen> {
  final HotelsService _service = const HotelsService();
  final TextEditingController _searchController = TextEditingController();

  List<HotelItem> _hotels = <HotelItem>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHotels() async {
    setState(() {
      _loading = true;
    });

    try {
      final List<HotelItem> hotels = await _service.fetchHotels();
      if (!mounted) {
        return;
      }
      setState(() {
        _hotels = hotels;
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

  Future<void> _openCreate([HotelItem? editingHotel]) async {
    final TextEditingController name =
        TextEditingController(text: editingHotel?.name ?? '');
    final TextEditingController city =
        TextEditingController(text: editingHotel?.city ?? '');
    final TextEditingController region =
        TextEditingController(text: editingHotel?.region ?? '');
    final TextEditingController street =
        TextEditingController(text: editingHotel?.street ?? '');
    final TextEditingController contactPerson =
        TextEditingController(text: editingHotel?.contactPerson ?? '');
    final TextEditingController phone =
        TextEditingController(text: editingHotel?.phone ?? '');
    final TextEditingController email =
        TextEditingController(text: editingHotel?.email ?? '');
    int rating = editingHotel?.rating == 0 ? 3 : (editingHotel?.rating ?? 3);

    final bool? shouldSave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(editingHotel == null ? 'Add Hotel' : 'Edit Hotel'),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextField(
                        controller: name,
                        decoration: const InputDecoration(
                          labelText: 'Hotel Name *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: region,
                              decoration: const InputDecoration(
                                labelText: 'Region',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: city,
                              decoration: const InputDecoration(
                                labelText: 'City *',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: street,
                        decoration: const InputDecoration(labelText: 'Street'),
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
                            rating = value ?? 3;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: contactPerson,
                        decoration: const InputDecoration(
                          labelText: 'Contact Person',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: phone,
                              decoration: const InputDecoration(labelText: 'Phone'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: email,
                              decoration: const InputDecoration(labelText: 'Email'),
                            ),
                          ),
                        ],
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
                  child: Text(editingHotel == null ? 'Create' : 'Update'),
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

    if (name.text.trim().isEmpty || city.text.trim().isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and city are required')),
      );
      return;
    }

    final HotelPayload payload = HotelPayload(
      name: name.text.trim(),
      city: city.text.trim(),
      region: region.text.trim(),
      street: street.text.trim(),
      rating: rating,
      contactPerson: contactPerson.text.trim(),
      phone: phone.text.trim(),
      email: email.text.trim(),
    );

    try {
      if (editingHotel == null) {
        await _service.createHotel(payload);
      } else {
        await _service.updateHotel(editingHotel.id, payload);
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            editingHotel == null
                ? 'Hotel added successfully'
                : 'Hotel updated successfully',
          ),
        ),
      );
      await _loadHotels();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteHotel(HotelItem hotel) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Hotel'),
          content: const Text('Are you sure? This action cannot be undone.'),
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
      await _service.deleteHotel(hotel.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hotel removed')),
      );
      await _loadHotels();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<HotelItem> get _filtered {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _hotels;
    }

    return _hotels.where((HotelItem hotel) {
      return hotel.name.toLowerCase().contains(query) ||
          hotel.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<HotelItem> filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotels'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            onPressed: () => _openCreate(),
            icon: const Icon(Icons.add),
            tooltip: 'Add Hotel',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeHotels),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search hotels...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No hotels found'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: filtered.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final HotelItem hotel = filtered[index];
                          return Card(
                            child: ListTile(
                              title: Text(hotel.name),
                              subtitle: Text(
                                '${hotel.city} • ${hotel.contactPerson}\n${hotel.phone}',
                              ),
                              isThreeLine: true,
                              trailing: Wrap(
                                spacing: 4,
                                children: <Widget>[
                                  IconButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              AdminHotelDetailsScreen(hotelId: hotel.id),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.visibility_outlined),
                                    tooltip: 'View Details',
                                  ),
                                  IconButton(
                                    onPressed: () => _openCreate(hotel),
                                    icon: const Icon(Icons.edit_outlined),
                                    tooltip: 'Edit',
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteHotel(hotel),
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
        onPressed: () => _openCreate(),
        icon: const Icon(Icons.add),
        label: const Text('Add Hotel'),
      ),
    );
  }
}
