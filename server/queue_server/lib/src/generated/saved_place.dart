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

/// FR-33: a customer's bookmarked branch.
abstract class SavedPlace
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  SavedPlace._({
    this.id,
    required this.userId,
    required this.branchId,
    required this.createdAt,
  });

  factory SavedPlace({
    int? id,
    required int userId,
    required int branchId,
    required DateTime createdAt,
  }) = _SavedPlaceImpl;

  factory SavedPlace.fromJson(Map<String, dynamic> jsonSerialization) {
    return SavedPlace(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = SavedPlaceTable();

  static const db = SavedPlaceRepository._();

  @override
  int? id;

  int userId;

  int branchId;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [SavedPlace]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SavedPlace copyWith({
    int? id,
    int? userId,
    int? branchId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SavedPlace',
      if (id != null) 'id': id,
      'userId': userId,
      'branchId': branchId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static SavedPlaceInclude include() {
    return SavedPlaceInclude._();
  }

  static SavedPlaceIncludeList includeList({
    _i1.WhereExpressionBuilder<SavedPlaceTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<SavedPlaceTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<SavedPlaceTable>? orderByList,
    SavedPlaceInclude? include,
  }) {
    return SavedPlaceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SavedPlace.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(SavedPlace.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SavedPlaceImpl extends SavedPlace {
  _SavedPlaceImpl({
    int? id,
    required int userId,
    required int branchId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         userId: userId,
         branchId: branchId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SavedPlace]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SavedPlace copyWith({
    Object? id = _Undefined,
    int? userId,
    int? branchId,
    DateTime? createdAt,
  }) {
    return SavedPlace(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      branchId: branchId ?? this.branchId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SavedPlaceUpdateTable extends _i1.UpdateTable<SavedPlaceTable> {
  SavedPlaceUpdateTable(super.table);

  _i1.ColumnValue<int, int> userId(int value) => _i1.ColumnValue(
    table.userId,
    value,
  );

  _i1.ColumnValue<int, int> branchId(int value) => _i1.ColumnValue(
    table.branchId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class SavedPlaceTable extends _i1.Table<int?> {
  SavedPlaceTable({super.tableRelation}) : super(tableName: 'saved_place') {
    updateTable = SavedPlaceUpdateTable(this);
    userId = _i1.ColumnInt(
      'userId',
      this,
    );
    branchId = _i1.ColumnInt(
      'branchId',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final SavedPlaceUpdateTable updateTable;

  late final _i1.ColumnInt userId;

  late final _i1.ColumnInt branchId;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    userId,
    branchId,
    createdAt,
  ];
}

class SavedPlaceInclude extends _i1.IncludeObject {
  SavedPlaceInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => SavedPlace.t;
}

class SavedPlaceIncludeList extends _i1.IncludeList {
  SavedPlaceIncludeList._({
    _i1.WhereExpressionBuilder<SavedPlaceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SavedPlace.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => SavedPlace.t;
}

class SavedPlaceRepository {
  const SavedPlaceRepository._();

  /// Returns a list of [SavedPlace]s matching the given query parameters.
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
  Future<List<SavedPlace>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<SavedPlaceTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<SavedPlaceTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<SavedPlaceTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SavedPlace>(
      where: where?.call(SavedPlace.t),
      orderBy: orderBy?.call(SavedPlace.t),
      orderByList: orderByList?.call(SavedPlace.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [SavedPlace] matching the given query parameters.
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
  Future<SavedPlace?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<SavedPlaceTable>? where,
    int? offset,
    _i1.OrderByBuilder<SavedPlaceTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<SavedPlaceTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SavedPlace>(
      where: where?.call(SavedPlace.t),
      orderBy: orderBy?.call(SavedPlace.t),
      orderByList: orderByList?.call(SavedPlace.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SavedPlace] by its [id] or null if no such row exists.
  Future<SavedPlace?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SavedPlace>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SavedPlace]s in the list and returns the inserted rows.
  ///
  /// The returned [SavedPlace]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<SavedPlace>> insert(
    _i1.DatabaseSession session,
    List<SavedPlace> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<SavedPlace>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [SavedPlace] and returns the inserted row.
  ///
  /// The returned [SavedPlace] will have its `id` field set.
  Future<SavedPlace> insertRow(
    _i1.DatabaseSession session,
    SavedPlace row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<SavedPlace>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [SavedPlace]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<SavedPlace>> update(
    _i1.DatabaseSession session,
    List<SavedPlace> rows, {
    _i1.ColumnSelections<SavedPlaceTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<SavedPlace>(
      rows,
      columns: columns?.call(SavedPlace.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SavedPlace]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SavedPlace> updateRow(
    _i1.DatabaseSession session,
    SavedPlace row, {
    _i1.ColumnSelections<SavedPlaceTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<SavedPlace>(
      row,
      columns: columns?.call(SavedPlace.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SavedPlace] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SavedPlace?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<SavedPlaceUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<SavedPlace>(
      id,
      columnValues: columnValues(SavedPlace.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SavedPlace]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<SavedPlace>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<SavedPlaceUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<SavedPlaceTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<SavedPlaceTable>? orderBy,
    _i1.OrderByListBuilder<SavedPlaceTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<SavedPlace>(
      columnValues: columnValues(SavedPlace.t.updateTable),
      where: where(SavedPlace.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SavedPlace.t),
      orderByList: orderByList?.call(SavedPlace.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [SavedPlace]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<SavedPlace>> delete(
    _i1.DatabaseSession session,
    List<SavedPlace> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<SavedPlace>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [SavedPlace].
  Future<SavedPlace> deleteRow(
    _i1.DatabaseSession session,
    SavedPlace row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SavedPlace>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<SavedPlace>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<SavedPlaceTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<SavedPlace>(
      where: where(SavedPlace.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<SavedPlaceTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<SavedPlace>(
      where: where?.call(SavedPlace.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SavedPlace] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<SavedPlaceTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SavedPlace>(
      where: where(SavedPlace.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
