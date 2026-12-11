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

/// A ticket with its live place in line (not a table).
abstract class TicketPosition
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TicketPosition._({
    required this.ticket,
    required this.peopleAhead,
    required this.estimateMinMinutes,
    required this.estimateMaxMinutes,
    this.serviceName,
    this.counterName,
    required this.requiresCheckIn,
    this.noShowDeadline,
    required this.triageEnabled,
    this.preferredCounterName,
  });

  factory TicketPosition({
    required _i2.Ticket ticket,
    required int peopleAhead,
    required int estimateMinMinutes,
    required int estimateMaxMinutes,
    String? serviceName,
    String? counterName,
    required bool requiresCheckIn,
    DateTime? noShowDeadline,
    required bool triageEnabled,
    String? preferredCounterName,
  }) = _TicketPositionImpl;

  factory TicketPosition.fromJson(Map<String, dynamic> jsonSerialization) {
    return TicketPosition(
      ticket: _i3.Protocol().deserialize<_i2.Ticket>(
        jsonSerialization['ticket'],
      ),
      peopleAhead: jsonSerialization['peopleAhead'] as int,
      estimateMinMinutes: jsonSerialization['estimateMinMinutes'] as int,
      estimateMaxMinutes: jsonSerialization['estimateMaxMinutes'] as int,
      serviceName: jsonSerialization['serviceName'] as String?,
      counterName: jsonSerialization['counterName'] as String?,
      requiresCheckIn: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['requiresCheckIn'],
      ),
      noShowDeadline: jsonSerialization['noShowDeadline'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['noShowDeadline'],
            ),
      triageEnabled: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['triageEnabled'],
      ),
      preferredCounterName:
          jsonSerialization['preferredCounterName'] as String?,
    );
  }

  _i2.Ticket ticket;

  int peopleAhead;

  int estimateMinMinutes;

  int estimateMaxMinutes;

  String? serviceName;

  /// Set once the ticket is called.
  String? counterName;

  /// The branch needs check-in and this ticket hasn't checked in.
  bool requiresCheckIn;

  /// FR-16: when a called ticket becomes a no-show.
  DateTime? noShowDeadline;

  bool triageEnabled;

  String? preferredCounterName;

  /// Returns a shallow copy of this [TicketPosition]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TicketPosition copyWith({
    _i2.Ticket? ticket,
    int? peopleAhead,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    String? serviceName,
    String? counterName,
    bool? requiresCheckIn,
    DateTime? noShowDeadline,
    bool? triageEnabled,
    String? preferredCounterName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TicketPosition',
      'ticket': ticket.toJson(),
      'peopleAhead': peopleAhead,
      'estimateMinMinutes': estimateMinMinutes,
      'estimateMaxMinutes': estimateMaxMinutes,
      if (serviceName != null) 'serviceName': serviceName,
      if (counterName != null) 'counterName': counterName,
      'requiresCheckIn': requiresCheckIn,
      if (noShowDeadline != null) 'noShowDeadline': noShowDeadline?.toJson(),
      'triageEnabled': triageEnabled,
      if (preferredCounterName != null)
        'preferredCounterName': preferredCounterName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TicketPosition',
      'ticket': ticket.toJsonForProtocol(),
      'peopleAhead': peopleAhead,
      'estimateMinMinutes': estimateMinMinutes,
      'estimateMaxMinutes': estimateMaxMinutes,
      if (serviceName != null) 'serviceName': serviceName,
      if (counterName != null) 'counterName': counterName,
      'requiresCheckIn': requiresCheckIn,
      if (noShowDeadline != null) 'noShowDeadline': noShowDeadline?.toJson(),
      'triageEnabled': triageEnabled,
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

class _TicketPositionImpl extends TicketPosition {
  _TicketPositionImpl({
    required _i2.Ticket ticket,
    required int peopleAhead,
    required int estimateMinMinutes,
    required int estimateMaxMinutes,
    String? serviceName,
    String? counterName,
    required bool requiresCheckIn,
    DateTime? noShowDeadline,
    required bool triageEnabled,
    String? preferredCounterName,
  }) : super._(
         ticket: ticket,
         peopleAhead: peopleAhead,
         estimateMinMinutes: estimateMinMinutes,
         estimateMaxMinutes: estimateMaxMinutes,
         serviceName: serviceName,
         counterName: counterName,
         requiresCheckIn: requiresCheckIn,
         noShowDeadline: noShowDeadline,
         triageEnabled: triageEnabled,
         preferredCounterName: preferredCounterName,
       );

  /// Returns a shallow copy of this [TicketPosition]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TicketPosition copyWith({
    _i2.Ticket? ticket,
    int? peopleAhead,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    Object? serviceName = _Undefined,
    Object? counterName = _Undefined,
    bool? requiresCheckIn,
    Object? noShowDeadline = _Undefined,
    bool? triageEnabled,
    Object? preferredCounterName = _Undefined,
  }) {
    return TicketPosition(
      ticket: ticket ?? this.ticket.copyWith(),
      peopleAhead: peopleAhead ?? this.peopleAhead,
      estimateMinMinutes: estimateMinMinutes ?? this.estimateMinMinutes,
      estimateMaxMinutes: estimateMaxMinutes ?? this.estimateMaxMinutes,
      serviceName: serviceName is String? ? serviceName : this.serviceName,
      counterName: counterName is String? ? counterName : this.counterName,
      requiresCheckIn: requiresCheckIn ?? this.requiresCheckIn,
      noShowDeadline: noShowDeadline is DateTime?
          ? noShowDeadline
          : this.noShowDeadline,
      triageEnabled: triageEnabled ?? this.triageEnabled,
      preferredCounterName: preferredCounterName is String?
          ? preferredCounterName
          : this.preferredCounterName,
    );
  }
}
