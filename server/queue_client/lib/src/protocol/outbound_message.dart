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

/// FR-27 outbox (ADR-037): template type and values, never free text.
abstract class OutboundMessage implements _i1.SerializableModel {
  OutboundMessage._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.ticketId,
    required this.tokenNo,
    required this.channel,
    required this.type,
    this.to,
    this.peopleAhead,
    this.counterName,
    this.estimateMinMinutes,
    this.estimateMaxMinutes,
    required this.status,
    required this.createdAt,
  });

  factory OutboundMessage({
    int? id,
    required int businessId,
    required int branchId,
    required int ticketId,
    required int tokenNo,
    required String channel,
    required String type,
    String? to,
    int? peopleAhead,
    String? counterName,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    required String status,
    required DateTime createdAt,
  }) = _OutboundMessageImpl;

  factory OutboundMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return OutboundMessage(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      tokenNo: jsonSerialization['tokenNo'] as int,
      channel: jsonSerialization['channel'] as String,
      type: jsonSerialization['type'] as String,
      to: jsonSerialization['to'] as String?,
      peopleAhead: jsonSerialization['peopleAhead'] as int?,
      counterName: jsonSerialization['counterName'] as String?,
      estimateMinMinutes: jsonSerialization['estimateMinMinutes'] as int?,
      estimateMaxMinutes: jsonSerialization['estimateMaxMinutes'] as int?,
      status: jsonSerialization['status'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  int branchId;

  int ticketId;

  int tokenNo;

  /// PUSH | WHATSAPP | SMS
  String channel;

  /// CONFIRMED | NEAR_TURN | YOUR_TURN | DELAYED
  String type;

  /// Phone for WhatsApp/SMS; null for push.
  String? to;

  int? peopleAhead;

  String? counterName;

  int? estimateMinMinutes;

  int? estimateMaxMinutes;

  /// queued | sent | failed
  String status;

  DateTime createdAt;

  /// Returns a shallow copy of this [OutboundMessage]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  OutboundMessage copyWith({
    int? id,
    int? businessId,
    int? branchId,
    int? ticketId,
    int? tokenNo,
    String? channel,
    String? type,
    String? to,
    int? peopleAhead,
    String? counterName,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    String? status,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OutboundMessage',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'ticketId': ticketId,
      'tokenNo': tokenNo,
      'channel': channel,
      'type': type,
      if (to != null) 'to': to,
      if (peopleAhead != null) 'peopleAhead': peopleAhead,
      if (counterName != null) 'counterName': counterName,
      if (estimateMinMinutes != null) 'estimateMinMinutes': estimateMinMinutes,
      if (estimateMaxMinutes != null) 'estimateMaxMinutes': estimateMaxMinutes,
      'status': status,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OutboundMessageImpl extends OutboundMessage {
  _OutboundMessageImpl({
    int? id,
    required int businessId,
    required int branchId,
    required int ticketId,
    required int tokenNo,
    required String channel,
    required String type,
    String? to,
    int? peopleAhead,
    String? counterName,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    required String status,
    required DateTime createdAt,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         ticketId: ticketId,
         tokenNo: tokenNo,
         channel: channel,
         type: type,
         to: to,
         peopleAhead: peopleAhead,
         counterName: counterName,
         estimateMinMinutes: estimateMinMinutes,
         estimateMaxMinutes: estimateMaxMinutes,
         status: status,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [OutboundMessage]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  OutboundMessage copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    int? ticketId,
    int? tokenNo,
    String? channel,
    String? type,
    Object? to = _Undefined,
    Object? peopleAhead = _Undefined,
    Object? counterName = _Undefined,
    Object? estimateMinMinutes = _Undefined,
    Object? estimateMaxMinutes = _Undefined,
    String? status,
    DateTime? createdAt,
  }) {
    return OutboundMessage(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      ticketId: ticketId ?? this.ticketId,
      tokenNo: tokenNo ?? this.tokenNo,
      channel: channel ?? this.channel,
      type: type ?? this.type,
      to: to is String? ? to : this.to,
      peopleAhead: peopleAhead is int? ? peopleAhead : this.peopleAhead,
      counterName: counterName is String? ? counterName : this.counterName,
      estimateMinMinutes: estimateMinMinutes is int?
          ? estimateMinMinutes
          : this.estimateMinMinutes,
      estimateMaxMinutes: estimateMaxMinutes is int?
          ? estimateMaxMinutes
          : this.estimateMaxMinutes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
