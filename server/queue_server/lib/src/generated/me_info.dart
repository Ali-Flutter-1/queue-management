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
import 'staff_at.dart' as _i2;
import 'package:queue_server/src/generated/protocol.dart' as _i3;

/// The signed-in person and the businesses they work at (app Session).
abstract class MeInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  MeInfo._({
    required this.userId,
    required this.phone,
    this.name,
    required this.isPlatformAdmin,
    required this.memberships,
  });

  factory MeInfo({
    required int userId,
    required String phone,
    String? name,
    required bool isPlatformAdmin,
    required List<_i2.StaffAt> memberships,
  }) = _MeInfoImpl;

  factory MeInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return MeInfo(
      userId: jsonSerialization['userId'] as int,
      phone: jsonSerialization['phone'] as String,
      name: jsonSerialization['name'] as String?,
      isPlatformAdmin: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isPlatformAdmin'],
      ),
      memberships: _i3.Protocol().deserialize<List<_i2.StaffAt>>(
        jsonSerialization['memberships'],
      ),
    );
  }

  int userId;

  String phone;

  String? name;

  bool isPlatformAdmin;

  List<_i2.StaffAt> memberships;

  /// Returns a shallow copy of this [MeInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  MeInfo copyWith({
    int? userId,
    String? phone,
    String? name,
    bool? isPlatformAdmin,
    List<_i2.StaffAt>? memberships,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MeInfo',
      'userId': userId,
      'phone': phone,
      if (name != null) 'name': name,
      'isPlatformAdmin': isPlatformAdmin,
      'memberships': memberships.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MeInfo',
      'userId': userId,
      'phone': phone,
      if (name != null) 'name': name,
      'isPlatformAdmin': isPlatformAdmin,
      'memberships': memberships.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MeInfoImpl extends MeInfo {
  _MeInfoImpl({
    required int userId,
    required String phone,
    String? name,
    required bool isPlatformAdmin,
    required List<_i2.StaffAt> memberships,
  }) : super._(
         userId: userId,
         phone: phone,
         name: name,
         isPlatformAdmin: isPlatformAdmin,
         memberships: memberships,
       );

  /// Returns a shallow copy of this [MeInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  MeInfo copyWith({
    int? userId,
    String? phone,
    Object? name = _Undefined,
    bool? isPlatformAdmin,
    List<_i2.StaffAt>? memberships,
  }) {
    return MeInfo(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      name: name is String? ? name : this.name,
      isPlatformAdmin: isPlatformAdmin ?? this.isPlatformAdmin,
      memberships:
          memberships ?? this.memberships.map((e0) => e0.copyWith()).toList(),
    );
  }
}
