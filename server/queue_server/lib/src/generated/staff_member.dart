/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod/serverpod.dart' as _i1;

abstract class StaffMember
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StaffMember._({
    required this.phone,
    this.name,
    required this.role,
    this.branchId,
    required this.isPending,
    required this.canManageBeds,
  });

  factory StaffMember({
    required String phone,
    String? name,
    required String role,
    int? branchId,
    required bool isPending,
    required bool canManageBeds,
  }) = _StaffMemberImpl;

  factory StaffMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return StaffMember(
      phone: jsonSerialization['phone'] as String,
      name: jsonSerialization['name'] as String?,
      role: jsonSerialization['role'] as String,
      branchId: jsonSerialization['branchId'] as int?,
      isPending: _i1.BoolJsonExtension.fromJson(jsonSerialization['isPending']),
      canManageBeds: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['canManageBeds'],
      ),
    );
  }

  String phone;

  String? name;

  String role;

  int? branchId;

  bool isPending;

  bool canManageBeds;

  /// Returns a shallow copy of this [StaffMember]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StaffMember copyWith({
    String? phone,
    String? name,
    String? role,
    int? branchId,
    bool? isPending,
    bool? canManageBeds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StaffMember',
      'phone': phone,
      if (name != null) 'name': name,
      'role': role,
      if (branchId != null) 'branchId': branchId,
      'isPending': isPending,
      'canManageBeds': canManageBeds,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StaffMember',
      'phone': phone,
      if (name != null) 'name': name,
      'role': role,
      if (branchId != null) 'branchId': branchId,
      'isPending': isPending,
      'canManageBeds': canManageBeds,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StaffMemberImpl extends StaffMember {
  _StaffMemberImpl({
    required String phone,
    String? name,
    required String role,
    int? branchId,
    required bool isPending,
    required bool canManageBeds,
  }) : super._(
         phone: phone,
         name: name,
         role: role,
         branchId: branchId,
         isPending: isPending,
         canManageBeds: canManageBeds,
       );

  /// Returns a shallow copy of this [StaffMember]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StaffMember copyWith({
    String? phone,
    Object? name = _Undefined,
    String? role,
    Object? branchId = _Undefined,
    bool? isPending,
    bool? canManageBeds,
  }) {
    return StaffMember(
      phone: phone ?? this.phone,
      name: name is String? ? name : this.name,
      role: role ?? this.role,
      branchId: branchId is int? ? branchId : this.branchId,
      isPending: isPending ?? this.isPending,
      canManageBeds: canManageBeds ?? this.canManageBeds,
    );
  }
}
