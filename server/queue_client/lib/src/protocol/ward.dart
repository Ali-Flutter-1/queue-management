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

import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class Ward implements _i1.SerializableModel {
  Ward._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.type,
  });

  factory Ward({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required String type,
  }) = _WardImpl;

  factory Ward.fromJson(Map<String, dynamic> jsonSerialization) {
    return Ward(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      name: jsonSerialization['name'] as String,
      type: jsonSerialization['type'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int branchId;

  String name;

  /// general | icu | emergency | maternity | pediatric | other
  String type;

  /// Returns a shallow copy of this [Ward]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Ward copyWith({
    int? id,
    int? businessId,
    int? branchId,
    String? name,
    String? type,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Ward',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'name': name,
      'type': type,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WardImpl extends Ward {
  _WardImpl({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required String type,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         name: name,
         type: type,
       );

  /// Returns a shallow copy of this [Ward]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Ward copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    String? name,
    String? type,
  }) {
    return Ward(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      name: name ?? this.name,
      type: type ?? this.type,
    );
  }
}
