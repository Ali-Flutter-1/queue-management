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

/// A fixed-window request counter (ADR-050), e.g. OTP requests per IP.
/// Rows older than a day are deleted by the minutely job.
abstract class RateBucket
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  RateBucket._({
    this.id,
    required this.key,
    required this.windowStart,
    required this.hits,
  });

  factory RateBucket({
    int? id,
    required String key,
    required DateTime windowStart,
    required int hits,
  }) = _RateBucketImpl;

  factory RateBucket.fromJson(Map<String, dynamic> jsonSerialization) {
    return RateBucket(
      id: jsonSerialization['id'] as int?,
      key: jsonSerialization['key'] as String,
      windowStart: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['windowStart'],
      ),
      hits: jsonSerialization['hits'] as int,
    );
  }

  static final t = RateBucketTable();

  static const db = RateBucketRepository._();

  @override
  int? id;

  String key;

  DateTime windowStart;

  int hits;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [RateBucket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RateBucket copyWith({
    int? id,
    String? key,
    DateTime? windowStart,
    int? hits,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RateBucket',
      if (id != null) 'id': id,
      'key': key,
      'windowStart': windowStart.toJson(),
      'hits': hits,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static RateBucketInclude include() {
    return RateBucketInclude._();
  }

  static RateBucketIncludeList includeList({
    _i1.WhereExpressionBuilder<RateBucketTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<RateBucketTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<RateBucketTable>? orderByList,
    RateBucketInclude? include,
  }) {
    return RateBucketIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RateBucket.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(RateBucket.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RateBucketImpl extends RateBucket {
  _RateBucketImpl({
    int? id,
    required String key,
    required DateTime windowStart,
    required int hits,
  }) : super._(
         id: id,
         key: key,
         windowStart: windowStart,
         hits: hits,
       );

  /// Returns a shallow copy of this [RateBucket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RateBucket copyWith({
    Object? id = _Undefined,
    String? key,
    DateTime? windowStart,
    int? hits,
  }) {
    return RateBucket(
      id: id is int? ? id : this.id,
      key: key ?? this.key,
      windowStart: windowStart ?? this.windowStart,
      hits: hits ?? this.hits,
    );
  }
}

class RateBucketUpdateTable extends _i1.UpdateTable<RateBucketTable> {
  RateBucketUpdateTable(super.table);

  _i1.ColumnValue<String, String> key(String value) => _i1.ColumnValue(
    table.key,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> windowStart(DateTime value) =>
      _i1.ColumnValue(
        table.windowStart,
        value,
      );

  _i1.ColumnValue<int, int> hits(int value) => _i1.ColumnValue(
    table.hits,
    value,
  );
}

class RateBucketTable extends _i1.Table<int?> {
  RateBucketTable({super.tableRelation}) : super(tableName: 'rate_bucket') {
    updateTable = RateBucketUpdateTable(this);
    key = _i1.ColumnString(
      'key',
      this,
    );
    windowStart = _i1.ColumnDateTime(
      'windowStart',
      this,
    );
    hits = _i1.ColumnInt(
      'hits',
      this,
    );
  }

  late final RateBucketUpdateTable updateTable;

  late final _i1.ColumnString key;

  late final _i1.ColumnDateTime windowStart;

  late final _i1.ColumnInt hits;

  @override
  List<_i1.Column> get columns => [
    id,
    key,
    windowStart,
    hits,
  ];
}

class RateBucketInclude extends _i1.IncludeObject {
  RateBucketInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => RateBucket.t;
}

class RateBucketIncludeList extends _i1.IncludeList {
  RateBucketIncludeList._({
    _i1.WhereExpressionBuilder<RateBucketTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RateBucket.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => RateBucket.t;
}

class RateBucketRepository {
  const RateBucketRepository._();

  /// Returns a list of [RateBucket]s matching the given query parameters.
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
  Future<List<RateBucket>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<RateBucketTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<RateBucketTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<RateBucketTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RateBucket>(
      where: where?.call(RateBucket.t),
      orderBy: orderBy?.call(RateBucket.t),
      orderByList: orderByList?.call(RateBucket.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [RateBucket] matching the given query parameters.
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
  Future<RateBucket?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<RateBucketTable>? where,
    int? offset,
    _i1.OrderByBuilder<RateBucketTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<RateBucketTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RateBucket>(
      where: where?.call(RateBucket.t),
      orderBy: orderBy?.call(RateBucket.t),
      orderByList: orderByList?.call(RateBucket.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RateBucket] by its [id] or null if no such row exists.
  Future<RateBucket?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RateBucket>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RateBucket]s in the list and returns the inserted rows.
  ///
  /// The returned [RateBucket]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<RateBucket>> insert(
    _i1.DatabaseSession session,
    List<RateBucket> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<RateBucket>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [RateBucket] and returns the inserted row.
  ///
  /// The returned [RateBucket] will have its `id` field set.
  Future<RateBucket> insertRow(
    _i1.DatabaseSession session,
    RateBucket row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<RateBucket>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [RateBucket]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<RateBucket>> update(
    _i1.DatabaseSession session,
    List<RateBucket> rows, {
    _i1.ColumnSelections<RateBucketTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<RateBucket>(
      rows,
      columns: columns?.call(RateBucket.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RateBucket]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RateBucket> updateRow(
    _i1.DatabaseSession session,
    RateBucket row, {
    _i1.ColumnSelections<RateBucketTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<RateBucket>(
      row,
      columns: columns?.call(RateBucket.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RateBucket] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RateBucket?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<RateBucketUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<RateBucket>(
      id,
      columnValues: columnValues(RateBucket.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RateBucket]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<RateBucket>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<RateBucketUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<RateBucketTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<RateBucketTable>? orderBy,
    _i1.OrderByListBuilder<RateBucketTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<RateBucket>(
      columnValues: columnValues(RateBucket.t.updateTable),
      where: where(RateBucket.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RateBucket.t),
      orderByList: orderByList?.call(RateBucket.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [RateBucket]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<RateBucket>> delete(
    _i1.DatabaseSession session,
    List<RateBucket> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<RateBucket>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [RateBucket].
  Future<RateBucket> deleteRow(
    _i1.DatabaseSession session,
    RateBucket row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RateBucket>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<RateBucket>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<RateBucketTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<RateBucket>(
      where: where(RateBucket.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<RateBucketTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<RateBucket>(
      where: where?.call(RateBucket.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RateBucket] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<RateBucketTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RateBucket>(
      where: where(RateBucket.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
