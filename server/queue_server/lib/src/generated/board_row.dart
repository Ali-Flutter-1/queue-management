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
import 'package:queue_server/src/generated/protocol.dart' as _i3;

/// One row of the staff board. Names are for staff only (ADR-013).
abstract class BoardRow
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BoardRow._({
    required this.ticket,
    required this.displayName,
    required this.serviceName,
    this.counterName,
    this.preferredCounterName,
  });

  factory BoardRow({
    required _i2.Ticket ticket,
    required String displayName,
    required String serviceName,
    String? counterName,
    String? preferredCounterName,
  }) = _BoardRowImpl;

  factory BoardRow.fromJson(Map<String, dynamic> jsonSerialization) {
    return BoardRow(
      ticket: _i3.Protocol().deserialize<_i2.Ticket>(
        jsonSerialization['ticket'],
      ),
      displayName: jsonSerialization['displayName'] as String,
      serviceName: jsonSerialization['serviceName'] as String,
      counterName: jsonSerialization['counterName'] as String?,
      preferredCounterName:
          jsonSerialization['preferredCounterName'] as String?,
    );
  }

  _i2.Ticket ticket;

  /// Customer name, walk-in name or masked phone.
  String displayName;

  String serviceName;

  String? counterName;

  String? preferredCounterName;

  /// Returns a shallow copy of this [BoardRow]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BoardRow copyWith({
    _i2.Ticket? ticket,
    String? displayName,
    String? serviceName,
    String? counterName,
    String? preferredCounterName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BoardRow',
      'ticket': ticket.toJson(),
      'displayName': displayName,
      'serviceName': serviceName,
      if (counterName != null) 'counterName': counterName,
      if (preferredCounterName != null)
        'preferredCounterName': preferredCounterName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BoardRow',
      'ticket': ticket.toJsonForProtocol(),
      'displayName': displayName,
      'serviceName': serviceName,
      if (counterName != null) 'counterName': counterName,
      if (preferredCounterName != null)
        'preferredCounterName': preferredCounterName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BoardRowImpl extends BoardRow {
  _BoardRowImpl({
    required _i2.Ticket ticket,
    required String displayName,
    required String serviceName,
    String? counterName,
    String? preferredCounterName,
  }) : super._(
         ticket: ticket,
         displayName: displayName,
         serviceName: serviceName,
         counterName: counterName,
         preferredCounterName: preferredCounterName,
       );

  /// Returns a shallow copy of this [BoardRow]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BoardRow copyWith({
    _i2.Ticket? ticket,
    String? displayName,
    String? serviceName,
    Object? counterName = _Undefined,
    Object? preferredCounterName = _Undefined,
  }) {
    return BoardRow(
      ticket: ticket ?? this.ticket.copyWith(),
      displayName: displayName ?? this.displayName,
      serviceName: serviceName ?? this.serviceName,
      counterName: counterName is String? ? counterName : this.counterName,
      preferredCounterName: preferredCounterName is String?
          ? preferredCounterName
          : this.preferredCounterName,
    );
  }
}
