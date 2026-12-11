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

/// FR-21: a patient waiting for a bed in one ward.
abstract class BedWaitlistEntry implements _i1.SerializableModel {
  BedWaitlistEntry._({
    this.id,
    required this.businessId,
    required this.wardId,
    required this.ticketId,
    required this.addedAt,
    required this.status,
    this.offeredBedId,
  });

  factory BedWaitlistEntry({
    int? id,
    required int businessId,
    required int wardId,
    required int ticketId,
    required DateTime addedAt,
    required String status,
    int? offeredBedId,
  }) = _BedWaitlistEntryImpl;

  factory BedWaitlistEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return BedWaitlistEntry(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      wardId: jsonSerialization['wardId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
      status: jsonSerialization['status'] as String,
      offeredBedId: jsonSerialization['offeredBedId'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int wardId;

  int ticketId;

  DateTime addedAt;

  /// waiting | offered | done | cancelled
  String status;

  int? offeredBedId;

  /// Returns a shallow copy of this [BedWaitlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BedWaitlistEntry copyWith({
    int? id,
    int? businessId,
    int? wardId,
    int? ticketId,
    DateTime? addedAt,
    String? status,
    int? offeredBedId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BedWaitlistEntry',
      if (id != null) 'id': id,
      'businessId': businessId,
      'wardId': wardId,
      'ticketId': ticketId,
      'addedAt': addedAt.toJson(),
      'status': status,
      if (offeredBedId != null) 'offeredBedId': offeredBedId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedWaitlistEntryImpl extends BedWaitlistEntry {
  _BedWaitlistEntryImpl({
    int? id,
    required int businessId,
    required int wardId,
    required int ticketId,
    required DateTime addedAt,
    required String status,
    int? offeredBedId,
  }) : super._(
         id: id,
         businessId: businessId,
         wardId: wardId,
         ticketId: ticketId,
         addedAt: addedAt,
         status: status,
         offeredBedId: offeredBedId,
       );

  /// Returns a shallow copy of this [BedWaitlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BedWaitlistEntry copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? wardId,
    int? ticketId,
    DateTime? addedAt,
    String? status,
    Object? offeredBedId = _Undefined,
  }) {
    return BedWaitlistEntry(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      wardId: wardId ?? this.wardId,
      ticketId: ticketId ?? this.ticketId,
      addedAt: addedAt ?? this.addedAt,
      status: status ?? this.status,
      offeredBedId: offeredBedId is int? ? offeredBedId : this.offeredBedId,
    );
  }
}
