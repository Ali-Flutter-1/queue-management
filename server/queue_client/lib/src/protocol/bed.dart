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

abstract class Bed implements _i1.SerializableModel {
  Bed._({
    this.id,
    required this.businessId,
    required this.wardId,
    required this.label,
    required this.status,
    this.reservedForTicketId,
  });

  factory Bed({
    int? id,
    required int businessId,
    required int wardId,
    required String label,
    required String status,
    int? reservedForTicketId,
  }) = _BedImpl;

  factory Bed.fromJson(Map<String, dynamic> jsonSerialization) {
    return Bed(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      wardId: jsonSerialization['wardId'] as int,
      label: jsonSerialization['label'] as String,
      status: jsonSerialization['status'] as String,
      reservedForTicketId: jsonSerialization['reservedForTicketId'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int wardId;

  String label;

  /// AVAILABLE | RESERVED | OCCUPIED | CLEANING | MAINTENANCE
  String status;

  /// RESERVED: the patient (ticket) it is held for (ADR-030).
  int? reservedForTicketId;

  /// Returns a shallow copy of this [Bed]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Bed copyWith({
    int? id,
    int? businessId,
    int? wardId,
    String? label,
    String? status,
    int? reservedForTicketId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Bed',
      if (id != null) 'id': id,
      'businessId': businessId,
      'wardId': wardId,
      'label': label,
      'status': status,
      if (reservedForTicketId != null)
        'reservedForTicketId': reservedForTicketId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedImpl extends Bed {
  _BedImpl({
    int? id,
    required int businessId,
    required int wardId,
    required String label,
    required String status,
    int? reservedForTicketId,
  }) : super._(
         id: id,
         businessId: businessId,
         wardId: wardId,
         label: label,
         status: status,
         reservedForTicketId: reservedForTicketId,
       );

  /// Returns a shallow copy of this [Bed]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Bed copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? wardId,
    String? label,
    String? status,
    Object? reservedForTicketId = _Undefined,
  }) {
    return Bed(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      wardId: wardId ?? this.wardId,
      label: label ?? this.label,
      status: status ?? this.status,
      reservedForTicketId: reservedForTicketId is int?
          ? reservedForTicketId
          : this.reservedForTicketId,
    );
  }
}
