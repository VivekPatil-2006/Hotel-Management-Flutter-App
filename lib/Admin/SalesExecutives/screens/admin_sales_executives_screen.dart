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
        title: Text(
          'Sales Executives',
          style: TextStyle(
            fontSize: isSmallScreen ? 18 : 20,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          if (!isSmallScreen) // Hide add button in app bar on small screens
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
                hintText: 'Search executives...',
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
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: isSmallScreen ? 48 : 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No sales executives found',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 16 : 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try adjusting your search or add a new executive',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : 14,
                      color: Colors.grey.shade500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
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
                  // Desktop: 3-column grid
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
                  // Mobile: List view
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
        label: Text(isSmallScreen ? 'Add' : 'Add Executive'),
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
        leading: CircleAvatar(
          radius: isSmallScreen ? 18 : 20,
          backgroundColor: Colors.blue.shade100,
          child: Text(
            _initials(executive.name),
            style: TextStyle(
              fontSize: isSmallScreen ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade800,
            ),
          ),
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
            _buildActionButton(
              icon: Icons.visibility_outlined,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        AdminSalesExecutiveDetailsScreen(executive: executive),
                  ),
                );
              },
              tooltip: 'View',
              isSmallScreen: isSmallScreen,
            ),
            _buildActionButton(
              icon: Icons.edit_outlined,
              onPressed: () => _openCreate(executive),
              tooltip: 'Edit',
              isSmallScreen: isSmallScreen,
            ),
            _buildActionButton(
              icon: Icons.delete_outline,
              onPressed: () => _deleteExecutive(executive),
              tooltip: 'Delete',
              isSmallScreen: isSmallScreen,
              isDestructive: true,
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
              // Header with avatar and name
              Row(
                children: [
                  CircleAvatar(
                    radius: isSmallScreen ? 16 : 20,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      _initials(executive.name),
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade800,
                      ),
                    ),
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

              // Location chip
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

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildCardActionButton(
                    icon: Icons.edit_outlined,
                    onPressed: () => _openCreate(executive),
                    tooltip: 'Edit',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildCardActionButton(
                    icon: Icons.delete_outline,
                    onPressed: () => _deleteExecutive(executive),
                    tooltip: 'Delete',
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

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    required bool isSmallScreen,
    bool isDestructive = false,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: isSmallScreen ? 18 : 20,
      color: isDestructive ? Colors.red : Colors.grey.shade700,
      tooltip: tooltip,
      padding: EdgeInsets.all(isSmallScreen ? 4 : 6),
      constraints: const BoxConstraints(),
      splashRadius: isSmallScreen ? 20 : 24,
    );
  }

  Widget _buildCardActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: 16),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: 32,
          minHeight: 32,
        ),
        splashRadius: 20,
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