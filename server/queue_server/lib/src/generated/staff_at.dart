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

/// One business a person works at. role: business_admin | staff.
abstract class StaffAt
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StaffAt._({
    required this.businessId,
    required this.role,
    this.branchId,
    required this.canManageBeds,
  });

  factory StaffAt({
    required int businessId,
    required String role,
    int? branchId,
    required bool canManageBeds,
  }) = _StaffAtImpl;

  factory StaffAt.fromJson(Map<String, dynamic> jsonSerialization) {
    return StaffAt(
      businessId: jsonSerialization['businessId'] as int,
      role: jsonSerialization['role'] as String,
      branchId: jsonSerialization['branchId'] as int?,
      canManageBeds: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['canManageBeds'],
      ),
    );
  }

  int businessId;

  String role;

  int? branchId;

  bool canManageBeds;

  /// Returns a shallow copy of this [StaffAt]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StaffAt copyWith({
    int? businessId,
    String? role,
    int? branchId,
    bool? canManageBeds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StaffAt',
      'businessId': businessId,
      'role': role,
      if (branchId != null) 'branchId': branchId,
      'canManageBeds': canManageBeds,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StaffAt',
      'businessId': businessId,
      'role': role,
      if (branchId != null) 'branchId': branchId,
      'canManageBeds': canManageBeds,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StaffAtImpl extends StaffAt {
  _StaffAtImpl({
    required int businessId,
    required String role,
    int? branchId,
    required bool canManageBeds,
  }) : super._(
         businessId: businessId,
         role: role,
         branchId: branchId,
         canManageBeds: canManageBeds,
       );

  /// Returns a shallow copy of this [StaffAt]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StaffAt copyWith({
    int? businessId,
    String? role,
    Object? branchId = _Undefined,
    bool? canManageBeds,
  }) {
    return StaffAt(
      businessId: businessId ?? this.businessId,
      role: role ?? this.role,
      branchId: branchId is int? ? branchId : this.branchId,
      canManageBeds: canManageBeds ?? this.canManageBeds,
    );
  }
}
