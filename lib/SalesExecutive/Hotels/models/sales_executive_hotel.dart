import 'package:collection/collection.dart';

class SalesExecutiveHotelContact {
  const SalesExecutiveHotelContact({
    required this.contactPerson,
    required this.contactNumber,
    required this.email,
    required this.designation,
    required this.isPrimary,
  });

  final String contactPerson;
  final String contactNumber;
  final String email;
  final String designation;
  final bool isPrimary;

  factory SalesExecutiveHotelContact.fromJson(Map<String, dynamic> json) {
    return SalesExecutiveHotelContact(
      contactPerson: _readString(json['contact_person']) ??
          _readString(json['name']) ??
          '',
      contactNumber: _readString(json['contact_number']) ??
          _readString(json['phone']) ??
          '',
      email: _readString(json['email']) ?? '',
      designation: _readString(json['designation']) ?? '',
      isPrimary: _readBool(json['is_primary']),
    );
  }

  static String? _readString(dynamic value) {
    final String parsed = value?.toString().trim() ?? '';
    return parsed.isEmpty ? null : parsed;
  }

  static bool _readBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    final String normalized = value?.toString().toLowerCase() ?? '';
    return normalized == 'true' || normalized == '1' || normalized == 'yes';
  }
}

class SalesExecutiveHotel {
  const SalesExecutiveHotel({
    required this.id,
    required this.name,
    required this.city,
    required this.rating,
    required this.contactPerson,
    required this.phone,
    required this.email,
    required this.profileImageUrl,
    required this.contacts,
  });

  final String id;
  final String name;
  final String city;
  final int rating;
  final String contactPerson;
  final String phone;
  final String email;
  final String profileImageUrl;
  final List<SalesExecutiveHotelContact> contacts;

  String get displayName => name.isEmpty ? 'Hotel $id' : name;

  String get initials {
    final String source = displayName.trim();
    if (source.isEmpty) {
      return 'H';
    }
    final List<String> parts =
        source.split(RegExp(r'\s+')).where((String part) => part.isNotEmpty).toList();
    if (parts.isEmpty) {
      return source.substring(0, 1).toUpperCase();
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  SalesExecutiveHotelContact? get primaryContact {
    return contacts.firstWhereOrNull((SalesExecutiveHotelContact c) => c.isPrimary);
  }

  factory SalesExecutiveHotel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> contactsJson = (json['contacts'] as List<dynamic>?) ?? <dynamic>[];
    final List<SalesExecutiveHotelContact> contacts = contactsJson
        .whereType<Map<String, dynamic>>()
        .map(SalesExecutiveHotelContact.fromJson)
        .toList();

    return SalesExecutiveHotel(
      id: '${json['id'] ?? ''}',
      name: _readString(json['name']) ?? _readString(json['hotel_name']) ?? '',
      city: _readString(json['city']) ?? '',
      rating: _readInt(json['rating']) ??
          _readInt(json['hotel_rating']) ??
          0,
      contactPerson: _readString(json['contact_person']) ??
          contacts.firstWhereOrNull((SalesExecutiveHotelContact c) => c.isPrimary)?.contactPerson ??
          '',
      phone: _readString(json['phone']) ??
          _readString(json['contact_number']) ??
          contacts.firstWhereOrNull((SalesExecutiveHotelContact c) => c.isPrimary)?.contactNumber ??
          '',
      email: _readString(json['email']) ??
          contacts.firstWhereOrNull((SalesExecutiveHotelContact c) => c.isPrimary)?.email ??
          '',
      profileImageUrl: _readString(json['profile_image']) ??
          _readString(json['profileImage']) ??
          '',
      contacts: contacts,
    );
  }

  static String? _readString(dynamic value) {
    final String parsed = value?.toString().trim() ?? '';
    return parsed.isEmpty ? null : parsed;
  }

  static int? _readInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }
}
