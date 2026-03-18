import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/SalesExecutives/screens/admin_sales_executives_screen.dart';
import 'package:hotel_management_system/Admin/SalesExecutives/services/services.dart';

class AdminCreateSalesExecutiveScreen extends StatefulWidget {
  const AdminCreateSalesExecutiveScreen({
    super.key,
    this.editingExecutive,
  });

  final SalesExecutive? editingExecutive;

  @override
  State<AdminCreateSalesExecutiveScreen> createState() =>
      _AdminCreateSalesExecutiveScreenState();
}

class _AdminCreateSalesExecutiveScreenState
    extends State<AdminCreateSalesExecutiveScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final SalesExecutivesService _service = const SalesExecutivesService();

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

  bool get _isEditing => widget.editingExecutive != null;

  @override
  void initState() {
    super.initState();
    final SalesExecutive? executive = widget.editingExecutive;

    _nameController = TextEditingController(text: executive?.name ?? '');
    _emailController = TextEditingController(text: executive?.email ?? '');
    _phoneController = TextEditingController(text: executive?.phone ?? '');
    _designationController =
        TextEditingController(text: executive?.designation ?? '');
    _regionController = TextEditingController(text: executive?.region ?? '');
    _cityController = TextEditingController(text: executive?.city ?? '');
    _streetController = TextEditingController(text: executive?.street ?? '');
    _status = executive?.status ?? 'Active';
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
        const SnackBar(content: Text('Password is required for new executive')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final SalesExecutivePayload payload = SalesExecutivePayload(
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
        await _service.updateExecutive(widget.editingExecutive!.id, payload);
      } else {
        await _service.createExecutive(payload);
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Sales executive updated successfully'
                : 'Sales executive added successfully',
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
                builder: (_) => const AdminSalesExecutivesScreen(),
              ),
            );
          },
        ),
        title: Text(_isEditing ? 'Edit Sales Executive' : 'Add Sales Executive'),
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
