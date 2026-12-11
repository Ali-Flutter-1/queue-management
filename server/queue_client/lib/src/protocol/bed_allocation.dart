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

/// One stay of one patient in one bed. endedAt null = current.
abstract class BedAllocation implements _i1.SerializableModel {
  BedAllocation._({
    this.id,
    required this.businessId,
    required this.bedId,
    required this.ticketId,
    required this.startedAt,
    this.endedAt,
    required this.assignedBy,
  });

  factory BedAllocation({
    int? id,
    required int businessId,
    required int bedId,
    required int ticketId,
    required DateTime startedAt,
    DateTime? endedAt,
    required int assignedBy,
  }) = _BedAllocationImpl;

  factory BedAllocation.fromJson(Map<String, dynamic> jsonSerialization) {
    return BedAllocation(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      bedId: jsonSerialization['bedId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      startedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      assignedBy: jsonSerialization['assignedBy'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int bedId;

  int ticketId;

  DateTime startedAt;

  DateTime? endedAt;

  int assignedBy;

  /// Returns a shallow copy of this [BedAllocation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BedAllocation copyWith({
    int? id,
    int? businessId,
    int? bedId,
    int? ticketId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? assignedBy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BedAllocation',
      if (id != null) 'id': id,
      'businessId': businessId,
      'bedId': bedId,
      'ticketId': ticketId,
      'startedAt': startedAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'assignedBy': assignedBy,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedAllocationImpl extends BedAllocation {
  _BedAllocationImpl({
    int? id,
    required int businessId,
    required int bedId,
    required int ticketId,
    required DateTime startedAt,
    DateTime? endedAt,
    required int assignedBy,
  }) : super._(
         id: id,
         businessId: businessId,
         bedId: bedId,
         ticketId: ticketId,
         startedAt: startedAt,
         endedAt: endedAt,
         assignedBy: assignedBy,
       );

  /// Returns a shallow copy of this [BedAllocation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BedAllocation copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? bedId,
    int? ticketId,
    DateTime? startedAt,
    Object? endedAt = _Undefined,
    int? assignedBy,
  }) {
    return BedAllocation(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      bedId: bedId ?? this.bedId,
      ticketId: ticketId ?? this.ticketId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt is DateTime? ? endedAt : this.endedAt,
      assignedBy: assignedBy ?? this.assignedBy,
    );
  }
}
