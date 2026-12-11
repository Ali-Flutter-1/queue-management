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

/// One stay of one patient in one bed. endedAt null = current.
abstract class BedAllocation
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  BedAllocation._({
    this.id,
    required this.businessId,
    required this.bedId,
    required this.ticketId,
    required this.startedAt,
    this.endedAt,
    required this.assignedBy,
  });

  factory BedAllocation({
    int? id,
    required int businessId,
    required int bedId,
    required int ticketId,
    required DateTime startedAt,
    DateTime? endedAt,
    required int assignedBy,
  }) = _BedAllocationImpl;

  factory BedAllocation.fromJson(Map<String, dynamic> jsonSerialization) {
    return BedAllocation(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      bedId: jsonSerialization['bedId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      startedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      assignedBy: jsonSerialization['assignedBy'] as int,
    );
  }

  static final t = BedAllocationTable();

  static const db = BedAllocationRepository._();

  @override
  int? id;

  int businessId;

  int bedId;

  int ticketId;

  DateTime startedAt;

  DateTime? endedAt;

  int assignedBy;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [BedAllocation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BedAllocation copyWith({
    int? id,
    int? businessId,
    int? bedId,
    int? ticketId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? assignedBy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BedAllocation',
      if (id != null) 'id': id,
      'businessId': businessId,
      'bedId': bedId,
      'ticketId': ticketId,
      'startedAt': startedAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'assignedBy': assignedBy,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BedAllocation',
      if (id != null) 'id': id,
      'businessId': businessId,
      'bedId': bedId,
      'ticketId': ticketId,
      'startedAt': startedAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
      'assignedBy': assignedBy,
    };
  }

  static BedAllocationInclude include() {
    return BedAllocationInclude._();
  }

  static BedAllocationIncludeList includeList({
    _i1.WhereExpressionBuilder<BedAllocationTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedAllocationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedAllocationTable>? orderByList,
    BedAllocationInclude? include,
  }) {
    return BedAllocationIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BedAllocation.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(BedAllocation.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedAllocationImpl extends BedAllocation {
  _BedAllocationImpl({
    int? id,
    required int businessId,
    required int bedId,
    required int ticketId,
    required DateTime startedAt,
    DateTime? endedAt,
    required int assignedBy,
  }) : super._(
         id: id,
         businessId: businessId,
         bedId: bedId,
         ticketId: ticketId,
         startedAt: startedAt,
         endedAt: endedAt,
         assignedBy: assignedBy,
       );

  /// Returns a shallow copy of this [BedAllocation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BedAllocation copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? bedId,
    int? ticketId,
    DateTime? startedAt,
    Object? endedAt = _Undefined,
    int? assignedBy,
  }) {
    return BedAllocation(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      bedId: bedId ?? this.bedId,
      ticketId: ticketId ?? this.ticketId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt is DateTime? ? endedAt : this.endedAt,
      assignedBy: assignedBy ?? this.assignedBy,
    );
  }
}

class BedAllocationUpdateTable extends _i1.UpdateTable<BedAllocationTable> {
  BedAllocationUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<int, int> bedId(int value) => _i1.ColumnValue(
    table.bedId,
    value,
  );

  _i1.ColumnValue<int, int> ticketId(int value) => _i1.ColumnValue(
    table.ticketId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> startedAt(DateTime value) =>
      _i1.ColumnValue(
        table.startedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> endedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.endedAt,
        value,
      );

  _i1.ColumnValue<int, int> assignedBy(int value) => _i1.ColumnValue(
    table.assignedBy,
    value,
  );
}

class BedAllocationTable extends _i1.Table<int?> {
  BedAllocationTable({super.tableRelation})
    : super(tableName: 'bed_allocation') {
    updateTable = BedAllocationUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    bedId = _i1.ColumnInt(
      'bedId',
      this,
    );
    ticketId = _i1.ColumnInt(
      'ticketId',
      this,
    );
    startedAt = _i1.ColumnDateTime(
      'startedAt',
      this,
    );
    endedAt = _i1.ColumnDateTime(
      'endedAt',
      this,
    );
    assignedBy = _i1.ColumnInt(
      'assignedBy',
      this,
    );
  }

  late final BedAllocationUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt bedId;

  late final _i1.ColumnInt ticketId;

  late final _i1.ColumnDateTime startedAt;

  late final _i1.ColumnDateTime endedAt;

  late final _i1.ColumnInt assignedBy;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    bedId,
    ticketId,
    startedAt,
    endedAt,
    assignedBy,
  ];
}

class BedAllocationInclude extends _i1.IncludeObject {
  BedAllocationInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => BedAllocation.t;
}

class BedAllocationIncludeList extends _i1.IncludeList {
  BedAllocationIncludeList._({
    _i1.WhereExpressionBuilder<BedAllocationTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(BedAllocation.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => BedAllocation.t;
}

class BedAllocationRepository {
  const BedAllocationRepository._();

  /// Returns a list of [BedAllocation]s matching the given query parameters.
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
  Future<List<BedAllocation>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedAllocationTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedAllocationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedAllocationTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<BedAllocation>(
      where: where?.call(BedAllocation.t),
      orderBy: orderBy?.call(BedAllocation.t),
      orderByList: orderByList?.call(BedAllocation.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [BedAllocation] matching the given query parameters.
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
  Future<BedAllocation?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedAllocationTable>? where,
    int? offset,
    _i1.OrderByBuilder<BedAllocationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedAllocationTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<BedAllocation>(
      where: where?.call(BedAllocation.t),
      orderBy: orderBy?.call(BedAllocation.t),
      orderByList: orderByList?.call(BedAllocation.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [BedAllocation] by its [id] or null if no such row exists.
  Future<BedAllocation?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<BedAllocation>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [BedAllocation]s in the list and returns the inserted rows.
  ///
  /// The returned [BedAllocation]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<BedAllocation>> insert(
    _i1.DatabaseSession session,
    List<BedAllocation> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<BedAllocation>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [BedAllocation] and returns the inserted row.
  ///
  /// The returned [BedAllocation] will have its `id` field set.
  Future<BedAllocation> insertRow(
    _i1.DatabaseSession session,
    BedAllocation row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<BedAllocation>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [BedAllocation]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<BedAllocation>> update(
    _i1.DatabaseSession session,
    List<BedAllocation> rows, {
    _i1.ColumnSelections<BedAllocationTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<BedAllocation>(
      rows,
      columns: columns?.call(BedAllocation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BedAllocation]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<BedAllocation> updateRow(
    _i1.DatabaseSession session,
    BedAllocation row, {
    _i1.ColumnSelections<BedAllocationTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<BedAllocation>(
      row,
      columns: columns?.call(BedAllocation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BedAllocation] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<BedAllocation?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<BedAllocationUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<BedAllocation>(
      id,
      columnValues: columnValues(BedAllocation.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [BedAllocation]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<BedAllocation>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<BedAllocationUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<BedAllocationTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedAllocationTable>? orderBy,
    _i1.OrderByListBuilder<BedAllocationTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<BedAllocation>(
      columnValues: columnValues(BedAllocation.t.updateTable),
      where: where(BedAllocation.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BedAllocation.t),
      orderByList: orderByList?.call(BedAllocation.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [BedAllocation]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<BedAllocation>> delete(
    _i1.DatabaseSession session,
    List<BedAllocation> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<BedAllocation>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [BedAllocation].
  Future<BedAllocation> deleteRow(
    _i1.DatabaseSession session,
    BedAllocation row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<BedAllocation>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<BedAllocation>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BedAllocationTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<BedAllocation>(
      where: where(BedAllocation.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedAllocationTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<BedAllocation>(
      where: where?.call(BedAllocation.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [BedAllocation] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BedAllocationTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<BedAllocation>(
      where: where(BedAllocation.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
