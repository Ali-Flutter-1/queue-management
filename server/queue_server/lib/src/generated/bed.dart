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

abstract class Bed implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Bed._({
    this.id,
    required this.businessId,
    required this.wardId,
    required this.label,
    required this.status,
    this.reservedForTicketId,
  });

  factory Bed({
    int? id,
    required int businessId,
    required int wardId,
    required String label,
    required String status,
    int? reservedForTicketId,
  }) = _BedImpl;

  factory Bed.fromJson(Map<String, dynamic> jsonSerialization) {
    return Bed(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      wardId: jsonSerialization['wardId'] as int,
      label: jsonSerialization['label'] as String,
      status: jsonSerialization['status'] as String,
      reservedForTicketId: jsonSerialization['reservedForTicketId'] as int?,
    );
  }

  static final t = BedTable();

  static const db = BedRepository._();

  @override
  int? id;

  int businessId;

  int wardId;

  String label;

  /// AVAILABLE | RESERVED | OCCUPIED | CLEANING | MAINTENANCE
  String status;

  /// RESERVED: the patient (ticket) it is held for (ADR-030).
  int? reservedForTicketId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Bed]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Bed copyWith({
    int? id,
    int? businessId,
    int? wardId,
    String? label,
    String? status,
    int? reservedForTicketId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Bed',
      if (id != null) 'id': id,
      'businessId': businessId,
      'wardId': wardId,
      'label': label,
      'status': status,
      if (reservedForTicketId != null)
        'reservedForTicketId': reservedForTicketId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Bed',
      if (id != null) 'id': id,
      'businessId': businessId,
      'wardId': wardId,
      'label': label,
      'status': status,
      if (reservedForTicketId != null)
        'reservedForTicketId': reservedForTicketId,
    };
  }

  static BedInclude include() {
    return BedInclude._();
  }

  static BedIncludeList includeList({
    _i1.WhereExpressionBuilder<BedTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedTable>? orderByList,
    BedInclude? include,
  }) {
    return BedIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Bed.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Bed.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedImpl extends Bed {
  _BedImpl({
    int? id,
    required int businessId,
    required int wardId,
    required String label,
    required String status,
    int? reservedForTicketId,
  }) : super._(
         id: id,
         businessId: businessId,
         wardId: wardId,
         label: label,
         status: status,
         reservedForTicketId: reservedForTicketId,
       );

  /// Returns a shallow copy of this [Bed]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Bed copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? wardId,
    String? label,
    String? status,
    Object? reservedForTicketId = _Undefined,
  }) {
    return Bed(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      wardId: wardId ?? this.wardId,
      label: label ?? this.label,
      status: status ?? this.status,
      reservedForTicketId: reservedForTicketId is int?
          ? reservedForTicketId
          : this.reservedForTicketId,
    );
  }
}

class BedUpdateTable extends _i1.UpdateTable<BedTable> {
  BedUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<int, int> wardId(int value) => _i1.ColumnValue(
    table.wardId,
    value,
  );

  _i1.ColumnValue<String, String> label(String value) => _i1.ColumnValue(
    table.label,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<int, int> reservedForTicketId(int? value) => _i1.ColumnValue(
    table.reservedForTicketId,
    value,
  );
}

class BedTable extends _i1.Table<int?> {
  BedTable({super.tableRelation}) : super(tableName: 'bed') {
    updateTable = BedUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    wardId = _i1.ColumnInt(
      'wardId',
      this,
    );
    label = _i1.ColumnString(
      'label',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    reservedForTicketId = _i1.ColumnInt(
      'reservedForTicketId',
      this,
    );
  }

  late final BedUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt wardId;

  late final _i1.ColumnString label;

  /// AVAILABLE | RESERVED | OCCUPIED | CLEANING | MAINTENANCE
  late final _i1.ColumnString status;

  /// RESERVED: the patient (ticket) it is held for (ADR-030).
  late final _i1.ColumnInt reservedForTicketId;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    wardId,
    label,
    status,
    reservedForTicketId,
  ];
}

class BedInclude extends _i1.IncludeObject {
  BedInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Bed.t;
}

class BedIncludeList extends _i1.IncludeList {
  BedIncludeList._({
    _i1.WhereExpressionBuilder<BedTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Bed.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Bed.t;
}

class BedRepository {
  const BedRepository._();

  /// Returns a list of [Bed]s matching the given query parameters.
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
  Future<List<Bed>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Bed>(
      where: where?.call(Bed.t),
      orderBy: orderBy?.call(Bed.t),
      orderByList: orderByList?.call(Bed.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Bed] matching the given query parameters.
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
  Future<Bed?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedTable>? where,
    int? offset,
    _i1.OrderByBuilder<BedTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Bed>(
      where: where?.call(Bed.t),
      orderBy: orderBy?.call(Bed.t),
      orderByList: orderByList?.call(Bed.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Bed] by its [id] or null if no such row exists.
  Future<Bed?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Bed>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Bed]s in the list and returns the inserted rows.
  ///
  /// The returned [Bed]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Bed>> insert(
    _i1.DatabaseSession session,
    List<Bed> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Bed>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Bed] and returns the inserted row.
  ///
  /// The returned [Bed] will have its `id` field set.
  Future<Bed> insertRow(
    _i1.DatabaseSession session,
    Bed row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Bed>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Bed]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Bed>> update(
    _i1.DatabaseSession session,
    List<Bed> rows, {
    _i1.ColumnSelections<BedTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Bed>(
      rows,
      columns: columns?.call(Bed.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Bed]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Bed> updateRow(
    _i1.DatabaseSession session,
    Bed row, {
    _i1.ColumnSelections<BedTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Bed>(
      row,
      columns: columns?.call(Bed.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Bed] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Bed?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<BedUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Bed>(
      id,
      columnValues: columnValues(Bed.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Bed]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Bed>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<BedUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<BedTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedTable>? orderBy,
    _i1.OrderByListBuilder<BedTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Bed>(
      columnValues: columnValues(Bed.t.updateTable),
      where: where(Bed.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Bed.t),
      orderByList: orderByList?.call(Bed.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Bed]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Bed>> delete(
    _i1.DatabaseSession session,
    List<Bed> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Bed>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Bed].
  Future<Bed> deleteRow(
    _i1.DatabaseSession session,
    Bed row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Bed>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Bed>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BedTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Bed>(
      where: where(Bed.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Bed>(
      where: where?.call(Bed.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Bed] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BedTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Bed>(
      where: where(Bed.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
