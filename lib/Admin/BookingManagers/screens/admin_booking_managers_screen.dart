import 'package:flutter/material.dart';

import '../../Drawer/widgets/admin_drawer.dart';
import '../services/services.dart';
import 'admin_booking_manager_details_screen.dart';
import 'admin_create_booking_manager_screen.dart';

class AdminBookingManagersScreen extends StatefulWidget {
  const AdminBookingManagersScreen({super.key});

  @override
  State<AdminBookingManagersScreen> createState() =>
      _AdminBookingManagersScreenState();
}

class _AdminBookingManagersScreenState extends State<AdminBookingManagersScreen> {
  final BookingManagersService _service = const BookingManagersService();
  final TextEditingController _searchController = TextEditingController();

  List<BookingManager> _managers = <BookingManager>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadManagers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadManagers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final List<BookingManager> data = await _service.fetchManagers();
      if (!mounted) {
        return;
      }
      setState(() {
        _managers = data;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openCreate([BookingManager? editingManager]) async {
    final bool? refresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            AdminCreateBookingManagerScreen(editingManager: editingManager),
      ),
    );

    if (refresh == true) {
      await _loadManagers();
    }
  }

  Future<void> _deleteManager(BookingManager manager) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Booking Manager'),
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
      await _service.deleteManager(manager.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking manager removed')),
      );
      await _loadManagers();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<BookingManager> get _filtered {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _managers;
    }

    return _managers.where((BookingManager manager) {
      return manager.name.toLowerCase().contains(query) ||
          manager.phone.toLowerCase().contains(query) ||
          manager.region.toLowerCase().contains(query) ||
          manager.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<BookingManager> filtered = _filtered;
    final double width = MediaQuery.sizeOf(context).width;
    final bool isSmallScreen = width < 600;
    final bool isMediumScreen = width >= 600 && width < 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Managers'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            onPressed: () => _openCreate(),
            icon: const Icon(Icons.add),
            tooltip: 'Add Manager',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeBookingManagers),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search by name, phone, region, city...',
                border: const OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 12 : 16,
                  vertical: isSmallScreen ? 12 : 16,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? const Center(child: Text('No managers found'))
                : LayoutBuilder(
              builder: (context, constraints) {
                if (isMediumScreen || (!isSmallScreen && width < 1200)) {
                  // Tablet/Medium screen: Grid layout
                  return GridView.builder(
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: isMediumScreen ? 1.5 : 1.8,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final BookingManager manager = filtered[index];
                      return _buildManagerCard(manager, isSmallScreen);
                    },
                  );
                } else if (width >= 1200) {
                  // Large screen: Enhanced grid
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1.6,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final BookingManager manager = filtered[index];
                      return _buildManagerCard(manager, false);
                    },
                  );
                } else {
                  // Small screen: List view
                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                        isSmallScreen ? 8 : 12,
                        0,
                        isSmallScreen ? 8 : 12,
                        isSmallScreen ? 8 : 12
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        SizedBox(height: isSmallScreen ? 6 : 8),
                    itemBuilder: (BuildContext context, int index) {
                      final BookingManager manager = filtered[index];
                      return _buildManagerListItem(manager, isSmallScreen);
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreate(),
        icon: const Icon(Icons.add),
        label: const Text('Add Booking Manager'),
      ),
    );
  }

  Widget _buildManagerListItem(BookingManager manager, bool isSmallScreen) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: _buildManagerAvatar(
          manager,
          radius: isSmallScreen ? 18 : 20,
          textSize: isSmallScreen ? 12 : 14,
        ),
        title: Text(
          manager.name,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              manager.email,
              style: TextStyle(fontSize: isSmallScreen ? 11 : 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${manager.city} • ${manager.region}',
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 13,
                color: Colors.grey.shade600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        isThreeLine: true,
        trailing: Wrap(
          spacing: isSmallScreen ? 0 : 4,
          children: <Widget>[
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        AdminBookingManagerDetailsScreen(manager: manager),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_outlined),
              iconSize: isSmallScreen ? 18 : 24,
              tooltip: 'View',
              padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
              constraints: const BoxConstraints(),
            ),
            IconButton(
              onPressed: () => _openCreate(manager),
              icon: const Icon(Icons.edit_outlined),
              iconSize: isSmallScreen ? 18 : 24,
              tooltip: 'Edit',
              padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
              constraints: const BoxConstraints(),
            ),
            IconButton(
              onPressed: () => _deleteManager(manager),
              icon: const Icon(Icons.delete_outline),
              iconSize: isSmallScreen ? 18 : 24,
              tooltip: 'Delete',
              padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        dense: isSmallScreen,
      ),
    );
  }

  Widget _buildManagerCard(BookingManager manager, bool isSmallScreen) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  AdminBookingManagerDetailsScreen(manager: manager),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildManagerAvatar(
                    manager,
                    radius: isSmallScreen ? 16 : 20,
                    textSize: isSmallScreen ? 11 : 13,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          manager.name,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13 : 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          manager.email,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 10 : 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: isSmallScreen ? 12 : 14,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${manager.city} • ${manager.region}',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 10 : 12,
                          color: Colors.grey.shade700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () => _openCreate(manager),
                    icon: const Icon(Icons.edit_outlined),
                    iconSize: isSmallScreen ? 16 : 18,
                    tooltip: 'Edit',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  IconButton(
                    onPressed: () => _deleteManager(manager),
                    icon: const Icon(Icons.delete_outline),
                    iconSize: isSmallScreen ? 16 : 18,
                    tooltip: 'Delete',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManagerAvatar(
    BookingManager manager, {
    required double radius,
    required double textSize,
  }) {
    final String imageUrl = manager.profileImageUrl.trim();

    return CircleAvatar(
      radius: radius,
      foregroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
      child: Text(
        _initials(manager.name),
        style: TextStyle(fontSize: textSize),
      ),
    );
  }

  String _initials(String value) {
    final List<String> parts = value
        .split(' ')
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return 'BM';
    }

    final String first = parts.first[0];
    final String second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }
}