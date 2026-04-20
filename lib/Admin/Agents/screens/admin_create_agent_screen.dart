import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hotel_management_system/Admin/Agents/screens/admin_agents_screen.dart';
import 'package:hotel_management_system/Admin/Agents/services/services.dart';

class AdminCreateAgentScreen extends StatefulWidget {
  const AdminCreateAgentScreen({
    super.key,
    this.editingAgent,
  });

  final AgentItem? editingAgent;

  @override
  State<AdminCreateAgentScreen> createState() => _AdminCreateAgentScreenState();
}

class _AdminCreateAgentScreenState extends State<AdminCreateAgentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AgentsService _service = const AgentsService();

  late final TextEditingController _agencyController;
  late final TextEditingController _contactPersonController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;
  late final TextEditingController _regionController;
  late final TextEditingController _streetController;
  late final TextEditingController _designationController;
  late final TextEditingController _emailController;
  final ImagePicker _imagePicker = ImagePicker();

  bool _isSaving = false;
  bool _removeExistingImage = false;
  XFile? _selectedProfileImage;

  bool get _isEditing => widget.editingAgent != null;

  @override
  void initState() {
    super.initState();
    final AgentItem? agent = widget.editingAgent;

    _agencyController = TextEditingController(text: agent?.agency ?? '');
    _contactPersonController =
        TextEditingController(text: agent?.contactPerson ?? '');
    _phoneController = TextEditingController(text: agent?.phone ?? '');
    _cityController = TextEditingController(text: agent?.city ?? '');
    _regionController = TextEditingController(text: agent?.region ?? '');
    _streetController = TextEditingController(text: agent?.street ?? '');
    _designationController =
        TextEditingController(text: agent?.designation ?? '');
    _emailController = TextEditingController(text: agent?.email ?? '');
  }

  String get _existingImageUrl => widget.editingAgent?.profileImageUrl ?? '';

  @override
  void dispose() {
    _agencyController.dispose();
    _contactPersonController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _streetController.dispose();
    _designationController.dispose();
    _emailController.dispose();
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

    setState(() {
      _isSaving = true;
    });

    final AgentPayload payload = AgentPayload(
      agency: _agencyController.text.trim(),
      contactPerson: _contactPersonController.text.trim(),
      phone: _phoneController.text.trim(),
      city: _cityController.text.trim(),
      region: _regionController.text.trim(),
      street: _streetController.text.trim(),
      designation: _designationController.text.trim(),
      email: _emailController.text.trim(),
      profileImage: _removeExistingImage ? '' : _existingImageUrl.trim(),
    );

    try {
      if (_isEditing) {
        await _service.updateAgent(
          widget.editingAgent!.id,
          payload,
          profileImageFilePath: _selectedProfileImage?.path,
        );
      } else {
        await _service.createAgent(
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
            _isEditing ? 'Agent updated successfully' : 'Agent added successfully',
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
                builder: (_) => const AdminAgentsScreen(),
              ),
            );
          },
        ),
        title: Text(_isEditing ? 'Edit Agent' : 'Add Agent'),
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
                    radius: 48,
                    foregroundImage: _selectedProfileImage != null
                        ? FileImage(File(_selectedProfileImage!.path))
                        : (_removeExistingImage || _existingImageUrl.trim().isEmpty)
                            ? null
                            : NetworkImage(_existingImageUrl.trim()),
                    child: (_selectedProfileImage == null &&
                            (_removeExistingImage || _existingImageUrl.trim().isEmpty))
                        ? const Icon(Icons.apartment, size: 38)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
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
                      if (_selectedProfileImage != null ||
                          (!_removeExistingImage && _existingImageUrl.trim().isNotEmpty))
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
            const SizedBox(height: 16),
            TextFormField(
              controller: _agencyController,
              decoration: const InputDecoration(
                labelText: 'Agency Name *',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Agency name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _contactPersonController,
                    decoration: const InputDecoration(
                      labelText: 'Contact Person *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Contact person is required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _designationController,
                    decoration: const InputDecoration(
                      labelText: 'Designation',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
