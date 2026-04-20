import 'dart:convert';

import 'package:hotel_management_system/api_service.dart';

enum UserAccountRole { admin, bookingManager, salesManager, salesExecutive }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.designation,
    required this.region,
    required this.city,
    required this.street,
    required this.status,
    required this.profileImage,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String designation;
  final String region;
  final String city;
  final String street;
  final String status;
  final String profileImage;
  final UserAccountRole role;

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? designation,
    String? region,
    String? city,
    String? street,
    String? status,
    String? profileImage,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      designation: designation ?? this.designation,
      region: region ?? this.region,
      city: city ?? this.city,
      street: street ?? this.street,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
      role: role,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json, UserAccountRole role) {
    String _string(dynamic value) => (value ?? '').toString().trim();

    return UserProfile(
      id: _string(json['id']),
      name: _string(json['name']).isNotEmpty
          ? _string(json['name'])
          : _string(json['full_name']),
      email: _string(json['email']),
      phone: _string(json['phone']),
      designation: _string(json['designation']),
      region: _string(json['region']),
      city: _string(json['city']),
      street: _string(json['street']),
      status: _string(json['status']).isNotEmpty
          ? _string(json['status'])
          : 'Active',
      profileImage: _string(json['profile_image'].toString().isNotEmpty
          ? json['profile_image']
          : json['profileImage']),
      role: role,
    );
  }
}

class ProfileUpdatePayload {
  const ProfileUpdatePayload({
    required this.name,
    required this.email,
    required this.phone,
    required this.designation,
    required this.region,
    required this.city,
    required this.street,
    required this.status,
    required this.profileImage,
  });

  final String name;
  final String email;
  final String phone;
  final String designation;
  final String region;
  final String city;
  final String street;
  final String status;
  final String profileImage;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'designation': designation,
      'region': region,
      'city': city,
      'street': street,
      'status': status,
      'profile_image': profileImage,
    };
  }

  Map<String, String> toMultipartFields() {
    return <String, String>{
      'name': name,
      'email': email,
      'phone': phone,
      'designation': designation,
      'region': region,
      'city': city,
      'street': street,
      'status': status,
      'profile_image': profileImage,
    };
  }
}

class ProfileService {
  const ProfileService();

  Future<UserProfile> fetchProfile(UserAccountRole role) async {
    final dynamic response = await ApiService.get('/api/auth/profile');
    final Map<String, dynamic> body = _asMap(response);
    final Map<String, dynamic> data = _asMap(body['data']);

    return UserProfile.fromJson(data, role);
  }

  Future<UserProfile> updateProfile(
    UserProfile profile,
    ProfileUpdatePayload payload, {
    String? imagePath,
  }) async {
    final String path = _updatePath(profile.role, profile.id);

    if (imagePath != null && imagePath.trim().isNotEmpty) {
      await ApiService.putMultipart(
        path,
        fields: payload.toMultipartFields(),
        fileFieldName: 'profileImage',
        filePath: imagePath,
      );
    } else {
      await ApiService.put(path, payload.toJson());
    }

    // Fetch fresh profile to reflect any server-side formatting
    return fetchProfile(profile.role);
  }

  String _updatePath(UserAccountRole role, String id) {
    switch (role) {
      case UserAccountRole.admin:
        return '/api/admin/$id';
      case UserAccountRole.bookingManager:
        return '/api/booking-managers/$id';
      case UserAccountRole.salesManager:
        return '/api/sales-managers/$id';
      case UserAccountRole.salesExecutive:
        return '/api/sales-executives/$id';
    }
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    if (source is String && source.trim().isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(source);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (_) {
        return <String, dynamic>{};
      }
    }

    return <String, dynamic>{};
  }
}
