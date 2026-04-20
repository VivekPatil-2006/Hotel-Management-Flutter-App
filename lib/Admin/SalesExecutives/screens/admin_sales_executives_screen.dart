import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';
import 'package:hotel_management_system/Admin/SalesExecutives/screens/admin_create_sales_executive_screen.dart';
import 'package:hotel_management_system/Admin/SalesExecutives/screens/admin_sales_executive_details_screen.dart';
import 'package:hotel_management_system/Admin/SalesExecutives/services/services.dart';

class AdminSalesExecutivesScreen extends StatefulWidget {
  const AdminSalesExecutivesScreen({super.key});

  @override
  State<AdminSalesExecutivesScreen> createState() =>
      _AdminSalesExecutivesScreenState();
}

class _AdminSalesExecutivesScreenState extends State<AdminSalesExecutivesScreen> {
  final SalesExecutivesService _service = const SalesExecutivesService();
  final TextEditingController _searchController = TextEditingController();

  List<SalesExecutive> _executives = <SalesExecutive>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExecutives();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadExecutives() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final List<SalesExecutive> data = await _service.fetchExecutives();
      if (!mounted) {
        return;
      }
      setState(() {
        _executives = data;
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
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openCreate([SalesExecutive? editingExecutive]) async {
    final bool? refresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            AdminCreateSalesExecutiveScreen(editingExecutive: editingExecutive),
      ),
    );

    if (refresh == true) {
      await _loadExecutives();
    }
  }

  Future<void> _deleteExecutive(SalesExecutive executive) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Sales Executive'),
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
      await _service.deleteExecutive(executive.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sales executive removed')),
      );
      await _loadExecutives();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<SalesExecutive> get _filtered {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _executives;
    }

    return _executives.where((SalesExecutive executive) {
      return executive.name.toLowerCase().contains(query) ||
          executive.phone.toLowerCase().contains(query) ||
          executive.region.toLowerCase().contains(query) ||
          executive.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<SalesExecutive> filtered = _filtered;
    final double width = MediaQuery.sizeOf(context).width;
    final bool isSmallScreen = width < 600;
    final bool isMediumScreen = width >= 600 && width < 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Executives'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            onPressed: () => _openCreate(),
            icon: const Icon(Icons.add),
            tooltip: 'Add Executive',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeSalesExecutives),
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
                ? const Center(child: Text('No sales executives found'))
                : LayoutBuilder(
              builder: (context, constraints) {
                if (isMediumScreen) {
                  // Tablet: 2-column grid
                  return GridView.builder(
                    padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final SalesExecutive executive = filtered[index];
                      return _buildExecutiveCard(executive, isSmallScreen);
                    },
                  );
                } else if (width >= 900) {
                  // Desktop: 3-4 column grid
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: width >= 1200 ? 4 : 3,
                      childAspectRatio: 1.4,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final SalesExecutive executive = filtered[index];
                      return _buildExecutiveCard(executive, false);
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
                      final SalesExecutive executive = filtered[index];
                      return _buildExecutiveListItem(executive, isSmallScreen);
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
        label: const Text('Add Sales Executive'),
      ),
    );
  }

  Widget _buildExecutiveListItem(SalesExecutive executive, bool isSmallScreen) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(isSmallScreen ? 8 : 12),
        leading: _buildExecutiveAvatar(
          executive,
          radius: isSmallScreen ? 18 : 20,
          textSize: isSmallScreen ? 12 : 14,
        ),
        title: Text(
          executive.name,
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
              executive.email,
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 13,
                color: Colors.grey.shade600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: isSmallScreen ? 10 : 12,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    '${executive.city} • ${executive.region}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 13,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        AdminSalesExecutiveDetailsScreen(executive: executive),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_outlined),
              iconSize: isSmallScreen ? 18 : 20,
              tooltip: 'View',
              padding: EdgeInsets.all(isSmallScreen ? 4 : 6),
              constraints: const BoxConstraints(),
            ),
            IconButton(
              onPressed: () => _openCreate(executive),
              icon: const Icon(Icons.edit_outlined),
              iconSize: isSmallScreen ? 18 : 20,
              tooltip: 'Edit',
              padding: EdgeInsets.all(isSmallScreen ? 4 : 6),
              constraints: const BoxConstraints(),
            ),
            IconButton(
              onPressed: () => _deleteExecutive(executive),
              icon: const Icon(Icons.delete_outline),
              iconSize: isSmallScreen ? 18 : 20,
              tooltip: 'Delete',
              padding: EdgeInsets.all(isSmallScreen ? 4 : 6),
              constraints: const BoxConstraints(),
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutiveCard(SalesExecutive executive, bool isSmallScreen) {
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
                  AdminSalesExecutiveDetailsScreen(executive: executive),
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
                  _buildExecutiveAvatar(
                    executive,
                    radius: isSmallScreen ? 16 : 20,
                    textSize: isSmallScreen ? 11 : 13,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          executive.name,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 13 : 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          executive.email,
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
                        '${executive.city} • ${executive.region}',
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
                    onPressed: () => _openCreate(executive),
                    icon: const Icon(Icons.edit_outlined),
                    iconSize: isSmallScreen ? 16 : 18,
                    tooltip: 'Edit',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => _deleteExecutive(executive),
                    icon: const Icon(Icons.delete_outline),
                    iconSize: isSmallScreen ? 16 : 18,
                    tooltip: 'Delete',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExecutiveAvatar(
    SalesExecutive executive, {
    required double radius,
    required double textSize,
  }) {
    final String imageUrl = executive.profileImageUrl.trim();

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.blue.shade100,
      foregroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
      child: Text(
        _initials(executive.name),
        style: TextStyle(
          fontSize: textSize,
          fontWeight: FontWeight.w600,
          color: Colors.blue.shade800,
        ),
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
      return 'SE';
    }

    final String first = parts.first[0];
    final String second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }
}