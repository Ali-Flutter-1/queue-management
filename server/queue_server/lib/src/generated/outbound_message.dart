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

/// FR-27 outbox (ADR-037): template type and values, never free text.
abstract class OutboundMessage
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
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

  static final t = OutboundMessageTable();

  static const db = OutboundMessageRepository._();

  @override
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

  @override
  _i1.Table<int?> get table => t;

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
  Map<String, dynamic> toJsonForProtocol() {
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

  static OutboundMessageInclude include() {
    return OutboundMessageInclude._();
  }

  static OutboundMessageIncludeList includeList({
    _i1.WhereExpressionBuilder<OutboundMessageTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<OutboundMessageTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<OutboundMessageTable>? orderByList,
    OutboundMessageInclude? include,
  }) {
    return OutboundMessageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OutboundMessage.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(OutboundMessage.t),
      include: include,
    );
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

class OutboundMessageUpdateTable extends _i1.UpdateTable<OutboundMessageTable> {
  OutboundMessageUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<int, int> branchId(int value) => _i1.ColumnValue(
    table.branchId,
    value,
  );

  _i1.ColumnValue<int, int> ticketId(int value) => _i1.ColumnValue(
    table.ticketId,
    value,
  );

  _i1.ColumnValue<int, int> tokenNo(int value) => _i1.ColumnValue(
    table.tokenNo,
    value,
  );

  _i1.ColumnValue<String, String> channel(String value) => _i1.ColumnValue(
    table.channel,
    value,
  );

  _i1.ColumnValue<String, String> type(String value) => _i1.ColumnValue(
    table.type,
    value,
  );

  _i1.ColumnValue<String, String> to(String? value) => _i1.ColumnValue(
    table.to,
    value,
  );

  _i1.ColumnValue<int, int> peopleAhead(int? value) => _i1.ColumnValue(
    table.peopleAhead,
    value,
  );

  _i1.ColumnValue<String, String> counterName(String? value) => _i1.ColumnValue(
    table.counterName,
    value,
  );

  _i1.ColumnValue<int, int> estimateMinMinutes(int? value) => _i1.ColumnValue(
    table.estimateMinMinutes,
    value,
  );

  _i1.ColumnValue<int, int> estimateMaxMinutes(int? value) => _i1.ColumnValue(
    table.estimateMaxMinutes,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class OutboundMessageTable extends _i1.Table<int?> {
  OutboundMessageTable({super.tableRelation})
    : super(tableName: 'outbound_message') {
    updateTable = OutboundMessageUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    branchId = _i1.ColumnInt(
      'branchId',
      this,
    );
    ticketId = _i1.ColumnInt(
      'ticketId',
      this,
    );
    tokenNo = _i1.ColumnInt(
      'tokenNo',
      this,
    );
    channel = _i1.ColumnString(
      'channel',
      this,
    );
    type = _i1.ColumnString(
      'type',
      this,
    );
    to = _i1.ColumnString(
      'to',
      this,
    );
    peopleAhead = _i1.ColumnInt(
      'peopleAhead',
      this,
    );
    counterName = _i1.ColumnString(
      'counterName',
      this,
    );
    estimateMinMinutes = _i1.ColumnInt(
      'estimateMinMinutes',
      this,
    );
    estimateMaxMinutes = _i1.ColumnInt(
      'estimateMaxMinutes',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final OutboundMessageUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt branchId;

  late final _i1.ColumnInt ticketId;

  late final _i1.ColumnInt tokenNo;

  /// PUSH | WHATSAPP | SMS
  late final _i1.ColumnString channel;

  /// CONFIRMED | NEAR_TURN | YOUR_TURN | DELAYED
  late final _i1.ColumnString type;

  /// Phone for WhatsApp/SMS; null for push.
  late final _i1.ColumnString to;

  late final _i1.ColumnInt peopleAhead;

  late final _i1.ColumnString counterName;

  late final _i1.ColumnInt estimateMinMinutes;

  late final _i1.ColumnInt estimateMaxMinutes;

  /// queued | sent | failed
  late final _i1.ColumnString status;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    branchId,
    ticketId,
    tokenNo,
    channel,
    type,
    to,
    peopleAhead,
    counterName,
    estimateMinMinutes,
    estimateMaxMinutes,
    status,
    createdAt,
  ];
}

class OutboundMessageInclude extends _i1.IncludeObject {
  OutboundMessageInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => OutboundMessage.t;
}

class OutboundMessageIncludeList extends _i1.IncludeList {
  OutboundMessageIncludeList._({
    _i1.WhereExpressionBuilder<OutboundMessageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OutboundMessage.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => OutboundMessage.t;
}

class OutboundMessageRepository {
  const OutboundMessageRepository._();

  /// Returns a list of [OutboundMessage]s matching the given query parameters.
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
  Future<List<OutboundMessage>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<OutboundMessageTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<OutboundMessageTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<OutboundMessageTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OutboundMessage>(
      where: where?.call(OutboundMessage.t),
      orderBy: orderBy?.call(OutboundMessage.t),
      orderByList: orderByList?.call(OutboundMessage.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [OutboundMessage] matching the given query parameters.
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
  Future<OutboundMessage?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<OutboundMessageTable>? where,
    int? offset,
    _i1.OrderByBuilder<OutboundMessageTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<OutboundMessageTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OutboundMessage>(
      where: where?.call(OutboundMessage.t),
      orderBy: orderBy?.call(OutboundMessage.t),
      orderByList: orderByList?.call(OutboundMessage.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OutboundMessage] by its [id] or null if no such row exists.
  Future<OutboundMessage?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OutboundMessage>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OutboundMessage]s in the list and returns the inserted rows.
  ///
  /// The returned [OutboundMessage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<OutboundMessage>> insert(
    _i1.DatabaseSession session,
    List<OutboundMessage> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<OutboundMessage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [OutboundMessage] and returns the inserted row.
  ///
  /// The returned [OutboundMessage] will have its `id` field set.
  Future<OutboundMessage> insertRow(
    _i1.DatabaseSession session,
    OutboundMessage row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<OutboundMessage>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [OutboundMessage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<OutboundMessage>> update(
    _i1.DatabaseSession session,
    List<OutboundMessage> rows, {
    _i1.ColumnSelections<OutboundMessageTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<OutboundMessage>(
      rows,
      columns: columns?.call(OutboundMessage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OutboundMessage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OutboundMessage> updateRow(
    _i1.DatabaseSession session,
    OutboundMessage row, {
    _i1.ColumnSelections<OutboundMessageTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<OutboundMessage>(
      row,
      columns: columns?.call(OutboundMessage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OutboundMessage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OutboundMessage?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<OutboundMessageUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<OutboundMessage>(
      id,
      columnValues: columnValues(OutboundMessage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OutboundMessage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<OutboundMessage>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<OutboundMessageUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<OutboundMessageTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<OutboundMessageTable>? orderBy,
    _i1.OrderByListBuilder<OutboundMessageTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<OutboundMessage>(
      columnValues: columnValues(OutboundMessage.t.updateTable),
      where: where(OutboundMessage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OutboundMessage.t),
      orderByList: orderByList?.call(OutboundMessage.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [OutboundMessage]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<OutboundMessage>> delete(
    _i1.DatabaseSession session,
    List<OutboundMessage> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<OutboundMessage>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [OutboundMessage].
  Future<OutboundMessage> deleteRow(
    _i1.DatabaseSession session,
    OutboundMessage row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OutboundMessage>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<OutboundMessage>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<OutboundMessageTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<OutboundMessage>(
      where: where(OutboundMessage.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<OutboundMessageTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<OutboundMessage>(
      where: where?.call(OutboundMessage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OutboundMessage] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<OutboundMessageTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OutboundMessage>(
      where: where(OutboundMessage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
