import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'profile_service.dart';

class AccountDetailsView extends StatefulWidget {
  const AccountDetailsView({
    super.key,
    required this.role,
    required this.roleLabel,
    this.subtitle,
    this.accentColor,
  });

  final UserAccountRole role;
  final String roleLabel;
  final String? subtitle;
  final Color? accentColor;

  @override
  State<AccountDetailsView> createState() => _AccountDetailsViewState();
}

class _AccountDetailsViewState extends State<AccountDetailsView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ProfileService _service = const ProfileService();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String _status = 'Active';
  String _profileImageUrl = '';
  XFile? _selectedImage;
  bool _removeExisting = false;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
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
    super.dispose();
  }

  Color get _accent => widget.accentColor ?? Theme.of(context).colorScheme.primary;

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final UserProfile profile = await _service.fetchProfile(widget.role);
      _profile = profile;
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _phoneController.text = profile.phone;
      _designationController.text = profile.designation;
      _regionController.text = profile.region;
      _cityController.text = profile.city;
      _streetController.text = profile.street;
      _status = profile.status.isEmpty ? 'Active' : profile.status;
      _profileImageUrl = profile.profileImage;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 82,
    );

    if (picked == null) return;

    final int fileSize = await picked.length();
    if (fileSize > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image must be under 5MB')),
        );
      }
      return;
    }

    setState(() {
      _selectedImage = picked;
      _removeExisting = false;
    });
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _removeExisting = true;
    });
  }

  Future<void> _save() async {
    final UserProfile? current = _profile;
    if (current == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final ProfileUpdatePayload payload = ProfileUpdatePayload(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      designation: _designationController.text.trim(),
      region: _regionController.text.trim(),
      city: _cityController.text.trim(),
      street: _streetController.text.trim(),
      status: _status,
      profileImage: _removeExisting ? '' : _profileImageUrl,
    );

    try {
      final UserProfile updated = await _service.updateProfile(
        current,
        payload,
        imagePath: _selectedImage?.path,
      );

      if (!mounted) return;

      setState(() {
        _profile = updated;
        _profileImageUrl = updated.profileImage;
        _selectedImage = null;
        _removeExisting = false;
        _status = updated.status.isEmpty ? 'Active' : updated.status;
        _nameController.text = updated.name;
        _emailController.text = updated.email;
        _phoneController.text = updated.phone;
        _designationController.text = updated.designation;
        _regionController.text = updated.region;
        _cityController.text = updated.city;
        _streetController.text = updated.street;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account updated successfully')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final String initials = _initials(_nameController.text.isNotEmpty
        ? _nameController.text
        : widget.roleLabel);

    final ImageProvider? avatarImage = _selectedImage != null
        ? FileImage(File(_selectedImage!.path))
        : (_removeExisting || _profileImageUrl.isEmpty
            ? null
            : NetworkImage(_profileImageUrl));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _headerCard(initials, avatarImage),
                const SizedBox(height: 16),
                _infoChips(),
                const SizedBox(height: 12),
                _formCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerCard(String initials, ImageProvider? avatarImage) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[_accent, _accent.withOpacity(0.65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _accent.withOpacity(0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 46,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 42,
              foregroundImage: avatarImage,
              backgroundColor: Colors.grey.shade200,
              child: avatarImage == null
                  ? Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  widget.roleLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if ((widget.subtitle ?? '').isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: _saving ? null : _pickImage,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _accent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      icon: const Icon(Icons.photo_camera_back_outlined),
                      label: Text(_selectedImage == null && !_removeExisting && _profileImageUrl.isNotEmpty
                          ? 'Change photo'
                          : 'Add photo'),
                    ),
                    if ((_selectedImage != null || (_profileImageUrl.isNotEmpty && !_removeExisting)))
                      OutlinedButton.icon(
                        onPressed: _saving ? null : _removeImage,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withOpacity(0.7)),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Remove'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        _chip(icon: Icons.verified_user, label: 'Status: $_status'),
        _chip(icon: Icons.phone, label: _phoneController.text.isNotEmpty ? _phoneController.text : 'Phone not set'),
        _chip(icon: Icons.email, label: _emailController.text),
      ],
    );
  }

  Widget _chip({required IconData icon, required String label}) {
    return Chip(
      avatar: Icon(icon, size: 18, color: _accent),
      label: Text(label),
      backgroundColor: _accent.withOpacity(0.08),
      side: BorderSide(color: _accent.withOpacity(0.18)),
    );
  }

  Widget _formCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Account details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _accent,
                ),
              ),
              const SizedBox(height: 14),
              _buildTextField(_nameController, 'Full name', Icons.badge_outlined),
              _buildTextField(
                _emailController,
                'Email address',
                Icons.alternate_email,
                keyboardType: TextInputType.emailAddress,
                validator: (String? value) {
                  final String input = (value ?? '').trim();
                  if (input.isEmpty) return 'Email is required';
                  if (!input.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              _buildTextField(
                _phoneController,
                'Phone number',
                Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (String? value) {
                  final String input = (value ?? '').trim();
                  if (input.isEmpty) return 'Phone is required';
                  if (input.length < 6) return 'Enter a valid phone';
                  return null;
                },
              ),
              _buildTextField(_designationController, 'Designation', Icons.work_outline),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _buildTextField(_regionController, 'Region', Icons.map_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(_cityController, 'City', Icons.location_city_outlined),
                  ),
                ],
              ),
              _buildTextField(_streetController, 'Street / Address', Icons.home_outlined),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(value: 'Active', child: Text('Active')),
                  DropdownMenuItem<String>(value: 'Inactive', child: Text('Inactive')),
                ],
                onChanged: (String? value) {
                  if (value == null) return;
                  setState(() => _status = value);
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _saving
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Saving...' : 'Save changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _saving ? null : _save,
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _saving ? null : _loadProfile,
                icon: const Icon(Icons.refresh),
                label: const Text('Reload from server'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: validator ?? (String? value) {
          if ((value ?? '').trim().isEmpty) {
            return '$label is required';
          }
          return null;
        },
      ),
    );
  }

  String _initials(String input) {
    final List<String> parts = input.trim().split(RegExp(r'\s+')).where((String p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}
