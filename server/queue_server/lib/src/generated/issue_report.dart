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

/// FR-36: a customer's report about one of their tickets.
abstract class IssueReport
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  IssueReport._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.ticketId,
    required this.tokenNo,
    required this.kind,
    this.serviceName,
    this.note,
    required this.createdAt,
  });

  factory IssueReport({
    int? id,
    required int businessId,
    required int branchId,
    required int ticketId,
    required int tokenNo,
    required String kind,
    String? serviceName,
    String? note,
    required DateTime createdAt,
  }) = _IssueReportImpl;

  factory IssueReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return IssueReport(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      tokenNo: jsonSerialization['tokenNo'] as int,
      kind: jsonSerialization['kind'] as String,
      serviceName: jsonSerialization['serviceName'] as String?,
      note: jsonSerialization['note'] as String?,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = IssueReportTable();

  static const db = IssueReportRepository._();

  @override
  int? id;

  int businessId;

  int branchId;

  int ticketId;

  int tokenNo;

  /// WRONG_WAIT | MISSED_TURN | OTHER
  String kind;

  String? serviceName;

  String? note;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [IssueReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  IssueReport copyWith({
    int? id,
    int? businessId,
    int? branchId,
    int? ticketId,
    int? tokenNo,
    String? kind,
    String? serviceName,
    String? note,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IssueReport',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'ticketId': ticketId,
      'tokenNo': tokenNo,
      'kind': kind,
      if (serviceName != null) 'serviceName': serviceName,
      if (note != null) 'note': note,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IssueReport',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'ticketId': ticketId,
      'tokenNo': tokenNo,
      'kind': kind,
      if (serviceName != null) 'serviceName': serviceName,
      if (note != null) 'note': note,
      'createdAt': createdAt.toJson(),
    };
  }

  static IssueReportInclude include() {
    return IssueReportInclude._();
  }

  static IssueReportIncludeList includeList({
    _i1.WhereExpressionBuilder<IssueReportTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<IssueReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<IssueReportTable>? orderByList,
    IssueReportInclude? include,
  }) {
    return IssueReportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IssueReport.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(IssueReport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IssueReportImpl extends IssueReport {
  _IssueReportImpl({
    int? id,
    required int businessId,
    required int branchId,
    required int ticketId,
    required int tokenNo,
    required String kind,
    String? serviceName,
    String? note,
    required DateTime createdAt,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         ticketId: ticketId,
         tokenNo: tokenNo,
         kind: kind,
         serviceName: serviceName,
         note: note,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [IssueReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  IssueReport copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    int? ticketId,
    int? tokenNo,
    String? kind,
    Object? serviceName = _Undefined,
    Object? note = _Undefined,
    DateTime? createdAt,
  }) {
    return IssueReport(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      ticketId: ticketId ?? this.ticketId,
      tokenNo: tokenNo ?? this.tokenNo,
      kind: kind ?? this.kind,
      serviceName: serviceName is String? ? serviceName : this.serviceName,
      note: note is String? ? note : this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class IssueReportUpdateTable extends _i1.UpdateTable<IssueReportTable> {
  IssueReportUpdateTable(super.table);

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

  _i1.ColumnValue<String, String> kind(String value) => _i1.ColumnValue(
    table.kind,
    value,
  );

  _i1.ColumnValue<String, String> serviceName(String? value) => _i1.ColumnValue(
    table.serviceName,
    value,
  );

  _i1.ColumnValue<String, String> note(String? value) => _i1.ColumnValue(
    table.note,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class IssueReportTable extends _i1.Table<int?> {
  IssueReportTable({super.tableRelation}) : super(tableName: 'issue_report') {
    updateTable = IssueReportUpdateTable(this);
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
    kind = _i1.ColumnString(
      'kind',
      this,
    );
    serviceName = _i1.ColumnString(
      'serviceName',
      this,
    );
    note = _i1.ColumnString(
      'note',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final IssueReportUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt branchId;

  late final _i1.ColumnInt ticketId;

  late final _i1.ColumnInt tokenNo;

  /// WRONG_WAIT | MISSED_TURN | OTHER
  late final _i1.ColumnString kind;

  late final _i1.ColumnString serviceName;

  late final _i1.ColumnString note;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    branchId,
    ticketId,
    tokenNo,
    kind,
    serviceName,
    note,
    createdAt,
  ];
}

class IssueReportInclude extends _i1.IncludeObject {
  IssueReportInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => IssueReport.t;
}

class IssueReportIncludeList extends _i1.IncludeList {
  IssueReportIncludeList._({
    _i1.WhereExpressionBuilder<IssueReportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(IssueReport.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => IssueReport.t;
}

class IssueReportRepository {
  const IssueReportRepository._();

  /// Returns a list of [IssueReport]s matching the given query parameters.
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
  Future<List<IssueReport>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<IssueReportTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<IssueReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<IssueReportTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<IssueReport>(
      where: where?.call(IssueReport.t),
      orderBy: orderBy?.call(IssueReport.t),
      orderByList: orderByList?.call(IssueReport.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [IssueReport] matching the given query parameters.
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
  Future<IssueReport?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<IssueReportTable>? where,
    int? offset,
    _i1.OrderByBuilder<IssueReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<IssueReportTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<IssueReport>(
      where: where?.call(IssueReport.t),
      orderBy: orderBy?.call(IssueReport.t),
      orderByList: orderByList?.call(IssueReport.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [IssueReport] by its [id] or null if no such row exists.
  Future<IssueReport?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<IssueReport>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [IssueReport]s in the list and returns the inserted rows.
  ///
  /// The returned [IssueReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<IssueReport>> insert(
    _i1.DatabaseSession session,
    List<IssueReport> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<IssueReport>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [IssueReport] and returns the inserted row.
  ///
  /// The returned [IssueReport] will have its `id` field set.
  Future<IssueReport> insertRow(
    _i1.DatabaseSession session,
    IssueReport row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<IssueReport>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [IssueReport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<IssueReport>> update(
    _i1.DatabaseSession session,
    List<IssueReport> rows, {
    _i1.ColumnSelections<IssueReportTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<IssueReport>(
      rows,
      columns: columns?.call(IssueReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [IssueReport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<IssueReport> updateRow(
    _i1.DatabaseSession session,
    IssueReport row, {
    _i1.ColumnSelections<IssueReportTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<IssueReport>(
      row,
      columns: columns?.call(IssueReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [IssueReport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<IssueReport?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<IssueReportUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<IssueReport>(
      id,
      columnValues: columnValues(IssueReport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [IssueReport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<IssueReport>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<IssueReportUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<IssueReportTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<IssueReportTable>? orderBy,
    _i1.OrderByListBuilder<IssueReportTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<IssueReport>(
      columnValues: columnValues(IssueReport.t.updateTable),
      where: where(IssueReport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IssueReport.t),
      orderByList: orderByList?.call(IssueReport.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [IssueReport]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<IssueReport>> delete(
    _i1.DatabaseSession session,
    List<IssueReport> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<IssueReport>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [IssueReport].
  Future<IssueReport> deleteRow(
    _i1.DatabaseSession session,
    IssueReport row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<IssueReport>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<IssueReport>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<IssueReportTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<IssueReport>(
      where: where(IssueReport.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<IssueReportTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<IssueReport>(
      where: where?.call(IssueReport.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [IssueReport] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<IssueReportTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<IssueReport>(
      where: where(IssueReport.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
