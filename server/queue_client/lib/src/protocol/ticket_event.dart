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

/// Audit row for every ticket state change (AGENTS.md rule 8).
abstract class TicketEvent implements _i1.SerializableModel {
  TicketEvent._({
    this.id,
    required this.businessId,
    required this.ticketId,
    this.fromStatus,
    required this.toStatus,
    required this.action,
    this.byUserId,
    required this.at,
  });

  factory TicketEvent({
    int? id,
    required int businessId,
    required int ticketId,
    String? fromStatus,
    required String toStatus,
    required String action,
    int? byUserId,
    required DateTime at,
  }) = _TicketEventImpl;

  factory TicketEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return TicketEvent(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      fromStatus: jsonSerialization['fromStatus'] as String?,
      toStatus: jsonSerialization['toStatus'] as String,
      action: jsonSerialization['action'] as String,
      byUserId: jsonSerialization['byUserId'] as int?,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int ticketId;

  String? fromStatus;

  String toStatus;

  String action;

  int? byUserId;

  DateTime at;

  /// Returns a shallow copy of this [TicketEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TicketEvent copyWith({
    int? id,
    int? businessId,
    int? ticketId,
    String? fromStatus,
    String? toStatus,
    String? action,
    int? byUserId,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TicketEvent',
      if (id != null) 'id': id,
      'businessId': businessId,
      'ticketId': ticketId,
      if (fromStatus != null) 'fromStatus': fromStatus,
      'toStatus': toStatus,
      'action': action,
      if (byUserId != null) 'byUserId': byUserId,
      'at': at.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TicketEventImpl extends TicketEvent {
  _TicketEventImpl({
    int? id,
    required int businessId,
    required int ticketId,
    String? fromStatus,
    required String toStatus,
    required String action,
    int? byUserId,
    required DateTime at,
  }) : super._(
         id: id,
         businessId: businessId,
         ticketId: ticketId,
         fromStatus: fromStatus,
         toStatus: toStatus,
         action: action,
         byUserId: byUserId,
         at: at,
       );

  /// Returns a shallow copy of this [TicketEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TicketEvent copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? ticketId,
    Object? fromStatus = _Undefined,
    String? toStatus,
    String? action,
    Object? byUserId = _Undefined,
    DateTime? at,
  }) {
    return TicketEvent(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      ticketId: ticketId ?? this.ticketId,
      fromStatus: fromStatus is String? ? fromStatus : this.fromStatus,
      toStatus: toStatus ?? this.toStatus,
      action: action ?? this.action,
      byUserId: byUserId is int? ? byUserId : this.byUserId,
      at: at ?? this.at,
    );
  }
}
