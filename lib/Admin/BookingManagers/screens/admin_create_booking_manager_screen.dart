import 'package:flutter/material.dart';

import '../services/services.dart';
import 'admin_booking_managers_screen.dart';

class AdminCreateBookingManagerScreen extends StatefulWidget {
  const AdminCreateBookingManagerScreen({
    super.key,
    this.editingManager,
  });

  final BookingManager? editingManager;

  @override
  State<AdminCreateBookingManagerScreen> createState() =>
      _AdminCreateBookingManagerScreenState();
}

class _AdminCreateBookingManagerScreenState
    extends State<AdminCreateBookingManagerScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final BookingManagersService _service = const BookingManagersService();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _designationController;
  late final TextEditingController _regionController;
  late final TextEditingController _cityController;
  late final TextEditingController _streetController;
  final TextEditingController _passwordController = TextEditingController();

  bool _isSaving = false;
  String _status = 'Active';

  bool get _isEditing => widget.editingManager != null;

  @override
  void initState() {
    super.initState();
    final BookingManager? manager = widget.editingManager;

    _nameController = TextEditingController(text: manager?.name ?? '');
    _emailController = TextEditingController(text: manager?.email ?? '');
    _phoneController = TextEditingController(text: manager?.phone ?? '');
    _designationController =
        TextEditingController(text: manager?.designation ?? '');
    _regionController = TextEditingController(text: manager?.region ?? '');
    _cityController = TextEditingController(text: manager?.city ?? '');
    _streetController = TextEditingController(text: manager?.street ?? '');
    _status = manager?.status ?? 'Active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _designationController.dispose();
    _regionController.dispose();
    _cityController.dispose();
    _streetController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_isEditing && _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password is required for new manager')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final BookingManagerPayload payload = BookingManagerPayload(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      region: _regionController.text.trim(),
      city: _cityController.text.trim(),
      street: _streetController.text.trim(),
      designation: _designationController.text.trim(),
      status: _status,
      password: _passwordController.text.trim().isEmpty
          ? null
          : _passwordController.text.trim(),
    );

    try {
      if (_isEditing) {
        await _service.updateManager(widget.editingManager!.id, payload);
      } else {
        await _service.createManager(payload);
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Booking manager updated successfully'
                : 'Booking manager added successfully',
          ),
        ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const AdminBookingManagersScreen(),
              ),
            );
          },
        ),
        title: Text(_isEditing ? 'Edit Booking Manager' : 'Add Booking Manager'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                final String email = (value ?? '').trim();
                if (email.isEmpty) {
                  return 'Email is required';
                }
                if (!email.contains('@')) {
                  return 'Enter valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _designationController,
              decoration: const InputDecoration(
                labelText: 'Designation',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (!_isEditing) ...<Widget>[
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _regionController,
                    decoration: const InputDecoration(
                      labelText: 'Region',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _streetController,
              decoration: const InputDecoration(
                labelText: 'Street',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(
                  value: 'Active',
                  child: Text('Active'),
                ),
                DropdownMenuItem<String>(
                  value: 'Inactive',
                  child: Text('Inactive'),
                ),
              ],
              onChanged: (String? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _status = value;
                });
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: Text(_isSaving ? 'Saving...' : (_isEditing ? 'Update' : 'Create')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
