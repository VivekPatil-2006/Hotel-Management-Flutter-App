import 'package:collection/collection.dart';

class SalesExecutiveAgentContact {
  const SalesExecutiveAgentContact({
    required this.contactPerson,
    required this.contactNumber,
    required this.designation,
    required this.email,
    required this.isPrimary,
  });

  final String contactPerson;
  final String contactNumber;
  final String designation;
  final String email;
  final bool isPrimary;

  factory SalesExecutiveAgentContact.fromJson(Map<String, dynamic> json) {
    return SalesExecutiveAgentContact(
      contactPerson: _readString(json['contact_person']) ??
          _readString(json['name']) ??
          '',
      contactNumber: _readString(json['contact_number']) ??
          _readString(json['phone']) ??
          '',
      designation: _readString(json['designation']) ?? '',
      email: _readString(json['email']) ?? '',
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
    final String stringValue = value?.toString().toLowerCase() ?? '';
    return stringValue == 'true' || stringValue == '1' || stringValue == 'yes';
  }
}

class SalesExecutiveAgent {
  const SalesExecutiveAgent({
    required this.id,
    required this.agency,
    required this.agentName,
    required this.contactPerson,
    required this.city,
    required this.phone,
    required this.profileImageUrl,
    required this.contacts,
  });

  final String id;
  final String agency;
  final String agentName;
  final String contactPerson;
  final String city;
  final String phone;
  final String profileImageUrl;
  final List<SalesExecutiveAgentContact> contacts;

  String get displayName {
    if (agency.isNotEmpty) {
      return agency;
    }
    if (agentName.isNotEmpty) {
      return agentName;
    }
    return 'Agent $id';
  }

  String get initials {
    final String fallback = displayName.trim();
    if (fallback.isEmpty) {
      return 'AG';
    }
    final List<String> parts = fallback.split(RegExp(r'\s+')).where((String p) => p.isNotEmpty).toList();
    if (parts.isEmpty) {
      return fallback.substring(0, 1).toUpperCase();
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  SalesExecutiveAgentContact? get primaryContact {
    return contacts.firstWhereOrNull((SalesExecutiveAgentContact c) => c.isPrimary);
  }

  factory SalesExecutiveAgent.fromJson(Map<String, dynamic> json) {
    final List<dynamic> contactsJson = (json['contacts'] as List<dynamic>?) ?? <dynamic>[];
    final List<SalesExecutiveAgentContact> contacts = contactsJson
        .whereType<Map<String, dynamic>>()
        .map(SalesExecutiveAgentContact.fromJson)
        .toList();

    return SalesExecutiveAgent(
      id: '${json['id'] ?? ''}',
      agency: _readString(json['agency']) ?? _readString(json['agency_name']) ?? '',
      agentName: _readString(json['agent_name']) ?? '',
      contactPerson: _readString(json['contact_person']) ??
          contacts.firstWhereOrNull((SalesExecutiveAgentContact c) => c.isPrimary)?.contactPerson ??
          '',
      city: _readString(json['city']) ?? '',
      phone: _readString(json['phone']) ?? _readString(json['contact_number']) ?? '',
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
}
