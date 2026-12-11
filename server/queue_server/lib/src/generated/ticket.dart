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
import 'package:queue_server/src/generated/protocol.dart' as _i2;

/// One customer's place in a queue or one appointment (FLOW.md §1).
/// Strings hold queue_domain wire values (TicketStatus.wire etc.).
abstract class Ticket implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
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

  static final t = TicketTable();

  static const db = TicketRepository._();

  @override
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

  @override
  _i1.Table<int?> get table => t;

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
  Map<String, dynamic> toJsonForProtocol() {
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

  static TicketInclude include() {
    return TicketInclude._();
  }

  static TicketIncludeList includeList({
    _i1.WhereExpressionBuilder<TicketTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TicketTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TicketTable>? orderByList,
    TicketInclude? include,
  }) {
    return TicketIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Ticket.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Ticket.t),
      include: include,
    );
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

class TicketUpdateTable extends _i1.UpdateTable<TicketTable> {
  TicketUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<int, int> branchId(int value) => _i1.ColumnValue(
    table.branchId,
    value,
  );

  _i1.ColumnValue<int, int> serviceId(int value) => _i1.ColumnValue(
    table.serviceId,
    value,
  );

  _i1.ColumnValue<int, int> counterId(int? value) => _i1.ColumnValue(
    table.counterId,
    value,
  );

  _i1.ColumnValue<int, int> customerId(int? value) => _i1.ColumnValue(
    table.customerId,
    value,
  );

  _i1.ColumnValue<String, String> walkInName(String? value) => _i1.ColumnValue(
    table.walkInName,
    value,
  );

  _i1.ColumnValue<String, String> walkInPhone(String? value) => _i1.ColumnValue(
    table.walkInPhone,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> sentMessageTypes(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.sentMessageTypes,
    value,
  );

  _i1.ColumnValue<int, int> aheadWhenConfirmed(int? value) => _i1.ColumnValue(
    table.aheadWhenConfirmed,
    value,
  );

  _i1.ColumnValue<String, String> source(String value) => _i1.ColumnValue(
    table.source,
    value,
  );

  _i1.ColumnValue<String, String> kind(String value) => _i1.ColumnValue(
    table.kind,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> serviceDate(DateTime value) =>
      _i1.ColumnValue(
        table.serviceDate,
        value,
      );

  _i1.ColumnValue<int, int> tokenNo(int value) => _i1.ColumnValue(
    table.tokenNo,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<int, int> priority(int value) => _i1.ColumnValue(
    table.priority,
    value,
  );

  _i1.ColumnValue<bool, bool> urgentFlag(bool value) => _i1.ColumnValue(
    table.urgentFlag,
    value,
  );

  _i1.ColumnValue<int, int> preferredCounterId(int? value) => _i1.ColumnValue(
    table.preferredCounterId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> slotTime(DateTime? value) =>
      _i1.ColumnValue(
        table.slotTime,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> queueEnteredAt(DateTime? value) =>
      _i1.ColumnValue(
        table.queueEnteredAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> checkedInAt(DateTime? value) =>
      _i1.ColumnValue(
        table.checkedInAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> calledAt(DateTime? value) =>
      _i1.ColumnValue(
        table.calledAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> startedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.startedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> completedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.completedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> cancelledAt(DateTime? value) =>
      _i1.ColumnValue(
        table.cancelledAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> heldUntil(DateTime? value) =>
      _i1.ColumnValue(
        table.heldUntil,
        value,
      );

  _i1.ColumnValue<int, int> etaMinAtJoin(int? value) => _i1.ColumnValue(
    table.etaMinAtJoin,
    value,
  );

  _i1.ColumnValue<int, int> etaMaxAtJoin(int? value) => _i1.ColumnValue(
    table.etaMaxAtJoin,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class TicketTable extends _i1.Table<int?> {
  TicketTable({super.tableRelation}) : super(tableName: 'ticket') {
    updateTable = TicketUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    branchId = _i1.ColumnInt(
      'branchId',
      this,
    );
    serviceId = _i1.ColumnInt(
      'serviceId',
      this,
    );
    counterId = _i1.ColumnInt(
      'counterId',
      this,
    );
    customerId = _i1.ColumnInt(
      'customerId',
      this,
    );
    walkInName = _i1.ColumnString(
      'walkInName',
      this,
    );
    walkInPhone = _i1.ColumnString(
      'walkInPhone',
      this,
    );
    sentMessageTypes = _i1.ColumnSerializable<List<String>>(
      'sentMessageTypes',
      this,
    );
    aheadWhenConfirmed = _i1.ColumnInt(
      'aheadWhenConfirmed',
      this,
    );
    source = _i1.ColumnString(
      'source',
      this,
    );
    kind = _i1.ColumnString(
      'kind',
      this,
    );
    serviceDate = _i1.ColumnDateTime(
      'serviceDate',
      this,
    );
    tokenNo = _i1.ColumnInt(
      'tokenNo',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    priority = _i1.ColumnInt(
      'priority',
      this,
      hasDefault: true,
    );
    urgentFlag = _i1.ColumnBool(
      'urgentFlag',
      this,
      hasDefault: true,
    );
    preferredCounterId = _i1.ColumnInt(
      'preferredCounterId',
      this,
    );
    slotTime = _i1.ColumnDateTime(
      'slotTime',
      this,
    );
    queueEnteredAt = _i1.ColumnDateTime(
      'queueEnteredAt',
      this,
    );
    checkedInAt = _i1.ColumnDateTime(
      'checkedInAt',
      this,
    );
    calledAt = _i1.ColumnDateTime(
      'calledAt',
      this,
    );
    startedAt = _i1.ColumnDateTime(
      'startedAt',
      this,
    );
    completedAt = _i1.ColumnDateTime(
      'completedAt',
      this,
    );
    cancelledAt = _i1.ColumnDateTime(
      'cancelledAt',
      this,
    );
    heldUntil = _i1.ColumnDateTime(
      'heldUntil',
      this,
    );
    etaMinAtJoin = _i1.ColumnInt(
      'etaMinAtJoin',
      this,
    );
    etaMaxAtJoin = _i1.ColumnInt(
      'etaMaxAtJoin',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final TicketUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt branchId;

  late final _i1.ColumnInt serviceId;

  late final _i1.ColumnInt counterId;

  late final _i1.ColumnInt customerId;

  late final _i1.ColumnString walkInName;

  /// Walk-in / web guest phone (messages, limits). Staff only.
  late final _i1.ColumnString walkInPhone;

  /// FR-27 message types already decided for this ticket.
  late final _i1.ColumnSerializable<List<String>> sentMessageTypes;

  late final _i1.ColumnInt aheadWhenConfirmed;

  /// app | web | staff
  late final _i1.ColumnString source;

  /// queue | appointment
  late final _i1.ColumnString kind;

  /// Branch-local date (midnight, stored as UTC midnight of that date).
  late final _i1.ColumnDateTime serviceDate;

  late final _i1.ColumnInt tokenNo;

  late final _i1.ColumnString status;

  late final _i1.ColumnInt priority;

  late final _i1.ColumnBool urgentFlag;

  late final _i1.ColumnInt preferredCounterId;

  late final _i1.ColumnDateTime slotTime;

  late final _i1.ColumnDateTime queueEnteredAt;

  late final _i1.ColumnDateTime checkedInAt;

  late final _i1.ColumnDateTime calledAt;

  late final _i1.ColumnDateTime startedAt;

  late final _i1.ColumnDateTime completedAt;

  late final _i1.ColumnDateTime cancelledAt;

  late final _i1.ColumnDateTime heldUntil;

  late final _i1.ColumnInt etaMinAtJoin;

  late final _i1.ColumnInt etaMaxAtJoin;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    branchId,
    serviceId,
    counterId,
    customerId,
    walkInName,
    walkInPhone,
    sentMessageTypes,
    aheadWhenConfirmed,
    source,
    kind,
    serviceDate,
    tokenNo,
    status,
    priority,
    urgentFlag,
    preferredCounterId,
    slotTime,
    queueEnteredAt,
    checkedInAt,
    calledAt,
    startedAt,
    completedAt,
    cancelledAt,
    heldUntil,
    etaMinAtJoin,
    etaMaxAtJoin,
    createdAt,
  ];
}

class TicketInclude extends _i1.IncludeObject {
  TicketInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Ticket.t;
}

class TicketIncludeList extends _i1.IncludeList {
  TicketIncludeList._({
    _i1.WhereExpressionBuilder<TicketTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Ticket.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Ticket.t;
}

class TicketRepository {
  const TicketRepository._();

  /// Returns a list of [Ticket]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Ticket>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TicketTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TicketTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TicketTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Ticket>(
      where: where?.call(Ticket.t),
      orderBy: orderBy?.call(Ticket.t),
      orderByList: orderByList?.call(Ticket.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Ticket] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Ticket?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TicketTable>? where,
    int? offset,
    _i1.OrderByBuilder<TicketTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TicketTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Ticket>(
      where: where?.call(Ticket.t),
      orderBy: orderBy?.call(Ticket.t),
      orderByList: orderByList?.call(Ticket.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Ticket] by its [id] or null if no such row exists.
  Future<Ticket?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Ticket>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Ticket]s in the list and returns the inserted rows.
  ///
  /// The returned [Ticket]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Ticket>> insert(
    _i1.DatabaseSession session,
    List<Ticket> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Ticket>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Ticket] and returns the inserted row.
  ///
  /// The returned [Ticket] will have its `id` field set.
  Future<Ticket> insertRow(
    _i1.DatabaseSession session,
    Ticket row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Ticket>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Ticket]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Ticket>> update(
    _i1.DatabaseSession session,
    List<Ticket> rows, {
    _i1.ColumnSelections<TicketTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Ticket>(
      rows,
      columns: columns?.call(Ticket.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Ticket]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Ticket> updateRow(
    _i1.DatabaseSession session,
    Ticket row, {
    _i1.ColumnSelections<TicketTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Ticket>(
      row,
      columns: columns?.call(Ticket.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Ticket] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Ticket?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<TicketUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Ticket>(
      id,
      columnValues: columnValues(Ticket.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Ticket]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Ticket>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<TicketUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<TicketTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TicketTable>? orderBy,
    _i1.OrderByListBuilder<TicketTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Ticket>(
      columnValues: columnValues(Ticket.t.updateTable),
      where: where(Ticket.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Ticket.t),
      orderByList: orderByList?.call(Ticket.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Ticket]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Ticket>> delete(
    _i1.DatabaseSession session,
    List<Ticket> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Ticket>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Ticket].
  Future<Ticket> deleteRow(
    _i1.DatabaseSession session,
    Ticket row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Ticket>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Ticket>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<TicketTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Ticket>(
      where: where(Ticket.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TicketTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Ticket>(
      where: where?.call(Ticket.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Ticket] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<TicketTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Ticket>(
      where: where(Ticket.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
