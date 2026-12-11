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
import 'ticket.dart' as _i2;
import 'service.dart' as _i3;
import 'counter.dart' as _i4;
import 'stay_span.dart' as _i5;
import 'package:queue_server/src/generated/protocol.dart' as _i6;

/// Inputs for queue_domain buildReport (admins only). Tickets carry no
/// names or phones.
abstract class ReportData
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ReportData._({
    required this.tickets,
    required this.services,
    required this.counters,
    required this.hasBeds,
    required this.bedCount,
    required this.stays,
  });

  factory ReportData({
    required List<_i2.Ticket> tickets,
    required List<_i3.Service> services,
    required List<_i4.Counter> counters,
    required bool hasBeds,
    required int bedCount,
    required List<_i5.StaySpan> stays,
  }) = _ReportDataImpl;

  factory ReportData.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReportData(
      tickets: _i6.Protocol().deserialize<List<_i2.Ticket>>(
        jsonSerialization['tickets'],
      ),
      services: _i6.Protocol().deserialize<List<_i3.Service>>(
        jsonSerialization['services'],
      ),
      counters: _i6.Protocol().deserialize<List<_i4.Counter>>(
        jsonSerialization['counters'],
      ),
      hasBeds: _i1.BoolJsonExtension.fromJson(jsonSerialization['hasBeds']),
      bedCount: jsonSerialization['bedCount'] as int,
      stays: _i6.Protocol().deserialize<List<_i5.StaySpan>>(
        jsonSerialization['stays'],
      ),
    );
  }

  List<_i2.Ticket> tickets;

  List<_i3.Service> services;

  List<_i4.Counter> counters;

  bool hasBeds;

  int bedCount;

  List<_i5.StaySpan> stays;

  /// Returns a shallow copy of this [ReportData]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ReportData copyWith({
    List<_i2.Ticket>? tickets,
    List<_i3.Service>? services,
    List<_i4.Counter>? counters,
    bool? hasBeds,
    int? bedCount,
    List<_i5.StaySpan>? stays,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReportData',
      'tickets': tickets.toJson(valueToJson: (v) => v.toJson()),
      'services': services.toJson(valueToJson: (v) => v.toJson()),
      'counters': counters.toJson(valueToJson: (v) => v.toJson()),
      'hasBeds': hasBeds,
      'bedCount': bedCount,
      'stays': stays.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReportData',
      'tickets': tickets.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'services': services.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'counters': counters.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'hasBeds': hasBeds,
      'bedCount': bedCount,
      'stays': stays.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ReportDataImpl extends ReportData {
  _ReportDataImpl({
    required List<_i2.Ticket> tickets,
    required List<_i3.Service> services,
    required List<_i4.Counter> counters,
    required bool hasBeds,
    required int bedCount,
    required List<_i5.StaySpan> stays,
  }) : super._(
         tickets: tickets,
         services: services,
         counters: counters,
         hasBeds: hasBeds,
         bedCount: bedCount,
         stays: stays,
       );

  /// Returns a shallow copy of this [ReportData]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ReportData copyWith({
    List<_i2.Ticket>? tickets,
    List<_i3.Service>? services,
    List<_i4.Counter>? counters,
    bool? hasBeds,
    int? bedCount,
    List<_i5.StaySpan>? stays,
  }) {
    return ReportData(
      tickets: tickets ?? this.tickets.map((e0) => e0.copyWith()).toList(),
      services: services ?? this.services.map((e0) => e0.copyWith()).toList(),
      counters: counters ?? this.counters.map((e0) => e0.copyWith()).toList(),
      hasBeds: hasBeds ?? this.hasBeds,
      bedCount: bedCount ?? this.bedCount,
      stays: stays ?? this.stays.map((e0) => e0.copyWith()).toList(),
    );
  }
}
