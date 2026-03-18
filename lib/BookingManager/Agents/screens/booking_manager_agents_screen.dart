import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';

import 'booking_manager_add_agent_part.dart';
import 'booking_manager_agents_listing_part.dart';
import 'booking_manager_edit_agent_part.dart';
import '../services/booking_manager_agents_service.dart';

class BookingManagerAgentsScreen extends StatefulWidget {
  const BookingManagerAgentsScreen({super.key});

  @override
  State<BookingManagerAgentsScreen> createState() =>
      _BookingManagerAgentsScreenState();
}

class _BookingManagerAgentsScreenState extends State<BookingManagerAgentsScreen> {
  final BookingManagerAgentsService _service =
      const BookingManagerAgentsService();

  bool _loading = true;
  bool _saving = false;
  List<BookingManagerAgent> _agents = <BookingManagerAgent>[];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadAgents();
  }

  Future<void> _loadAgents() async {
    setState(() => _loading = true);

    try {
      final List<BookingManagerAgent> result = await _service.getAgents();
      if (!mounted) return;

      setState(() => _agents = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<BookingManagerAgent> get _filteredAgents {
    final String query = _search.trim().toLowerCase();
    if (query.isEmpty) {
      return _agents;
    }

    return _agents.where((BookingManagerAgent item) {
      return item.agency.toLowerCase().contains(query) ||
          item.city.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _openAddAgentForm() async {
    final BookingManagerAgentPayload? payload =
        await showBookingManagerAddAgentDialog(context);

    if (payload == null) {
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.createAgent(payload);

      if (!mounted) return;
      await _loadAgents();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agent created successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openEditAgentForm(BookingManagerAgent editingAgent) async {
    final BookingManagerAgentPayload? payload =
        await showBookingManagerEditAgentDialog(context, editingAgent);

    if (payload == null) {
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.updateAgent(id: editingAgent.id, payload: payload);

      if (!mounted) return;
      await _loadAgents();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agent updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteAgent(BookingManagerAgent agent) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Agent'),
          content: Text('Delete "${agent.agency}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.deleteAgent(agent.id);
      if (!mounted) return;
      await _loadAgents();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agent deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agents'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routeAgents,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAgents,
              child: BookingManagerAgentsListingPart(
                agents: _filteredAgents,
                saving: _saving,
                onSearchChanged: (String value) {
                  setState(() => _search = value);
                },
                onAddAgent: _openAddAgentForm,
                onEditAgent: _openEditAgentForm,
                onDeleteAgent: _deleteAgent,
              ),
            ),
    );
  }
}
