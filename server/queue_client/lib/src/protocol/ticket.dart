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

/// One customer's place in a queue or one appointment (FLOW.md §1).
/// Strings hold queue_domain wire values (TicketStatus.wire etc.).
abstract class Ticket implements _i1.SerializableModel {
  Ticket._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.serviceId,
    this.counterId,
    this.customerId,
    this.walkInName,
    this.walkInPhone,
    this.sentMessageTypes,
    this.aheadWhenConfirmed,
    required this.source,
    required this.kind,
    required this.serviceDate,
    required this.tokenNo,
    required this.status,
    int? priority,
    bool? urgentFlag,
    this.preferredCounterId,
    this.slotTime,
    this.queueEnteredAt,
    this.checkedInAt,
    this.calledAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.heldUntil,
    this.etaMinAtJoin,
    this.etaMaxAtJoin,
    required this.createdAt,
  }) : priority = priority ?? 3,
       urgentFlag = urgentFlag ?? false;

  factory Ticket({
    int? id,
    required int businessId,
    required int branchId,
    required int serviceId,
    int? counterId,
    int? customerId,
    String? walkInName,
    String? walkInPhone,
    List<String>? sentMessageTypes,
    int? aheadWhenConfirmed,
    required String source,
    required String kind,
    required DateTime serviceDate,
    required int tokenNo,
    required String status,
    int? priority,
    bool? urgentFlag,
    int? preferredCounterId,
    DateTime? slotTime,
    DateTime? queueEnteredAt,
    DateTime? checkedInAt,
    DateTime? calledAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    DateTime? heldUntil,
    int? etaMinAtJoin,
    int? etaMaxAtJoin,
    required DateTime createdAt,
  }) = _TicketImpl;

  factory Ticket.fromJson(Map<String, dynamic> jsonSerialization) {
    return Ticket(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      serviceId: jsonSerialization['serviceId'] as int,
      counterId: jsonSerialization['counterId'] as int?,
      customerId: jsonSerialization['customerId'] as int?,
      walkInName: jsonSerialization['walkInName'] as String?,
      walkInPhone: jsonSerialization['walkInPhone'] as String?,
      sentMessageTypes: jsonSerialization['sentMessageTypes'] == null
          ? null
          : _i2.Protocol().deserialize<List<String>>(
              jsonSerialization['sentMessageTypes'],
            ),
      aheadWhenConfirmed: jsonSerialization['aheadWhenConfirmed'] as int?,
      source: jsonSerialization['source'] as String,
      kind: jsonSerialization['kind'] as String,
      serviceDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['serviceDate'],
      ),
      tokenNo: jsonSerialization['tokenNo'] as int,
      status: jsonSerialization['status'] as String,
      priority: jsonSerialization['priority'] as int?,
      urgentFlag: jsonSerialization['urgentFlag'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['urgentFlag']),
      preferredCounterId: jsonSerialization['preferredCounterId'] as int?,
      slotTime: jsonSerialization['slotTime'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['slotTime']),
      queueEnteredAt: jsonSerialization['queueEnteredAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['queueEnteredAt'],
            ),
      checkedInAt: jsonSerialization['checkedInAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['checkedInAt'],
            ),
      calledAt: jsonSerialization['calledAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['calledAt']),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
      cancelledAt: jsonSerialization['cancelledAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['cancelledAt'],
            ),
      heldUntil: jsonSerialization['heldUntil'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['heldUntil']),
      etaMinAtJoin: jsonSerialization['etaMinAtJoin'] as int?,
      etaMaxAtJoin: jsonSerialization['etaMaxAtJoin'] as int?,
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

  int serviceId;

  int? counterId;

  int? customerId;

  String? walkInName;

  /// Walk-in / web guest phone (messages, limits). Staff only.
  String? walkInPhone;

  /// FR-27 message types already decided for this ticket.
  List<String>? sentMessageTypes;

  int? aheadWhenConfirmed;

  /// app | web | staff
  String source;

  /// queue | appointment
  String kind;

  /// Branch-local date (midnight, stored as UTC midnight of that date).
  DateTime serviceDate;

  int tokenNo;

  String status;

  int priority;

  bool urgentFlag;

  int? preferredCounterId;

  DateTime? slotTime;

  DateTime? queueEnteredAt;

  DateTime? checkedInAt;

  DateTime? calledAt;

  DateTime? startedAt;

  DateTime? completedAt;

  DateTime? cancelledAt;

  DateTime? heldUntil;

  int? etaMinAtJoin;

  int? etaMaxAtJoin;

  DateTime createdAt;

  /// Returns a shallow copy of this [Ticket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Ticket copyWith({
    int? id,
    int? businessId,
    int? branchId,
    int? serviceId,
    int? counterId,
    int? customerId,
    String? walkInName,
    String? walkInPhone,
    List<String>? sentMessageTypes,
    int? aheadWhenConfirmed,
    String? source,
    String? kind,
    DateTime? serviceDate,
    int? tokenNo,
    String? status,
    int? priority,
    bool? urgentFlag,
    int? preferredCounterId,
    DateTime? slotTime,
    DateTime? queueEnteredAt,
    DateTime? checkedInAt,
    DateTime? calledAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    DateTime? heldUntil,
    int? etaMinAtJoin,
    int? etaMaxAtJoin,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Ticket',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'serviceId': serviceId,
      if (counterId != null) 'counterId': counterId,
      if (customerId != null) 'customerId': customerId,
      if (walkInName != null) 'walkInName': walkInName,
      if (walkInPhone != null) 'walkInPhone': walkInPhone,
      if (sentMessageTypes != null)
        'sentMessageTypes': sentMessageTypes?.toJson(),
      if (aheadWhenConfirmed != null) 'aheadWhenConfirmed': aheadWhenConfirmed,
      'source': source,
      'kind': kind,
      'serviceDate': serviceDate.toJson(),
      'tokenNo': tokenNo,
      'status': status,
      'priority': priority,
      'urgentFlag': urgentFlag,
      if (preferredCounterId != null) 'preferredCounterId': preferredCounterId,
      if (slotTime != null) 'slotTime': slotTime?.toJson(),
      if (queueEnteredAt != null) 'queueEnteredAt': queueEnteredAt?.toJson(),
      if (checkedInAt != null) 'checkedInAt': checkedInAt?.toJson(),
      if (calledAt != null) 'calledAt': calledAt?.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      if (cancelledAt != null) 'cancelledAt': cancelledAt?.toJson(),
      if (heldUntil != null) 'heldUntil': heldUntil?.toJson(),
      if (etaMinAtJoin != null) 'etaMinAtJoin': etaMinAtJoin,
      if (etaMaxAtJoin != null) 'etaMaxAtJoin': etaMaxAtJoin,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TicketImpl extends Ticket {
  _TicketImpl({
    int? id,
    required int businessId,
    required int branchId,
    required int serviceId,
    int? counterId,
    int? customerId,
    String? walkInName,
    String? walkInPhone,
    List<String>? sentMessageTypes,
    int? aheadWhenConfirmed,
    required String source,
    required String kind,
    required DateTime serviceDate,
    required int tokenNo,
    required String status,
    int? priority,
    bool? urgentFlag,
    int? preferredCounterId,
    DateTime? slotTime,
    DateTime? queueEnteredAt,
    DateTime? checkedInAt,
    DateTime? calledAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    DateTime? heldUntil,
    int? etaMinAtJoin,
    int? etaMaxAtJoin,
    required DateTime createdAt,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         serviceId: serviceId,
         counterId: counterId,
         customerId: customerId,
         walkInName: walkInName,
         walkInPhone: walkInPhone,
         sentMessageTypes: sentMessageTypes,
         aheadWhenConfirmed: aheadWhenConfirmed,
         source: source,
         kind: kind,
         serviceDate: serviceDate,
         tokenNo: tokenNo,
         status: status,
         priority: priority,
         urgentFlag: urgentFlag,
         preferredCounterId: preferredCounterId,
         slotTime: slotTime,
         queueEnteredAt: queueEnteredAt,
         checkedInAt: checkedInAt,
         calledAt: calledAt,
         startedAt: startedAt,
         completedAt: completedAt,
         cancelledAt: cancelledAt,
         heldUntil: heldUntil,
         etaMinAtJoin: etaMinAtJoin,
         etaMaxAtJoin: etaMaxAtJoin,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Ticket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Ticket copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    int? serviceId,
    Object? counterId = _Undefined,
    Object? customerId = _Undefined,
    Object? walkInName = _Undefined,
    Object? walkInPhone = _Undefined,
    Object? sentMessageTypes = _Undefined,
    Object? aheadWhenConfirmed = _Undefined,
    String? source,
    String? kind,
    DateTime? serviceDate,
    int? tokenNo,
    String? status,
    int? priority,
    bool? urgentFlag,
    Object? preferredCounterId = _Undefined,
    Object? slotTime = _Undefined,
    Object? queueEnteredAt = _Undefined,
    Object? checkedInAt = _Undefined,
    Object? calledAt = _Undefined,
    Object? startedAt = _Undefined,
    Object? completedAt = _Undefined,
    Object? cancelledAt = _Undefined,
    Object? heldUntil = _Undefined,
    Object? etaMinAtJoin = _Undefined,
    Object? etaMaxAtJoin = _Undefined,
    DateTime? createdAt,
  }) {
    return Ticket(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      serviceId: serviceId ?? this.serviceId,
      counterId: counterId is int? ? counterId : this.counterId,
      customerId: customerId is int? ? customerId : this.customerId,
      walkInName: walkInName is String? ? walkInName : this.walkInName,
      walkInPhone: walkInPhone is String? ? walkInPhone : this.walkInPhone,
      sentMessageTypes: sentMessageTypes is List<String>?
          ? sentMessageTypes
          : this.sentMessageTypes?.map((e0) => e0).toList(),
      aheadWhenConfirmed: aheadWhenConfirmed is int?
          ? aheadWhenConfirmed
          : this.aheadWhenConfirmed,
      source: source ?? this.source,
      kind: kind ?? this.kind,
      serviceDate: serviceDate ?? this.serviceDate,
      tokenNo: tokenNo ?? this.tokenNo,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      urgentFlag: urgentFlag ?? this.urgentFlag,
      preferredCounterId: preferredCounterId is int?
          ? preferredCounterId
          : this.preferredCounterId,
      slotTime: slotTime is DateTime? ? slotTime : this.slotTime,
      queueEnteredAt: queueEnteredAt is DateTime?
          ? queueEnteredAt
          : this.queueEnteredAt,
      checkedInAt: checkedInAt is DateTime? ? checkedInAt : this.checkedInAt,
      calledAt: calledAt is DateTime? ? calledAt : this.calledAt,
      startedAt: startedAt is DateTime? ? startedAt : this.startedAt,
      completedAt: completedAt is DateTime? ? completedAt : this.completedAt,
      cancelledAt: cancelledAt is DateTime? ? cancelledAt : this.cancelledAt,
      heldUntil: heldUntil is DateTime? ? heldUntil : this.heldUntil,
      etaMinAtJoin: etaMinAtJoin is int? ? etaMinAtJoin : this.etaMinAtJoin,
      etaMaxAtJoin: etaMaxAtJoin is int? ? etaMaxAtJoin : this.etaMaxAtJoin,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
