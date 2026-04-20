import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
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
  final ImagePicker _imagePicker = ImagePicker();

  bool _isSaving = false;
  bool _removeExistingImage = false;
  String _status = 'Active';
  XFile? _selectedProfileImage;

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

  String get _existingImageUrl => widget.editingExecutive?.profileImageUrl ?? '';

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

  Future<void> _pickProfileImage() async {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (picked == null) {
      return;
    }

    final int fileSize = await picked.length();
    if (fileSize > 5 * 1024 * 1024) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image size must be less than 5MB')),
      );
      return;
    }

    setState(() {
      _selectedProfileImage = picked;
      _removeExistingImage = false;
    });
  }

  void _removeProfileImage() {
    setState(() {
      _selectedProfileImage = null;
      if (_existingImageUrl.trim().isNotEmpty) {
        _removeExistingImage = true;
      }
    });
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
      profileImage: _removeExistingImage ? '' : _existingImageUrl.trim(),
      password: _passwordController.text.trim().isEmpty
          ? null
          : _passwordController.text.trim(),
    );

    try {
      if (_isEditing) {
        await _service.updateExecutive(
          widget.editingExecutive!.id,
          payload,
          profileImageFilePath: _selectedProfileImage?.path,
        );
      } else {
        await _service.createExecutive(
          payload,
          profileImageFilePath: _selectedProfileImage?.path,
        );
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
            Center(
              child: Column(
                children: <Widget>[
                  CircleAvatar(
                    radius: 42,
                    foregroundImage: _selectedProfileImage != null
                        ? FileImage(
                            File(_selectedProfileImage!.path),
                          )
                        : (_removeExistingImage || _existingImageUrl.trim().isEmpty)
                        ? null
                        : NetworkImage(_existingImageUrl.trim()),
                    child: (_selectedProfileImage == null &&
                            (_removeExistingImage || _existingImageUrl.trim().isEmpty))
                        ? const Icon(Icons.person, size: 36)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _pickProfileImage,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(
                          _selectedProfileImage != null || _existingImageUrl.trim().isNotEmpty
                              ? 'Change Image'
                              : 'Add Image',
                        ),
                      ),
                      if (_selectedProfileImage != null || _existingImageUrl.trim().isNotEmpty)
                        TextButton.icon(
                          onPressed: _isSaving ? null : _removeProfileImage,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Remove'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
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
                if (!_emailRegex.hasMatch(email)) {
                  return 'Enter valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone *',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                final String phoneDigits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                if (phoneDigits.isEmpty) {
                  return 'Phone is required';
                }
                if (phoneDigits.length != 10) {
                  return 'Phone number must be exactly 10 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _designationController,
              decoration: const InputDecoration(
                labelText: 'Designation *',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Designation is required';
                }
                return null;
              },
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
                      labelText: 'Region *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Region is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'City *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'City is required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _streetController,
              decoration: const InputDecoration(
                labelText: 'Street *',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Street is required';
                }
                return null;
              },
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
