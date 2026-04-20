import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Agents/screens/admin_agent_details_screen.dart';
import 'package:hotel_management_system/Admin/Agents/screens/admin_create_agent_screen.dart';
import 'package:hotel_management_system/Admin/Agents/services/services.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';

class AdminAgentsScreen extends StatefulWidget {
  const AdminAgentsScreen({super.key});

  @override
  State<AdminAgentsScreen> createState() => _AdminAgentsScreenState();
}

class _AdminAgentsScreenState extends State<AdminAgentsScreen> {
  final AgentsService _service = const AgentsService();
  final TextEditingController _searchController = TextEditingController();

  List<AgentItem> _agents = <AgentItem>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAgents() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final List<AgentItem> data = await _service.fetchAgents();
      if (!mounted) {
        return;
      }

      setState(() {
        _agents = data;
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

  Future<void> _openCreate([AgentItem? editingAgent]) async {
    final bool? refresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminCreateAgentScreen(editingAgent: editingAgent),
      ),
    );

    if (refresh == true) {
      await _loadAgents();
    }
  }

  Future<void> _deleteAgent(AgentItem agent) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Agent'),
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
      await _service.deleteAgent(agent.id);
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agent removed')),
      );
      await _loadAgents();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<AgentItem> get _filtered {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _agents;
    }

    return _agents.where((AgentItem item) {
      return item.agency.toLowerCase().contains(query) ||
          item.city.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<AgentItem> filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agents'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            onPressed: () => _openCreate(),
            icon: const Icon(Icons.add),
            tooltip: 'Add Agent',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routeAgents),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search agents...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No agents found'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: filtered.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final AgentItem item = filtered[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primaryContainer,
                                foregroundImage: item.profileImageUrl.trim().isNotEmpty
                                    ? NetworkImage(item.profileImageUrl.trim())
                                    : null,
                                child: item.profileImageUrl.trim().isNotEmpty
                                    ? null
                                    : Text(
                                        _initials(item.agency),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                              ),
                              title: Text(item.agency),
                              subtitle: Text(
                                '${item.contactPerson}\n${item.phone} • ${item.city}',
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
                                              AdminAgentDetailsScreen(agent: item),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.visibility_outlined),
                                    tooltip: 'View',
                                  ),
                                  IconButton(
                                    onPressed: () => _openCreate(item),
                                    icon: const Icon(Icons.edit_outlined),
                                    tooltip: 'Edit',
                                  ),
                                  IconButton(
                                    onPressed: () => _deleteAgent(item),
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
        label: const Text('Add Agent'),
      ),
    );
  }

  String _initials(String text) {
    final List<String> parts = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .toList();

    if (parts.isEmpty) {
      return 'AG';
    }

    return parts.map((String part) => part[0].toUpperCase()).join();
  }
}
