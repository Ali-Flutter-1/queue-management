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
import 'bed.dart' as _i2;
import 'package:queue_server/src/generated/protocol.dart' as _i3;

abstract class BedInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BedInfo._({
    required this.bed,
    this.ticketId,
    this.patientName,
    this.since,
    this.triage,
    this.reservedForTicketId,
    this.reservedForName,
  });

  factory BedInfo({
    required _i2.Bed bed,
    int? ticketId,
    String? patientName,
    DateTime? since,
    int? triage,
    int? reservedForTicketId,
    String? reservedForName,
  }) = _BedInfoImpl;

  factory BedInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return BedInfo(
      bed: _i3.Protocol().deserialize<_i2.Bed>(jsonSerialization['bed']),
      ticketId: jsonSerialization['ticketId'] as int?,
      patientName: jsonSerialization['patientName'] as String?,
      since: jsonSerialization['since'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['since']),
      triage: jsonSerialization['triage'] as int?,
      reservedForTicketId: jsonSerialization['reservedForTicketId'] as int?,
      reservedForName: jsonSerialization['reservedForName'] as String?,
    );
  }

  _i2.Bed bed;

  int? ticketId;

  String? patientName;

  DateTime? since;

  int? triage;

  int? reservedForTicketId;

  String? reservedForName;

  /// Returns a shallow copy of this [BedInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BedInfo copyWith({
    _i2.Bed? bed,
    int? ticketId,
    String? patientName,
    DateTime? since,
    int? triage,
    int? reservedForTicketId,
    String? reservedForName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BedInfo',
      'bed': bed.toJson(),
      if (ticketId != null) 'ticketId': ticketId,
      if (patientName != null) 'patientName': patientName,
      if (since != null) 'since': since?.toJson(),
      if (triage != null) 'triage': triage,
      if (reservedForTicketId != null)
        'reservedForTicketId': reservedForTicketId,
      if (reservedForName != null) 'reservedForName': reservedForName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BedInfo',
      'bed': bed.toJsonForProtocol(),
      if (ticketId != null) 'ticketId': ticketId,
      if (patientName != null) 'patientName': patientName,
      if (since != null) 'since': since?.toJson(),
      if (triage != null) 'triage': triage,
      if (reservedForTicketId != null)
        'reservedForTicketId': reservedForTicketId,
      if (reservedForName != null) 'reservedForName': reservedForName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedInfoImpl extends BedInfo {
  _BedInfoImpl({
    required _i2.Bed bed,
    int? ticketId,
    String? patientName,
    DateTime? since,
    int? triage,
    int? reservedForTicketId,
    String? reservedForName,
  }) : super._(
         bed: bed,
         ticketId: ticketId,
         patientName: patientName,
         since: since,
         triage: triage,
         reservedForTicketId: reservedForTicketId,
         reservedForName: reservedForName,
       );

  /// Returns a shallow copy of this [BedInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BedInfo copyWith({
    _i2.Bed? bed,
    Object? ticketId = _Undefined,
    Object? patientName = _Undefined,
    Object? since = _Undefined,
    Object? triage = _Undefined,
    Object? reservedForTicketId = _Undefined,
    Object? reservedForName = _Undefined,
  }) {
    return BedInfo(
      bed: bed ?? this.bed.copyWith(),
      ticketId: ticketId is int? ? ticketId : this.ticketId,
      patientName: patientName is String? ? patientName : this.patientName,
      since: since is DateTime? ? since : this.since,
      triage: triage is int? ? triage : this.triage,
      reservedForTicketId: reservedForTicketId is int?
          ? reservedForTicketId
          : this.reservedForTicketId,
      reservedForName: reservedForName is String?
          ? reservedForName
          : this.reservedForName,
    );
  }
}
