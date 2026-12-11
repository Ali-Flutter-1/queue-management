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
import 'package:queue_client/src/protocol/protocol.dart' as _i2;

/// Who serves: a desk, chair, doctor or room.
abstract class Counter implements _i1.SerializableModel {
  Counter._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.status,
    required this.serviceIds,
    String? kind,
    this.currentStaffId,
  }) : kind = kind ?? 'desk';

  factory Counter({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required String status,
    required List<int> serviceIds,
    String? kind,
    int? currentStaffId,
  }) = _CounterImpl;

  factory Counter.fromJson(Map<String, dynamic> jsonSerialization) {
    return Counter(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      name: jsonSerialization['name'] as String,
      status: jsonSerialization['status'] as String,
      serviceIds: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['serviceIds'],
      ),
      kind: jsonSerialization['kind'] as String?,
      currentStaffId: jsonSerialization['currentStaffId'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int branchId;

  String name;

  /// open | paused | closed
  String status;

  List<int> serviceIds;

  /// desk | chair | doctor | room
  String kind;

  /// Staff who last opened it.
  int? currentStaffId;

  /// Returns a shallow copy of this [Counter]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Counter copyWith({
    int? id,
    int? businessId,
    int? branchId,
    String? name,
    String? status,
    List<int>? serviceIds,
    String? kind,
    int? currentStaffId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Counter',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'name': name,
      'status': status,
      'serviceIds': serviceIds.toJson(),
      'kind': kind,
      if (currentStaffId != null) 'currentStaffId': currentStaffId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CounterImpl extends Counter {
  _CounterImpl({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required String status,
    required List<int> serviceIds,
    String? kind,
    int? currentStaffId,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         name: name,
         status: status,
         serviceIds: serviceIds,
         kind: kind,
         currentStaffId: currentStaffId,
       );

  /// Returns a shallow copy of this [Counter]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Counter copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    String? name,
    String? status,
    List<int>? serviceIds,
    String? kind,
    Object? currentStaffId = _Undefined,
  }) {
    return Counter(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      name: name ?? this.name,
      status: status ?? this.status,
      serviceIds: serviceIds ?? this.serviceIds.map((e0) => e0).toList(),
      kind: kind ?? this.kind,
      currentStaffId: currentStaffId is int?
          ? currentStaffId
          : this.currentStaffId,
    );
  }
}
