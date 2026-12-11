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

abstract class Ward implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Ward._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.type,
  });

  factory Ward({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required String type,
  }) = _WardImpl;

  factory Ward.fromJson(Map<String, dynamic> jsonSerialization) {
    return Ward(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      name: jsonSerialization['name'] as String,
      type: jsonSerialization['type'] as String,
    );
  }

  static final t = WardTable();

  static const db = WardRepository._();

  @override
  int? id;

  int businessId;

  int branchId;

  String name;

  /// general | icu | emergency | maternity | pediatric | other
  String type;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Ward]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Ward copyWith({
    int? id,
    int? businessId,
    int? branchId,
    String? name,
    String? type,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Ward',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'name': name,
      'type': type,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Ward',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'name': name,
      'type': type,
    };
  }

  static WardInclude include() {
    return WardInclude._();
  }

  static WardIncludeList includeList({
    _i1.WhereExpressionBuilder<WardTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<WardTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<WardTable>? orderByList,
    WardInclude? include,
  }) {
    return WardIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Ward.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Ward.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WardImpl extends Ward {
  _WardImpl({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required String type,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         name: name,
         type: type,
       );

  /// Returns a shallow copy of this [Ward]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Ward copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    String? name,
    String? type,
  }) {
    return Ward(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      name: name ?? this.name,
      type: type ?? this.type,
    );
  }
}

class WardUpdateTable extends _i1.UpdateTable<WardTable> {
  WardUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<int, int> branchId(int value) => _i1.ColumnValue(
    table.branchId,
    value,
  );

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> type(String value) => _i1.ColumnValue(
    table.type,
    value,
  );
}

class WardTable extends _i1.Table<int?> {
  WardTable({super.tableRelation}) : super(tableName: 'ward') {
    updateTable = WardUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    branchId = _i1.ColumnInt(
      'branchId',
      this,
    );
    name = _i1.ColumnString(
      'name',
      this,
    );
    type = _i1.ColumnString(
      'type',
      this,
    );
  }

  late final WardUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt branchId;

  late final _i1.ColumnString name;

  /// general | icu | emergency | maternity | pediatric | other
  late final _i1.ColumnString type;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    branchId,
    name,
    type,
  ];
}

class WardInclude extends _i1.IncludeObject {
  WardInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Ward.t;
}

class WardIncludeList extends _i1.IncludeList {
  WardIncludeList._({
    _i1.WhereExpressionBuilder<WardTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Ward.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Ward.t;
}

class WardRepository {
  const WardRepository._();

  /// Returns a list of [Ward]s matching the given query parameters.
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
  Future<List<Ward>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<WardTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<WardTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<WardTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Ward>(
      where: where?.call(Ward.t),
      orderBy: orderBy?.call(Ward.t),
      orderByList: orderByList?.call(Ward.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Ward] matching the given query parameters.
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
  Future<Ward?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<WardTable>? where,
    int? offset,
    _i1.OrderByBuilder<WardTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<WardTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Ward>(
      where: where?.call(Ward.t),
      orderBy: orderBy?.call(Ward.t),
      orderByList: orderByList?.call(Ward.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Ward] by its [id] or null if no such row exists.
  Future<Ward?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Ward>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Ward]s in the list and returns the inserted rows.
  ///
  /// The returned [Ward]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Ward>> insert(
    _i1.DatabaseSession session,
    List<Ward> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Ward>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Ward] and returns the inserted row.
  ///
  /// The returned [Ward] will have its `id` field set.
  Future<Ward> insertRow(
    _i1.DatabaseSession session,
    Ward row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Ward>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Ward]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Ward>> update(
    _i1.DatabaseSession session,
    List<Ward> rows, {
    _i1.ColumnSelections<WardTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Ward>(
      rows,
      columns: columns?.call(Ward.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Ward]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Ward> updateRow(
    _i1.DatabaseSession session,
    Ward row, {
    _i1.ColumnSelections<WardTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Ward>(
      row,
      columns: columns?.call(Ward.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Ward] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Ward?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<WardUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Ward>(
      id,
      columnValues: columnValues(Ward.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Ward]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Ward>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<WardUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<WardTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<WardTable>? orderBy,
    _i1.OrderByListBuilder<WardTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Ward>(
      columnValues: columnValues(Ward.t.updateTable),
      where: where(Ward.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Ward.t),
      orderByList: orderByList?.call(Ward.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Ward]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Ward>> delete(
    _i1.DatabaseSession session,
    List<Ward> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Ward>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Ward].
  Future<Ward> deleteRow(
    _i1.DatabaseSession session,
    Ward row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Ward>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Ward>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<WardTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Ward>(
      where: where(Ward.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<WardTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Ward>(
      where: where?.call(Ward.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Ward] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<WardTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Ward>(
      where: where(Ward.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
