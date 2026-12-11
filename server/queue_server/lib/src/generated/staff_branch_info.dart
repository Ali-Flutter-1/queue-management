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
import 'business.dart' as _i2;
import 'branch.dart' as _i3;
import 'package:queue_server/src/generated/protocol.dart' as _i4;

/// A branch the signed-in staff member works at.
abstract class StaffBranchInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StaffBranchInfo._({
    required this.business,
    required this.branch,
    required this.role,
    required this.canManageBeds,
  });

  factory StaffBranchInfo({
    required _i2.Business business,
    required _i3.Branch branch,
    required String role,
    required bool canManageBeds,
  }) = _StaffBranchInfoImpl;

  factory StaffBranchInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return StaffBranchInfo(
      business: _i4.Protocol().deserialize<_i2.Business>(
        jsonSerialization['business'],
      ),
      branch: _i4.Protocol().deserialize<_i3.Branch>(
        jsonSerialization['branch'],
      ),
      role: jsonSerialization['role'] as String,
      canManageBeds: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['canManageBeds'],
      ),
    );
  }

  _i2.Business business;

  _i3.Branch branch;

  /// business_admin | staff
  String role;

  bool canManageBeds;

  /// Returns a shallow copy of this [StaffBranchInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StaffBranchInfo copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    String? role,
    bool? canManageBeds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StaffBranchInfo',
      'business': business.toJson(),
      'branch': branch.toJson(),
      'role': role,
      'canManageBeds': canManageBeds,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StaffBranchInfo',
      'business': business.toJsonForProtocol(),
      'branch': branch.toJsonForProtocol(),
      'role': role,
      'canManageBeds': canManageBeds,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _StaffBranchInfoImpl extends StaffBranchInfo {
  _StaffBranchInfoImpl({
    required _i2.Business business,
    required _i3.Branch branch,
    required String role,
    required bool canManageBeds,
  }) : super._(
         business: business,
         branch: branch,
         role: role,
         canManageBeds: canManageBeds,
       );

  /// Returns a shallow copy of this [StaffBranchInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StaffBranchInfo copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    String? role,
    bool? canManageBeds,
  }) {
    return StaffBranchInfo(
      business: business ?? this.business.copyWith(),
      branch: branch ?? this.branch.copyWith(),
      role: role ?? this.role,
      canManageBeds: canManageBeds ?? this.canManageBeds,
    );
  }
}
