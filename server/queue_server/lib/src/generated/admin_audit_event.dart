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

/// NFR-5 / ADR-049: who changed a business's status, from what, to what, when.
abstract class AdminAuditEvent
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  AdminAuditEvent._({
    this.id,
    required this.actorUserId,
    required this.businessId,
    required this.action,
    this.fromValue,
    this.toValue,
    required this.at,
  });

  factory AdminAuditEvent({
    int? id,
    required int actorUserId,
    required int businessId,
    required String action,
    String? fromValue,
    String? toValue,
    required DateTime at,
  }) = _AdminAuditEventImpl;

  factory AdminAuditEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminAuditEvent(
      id: jsonSerialization['id'] as int?,
      actorUserId: jsonSerialization['actorUserId'] as int,
      businessId: jsonSerialization['businessId'] as int,
      action: jsonSerialization['action'] as String,
      fromValue: jsonSerialization['fromValue'] as String?,
      toValue: jsonSerialization['toValue'] as String?,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  static final t = AdminAuditEventTable();

  static const db = AdminAuditEventRepository._();

  @override
  int? id;

  int actorUserId;

  int businessId;

  /// e.g. set_business_status
  String action;

  String? fromValue;

  String? toValue;

  DateTime at;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [AdminAuditEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminAuditEvent copyWith({
    int? id,
    int? actorUserId,
    int? businessId,
    String? action,
    String? fromValue,
    String? toValue,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminAuditEvent',
      if (id != null) 'id': id,
      'actorUserId': actorUserId,
      'businessId': businessId,
      'action': action,
      if (fromValue != null) 'fromValue': fromValue,
      if (toValue != null) 'toValue': toValue,
      'at': at.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AdminAuditEventInclude include() {
    return AdminAuditEventInclude._();
  }

  static AdminAuditEventIncludeList includeList({
    _i1.WhereExpressionBuilder<AdminAuditEventTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AdminAuditEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AdminAuditEventTable>? orderByList,
    AdminAuditEventInclude? include,
  }) {
    return AdminAuditEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AdminAuditEvent.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(AdminAuditEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminAuditEventImpl extends AdminAuditEvent {
  _AdminAuditEventImpl({
    int? id,
    required int actorUserId,
    required int businessId,
    required String action,
    String? fromValue,
    String? toValue,
    required DateTime at,
  }) : super._(
         id: id,
         actorUserId: actorUserId,
         businessId: businessId,
         action: action,
         fromValue: fromValue,
         toValue: toValue,
         at: at,
       );

  /// Returns a shallow copy of this [AdminAuditEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminAuditEvent copyWith({
    Object? id = _Undefined,
    int? actorUserId,
    int? businessId,
    String? action,
    Object? fromValue = _Undefined,
    Object? toValue = _Undefined,
    DateTime? at,
  }) {
    return AdminAuditEvent(
      id: id is int? ? id : this.id,
      actorUserId: actorUserId ?? this.actorUserId,
      businessId: businessId ?? this.businessId,
      action: action ?? this.action,
      fromValue: fromValue is String? ? fromValue : this.fromValue,
      toValue: toValue is String? ? toValue : this.toValue,
      at: at ?? this.at,
    );
  }
}

class AdminAuditEventUpdateTable extends _i1.UpdateTable<AdminAuditEventTable> {
  AdminAuditEventUpdateTable(super.table);

  _i1.ColumnValue<int, int> actorUserId(int value) => _i1.ColumnValue(
    table.actorUserId,
    value,
  );

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<String, String> action(String value) => _i1.ColumnValue(
    table.action,
    value,
  );

  _i1.ColumnValue<String, String> fromValue(String? value) => _i1.ColumnValue(
    table.fromValue,
    value,
  );

  _i1.ColumnValue<String, String> toValue(String? value) => _i1.ColumnValue(
    table.toValue,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> at(DateTime value) => _i1.ColumnValue(
    table.at,
    value,
  );
}

class AdminAuditEventTable extends _i1.Table<int?> {
  AdminAuditEventTable({super.tableRelation})
    : super(tableName: 'admin_audit_event') {
    updateTable = AdminAuditEventUpdateTable(this);
    actorUserId = _i1.ColumnInt(
      'actorUserId',
      this,
    );
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    action = _i1.ColumnString(
      'action',
      this,
    );
    fromValue = _i1.ColumnString(
      'fromValue',
      this,
    );
    toValue = _i1.ColumnString(
      'toValue',
      this,
    );
    at = _i1.ColumnDateTime(
      'at',
      this,
    );
  }

  late final AdminAuditEventUpdateTable updateTable;

  late final _i1.ColumnInt actorUserId;

  late final _i1.ColumnInt businessId;

  /// e.g. set_business_status
  late final _i1.ColumnString action;

  late final _i1.ColumnString fromValue;

  late final _i1.ColumnString toValue;

  late final _i1.ColumnDateTime at;

  @override
  List<_i1.Column> get columns => [
    id,
    actorUserId,
    businessId,
    action,
    fromValue,
    toValue,
    at,
  ];
}

class AdminAuditEventInclude extends _i1.IncludeObject {
  AdminAuditEventInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => AdminAuditEvent.t;
}

class AdminAuditEventIncludeList extends _i1.IncludeList {
  AdminAuditEventIncludeList._({
    _i1.WhereExpressionBuilder<AdminAuditEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AdminAuditEvent.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => AdminAuditEvent.t;
}

class AdminAuditEventRepository {
  const AdminAuditEventRepository._();

  /// Returns a list of [AdminAuditEvent]s matching the given query parameters.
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
  Future<List<AdminAuditEvent>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AdminAuditEventTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AdminAuditEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AdminAuditEventTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AdminAuditEvent>(
      where: where?.call(AdminAuditEvent.t),
      orderBy: orderBy?.call(AdminAuditEvent.t),
      orderByList: orderByList?.call(AdminAuditEvent.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AdminAuditEvent] matching the given query parameters.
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
  Future<AdminAuditEvent?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AdminAuditEventTable>? where,
    int? offset,
    _i1.OrderByBuilder<AdminAuditEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AdminAuditEventTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AdminAuditEvent>(
      where: where?.call(AdminAuditEvent.t),
      orderBy: orderBy?.call(AdminAuditEvent.t),
      orderByList: orderByList?.call(AdminAuditEvent.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AdminAuditEvent] by its [id] or null if no such row exists.
  Future<AdminAuditEvent?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AdminAuditEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AdminAuditEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [AdminAuditEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<AdminAuditEvent>> insert(
    _i1.DatabaseSession session,
    List<AdminAuditEvent> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<AdminAuditEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [AdminAuditEvent] and returns the inserted row.
  ///
  /// The returned [AdminAuditEvent] will have its `id` field set.
  Future<AdminAuditEvent> insertRow(
    _i1.DatabaseSession session,
    AdminAuditEvent row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<AdminAuditEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [AdminAuditEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<AdminAuditEvent>> update(
    _i1.DatabaseSession session,
    List<AdminAuditEvent> rows, {
    _i1.ColumnSelections<AdminAuditEventTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<AdminAuditEvent>(
      rows,
      columns: columns?.call(AdminAuditEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AdminAuditEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AdminAuditEvent> updateRow(
    _i1.DatabaseSession session,
    AdminAuditEvent row, {
    _i1.ColumnSelections<AdminAuditEventTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<AdminAuditEvent>(
      row,
      columns: columns?.call(AdminAuditEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AdminAuditEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AdminAuditEvent?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<AdminAuditEventUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<AdminAuditEvent>(
      id,
      columnValues: columnValues(AdminAuditEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AdminAuditEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<AdminAuditEvent>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<AdminAuditEventUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<AdminAuditEventTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AdminAuditEventTable>? orderBy,
    _i1.OrderByListBuilder<AdminAuditEventTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<AdminAuditEvent>(
      columnValues: columnValues(AdminAuditEvent.t.updateTable),
      where: where(AdminAuditEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AdminAuditEvent.t),
      orderByList: orderByList?.call(AdminAuditEvent.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [AdminAuditEvent]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<AdminAuditEvent>> delete(
    _i1.DatabaseSession session,
    List<AdminAuditEvent> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<AdminAuditEvent>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [AdminAuditEvent].
  Future<AdminAuditEvent> deleteRow(
    _i1.DatabaseSession session,
    AdminAuditEvent row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AdminAuditEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<AdminAuditEvent>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AdminAuditEventTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<AdminAuditEvent>(
      where: where(AdminAuditEvent.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AdminAuditEventTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<AdminAuditEvent>(
      where: where?.call(AdminAuditEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AdminAuditEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AdminAuditEventTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AdminAuditEvent>(
      where: where(AdminAuditEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
