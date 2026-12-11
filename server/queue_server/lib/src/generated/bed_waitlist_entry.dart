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

/// FR-21: a patient waiting for a bed in one ward.
abstract class BedWaitlistEntry
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  BedWaitlistEntry._({
    this.id,
    required this.businessId,
    required this.wardId,
    required this.ticketId,
    required this.addedAt,
    required this.status,
    this.offeredBedId,
  });

  factory BedWaitlistEntry({
    int? id,
    required int businessId,
    required int wardId,
    required int ticketId,
    required DateTime addedAt,
    required String status,
    int? offeredBedId,
  }) = _BedWaitlistEntryImpl;

  factory BedWaitlistEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return BedWaitlistEntry(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      wardId: jsonSerialization['wardId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
      status: jsonSerialization['status'] as String,
      offeredBedId: jsonSerialization['offeredBedId'] as int?,
    );
  }

  static final t = BedWaitlistEntryTable();

  static const db = BedWaitlistEntryRepository._();

  @override
  int? id;

  int businessId;

  int wardId;

  int ticketId;

  DateTime addedAt;

  /// waiting | offered | done | cancelled
  String status;

  int? offeredBedId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [BedWaitlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BedWaitlistEntry copyWith({
    int? id,
    int? businessId,
    int? wardId,
    int? ticketId,
    DateTime? addedAt,
    String? status,
    int? offeredBedId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BedWaitlistEntry',
      if (id != null) 'id': id,
      'businessId': businessId,
      'wardId': wardId,
      'ticketId': ticketId,
      'addedAt': addedAt.toJson(),
      'status': status,
      if (offeredBedId != null) 'offeredBedId': offeredBedId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BedWaitlistEntry',
      if (id != null) 'id': id,
      'businessId': businessId,
      'wardId': wardId,
      'ticketId': ticketId,
      'addedAt': addedAt.toJson(),
      'status': status,
      if (offeredBedId != null) 'offeredBedId': offeredBedId,
    };
  }

  static BedWaitlistEntryInclude include() {
    return BedWaitlistEntryInclude._();
  }

  static BedWaitlistEntryIncludeList includeList({
    _i1.WhereExpressionBuilder<BedWaitlistEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedWaitlistEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedWaitlistEntryTable>? orderByList,
    BedWaitlistEntryInclude? include,
  }) {
    return BedWaitlistEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BedWaitlistEntry.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(BedWaitlistEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BedWaitlistEntryImpl extends BedWaitlistEntry {
  _BedWaitlistEntryImpl({
    int? id,
    required int businessId,
    required int wardId,
    required int ticketId,
    required DateTime addedAt,
    required String status,
    int? offeredBedId,
  }) : super._(
         id: id,
         businessId: businessId,
         wardId: wardId,
         ticketId: ticketId,
         addedAt: addedAt,
         status: status,
         offeredBedId: offeredBedId,
       );

  /// Returns a shallow copy of this [BedWaitlistEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BedWaitlistEntry copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? wardId,
    int? ticketId,
    DateTime? addedAt,
    String? status,
    Object? offeredBedId = _Undefined,
  }) {
    return BedWaitlistEntry(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      wardId: wardId ?? this.wardId,
      ticketId: ticketId ?? this.ticketId,
      addedAt: addedAt ?? this.addedAt,
      status: status ?? this.status,
      offeredBedId: offeredBedId is int? ? offeredBedId : this.offeredBedId,
    );
  }
}

class BedWaitlistEntryUpdateTable
    extends _i1.UpdateTable<BedWaitlistEntryTable> {
  BedWaitlistEntryUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<int, int> wardId(int value) => _i1.ColumnValue(
    table.wardId,
    value,
  );

  _i1.ColumnValue<int, int> ticketId(int value) => _i1.ColumnValue(
    table.ticketId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> addedAt(DateTime value) =>
      _i1.ColumnValue(
        table.addedAt,
        value,
      );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<int, int> offeredBedId(int? value) => _i1.ColumnValue(
    table.offeredBedId,
    value,
  );
}

class BedWaitlistEntryTable extends _i1.Table<int?> {
  BedWaitlistEntryTable({super.tableRelation})
    : super(tableName: 'bed_waitlist_entry') {
    updateTable = BedWaitlistEntryUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    wardId = _i1.ColumnInt(
      'wardId',
      this,
    );
    ticketId = _i1.ColumnInt(
      'ticketId',
      this,
    );
    addedAt = _i1.ColumnDateTime(
      'addedAt',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    offeredBedId = _i1.ColumnInt(
      'offeredBedId',
      this,
    );
  }

  late final BedWaitlistEntryUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt wardId;

  late final _i1.ColumnInt ticketId;

  late final _i1.ColumnDateTime addedAt;

  /// waiting | offered | done | cancelled
  late final _i1.ColumnString status;

  late final _i1.ColumnInt offeredBedId;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    wardId,
    ticketId,
    addedAt,
    status,
    offeredBedId,
  ];
}

class BedWaitlistEntryInclude extends _i1.IncludeObject {
  BedWaitlistEntryInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => BedWaitlistEntry.t;
}

class BedWaitlistEntryIncludeList extends _i1.IncludeList {
  BedWaitlistEntryIncludeList._({
    _i1.WhereExpressionBuilder<BedWaitlistEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(BedWaitlistEntry.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => BedWaitlistEntry.t;
}

class BedWaitlistEntryRepository {
  const BedWaitlistEntryRepository._();

  /// Returns a list of [BedWaitlistEntry]s matching the given query parameters.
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
  Future<List<BedWaitlistEntry>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedWaitlistEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedWaitlistEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedWaitlistEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<BedWaitlistEntry>(
      where: where?.call(BedWaitlistEntry.t),
      orderBy: orderBy?.call(BedWaitlistEntry.t),
      orderByList: orderByList?.call(BedWaitlistEntry.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [BedWaitlistEntry] matching the given query parameters.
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
  Future<BedWaitlistEntry?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedWaitlistEntryTable>? where,
    int? offset,
    _i1.OrderByBuilder<BedWaitlistEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BedWaitlistEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<BedWaitlistEntry>(
      where: where?.call(BedWaitlistEntry.t),
      orderBy: orderBy?.call(BedWaitlistEntry.t),
      orderByList: orderByList?.call(BedWaitlistEntry.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [BedWaitlistEntry] by its [id] or null if no such row exists.
  Future<BedWaitlistEntry?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<BedWaitlistEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [BedWaitlistEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [BedWaitlistEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<BedWaitlistEntry>> insert(
    _i1.DatabaseSession session,
    List<BedWaitlistEntry> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<BedWaitlistEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [BedWaitlistEntry] and returns the inserted row.
  ///
  /// The returned [BedWaitlistEntry] will have its `id` field set.
  Future<BedWaitlistEntry> insertRow(
    _i1.DatabaseSession session,
    BedWaitlistEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<BedWaitlistEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [BedWaitlistEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<BedWaitlistEntry>> update(
    _i1.DatabaseSession session,
    List<BedWaitlistEntry> rows, {
    _i1.ColumnSelections<BedWaitlistEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<BedWaitlistEntry>(
      rows,
      columns: columns?.call(BedWaitlistEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BedWaitlistEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<BedWaitlistEntry> updateRow(
    _i1.DatabaseSession session,
    BedWaitlistEntry row, {
    _i1.ColumnSelections<BedWaitlistEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<BedWaitlistEntry>(
      row,
      columns: columns?.call(BedWaitlistEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BedWaitlistEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<BedWaitlistEntry?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<BedWaitlistEntryUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<BedWaitlistEntry>(
      id,
      columnValues: columnValues(BedWaitlistEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [BedWaitlistEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<BedWaitlistEntry>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<BedWaitlistEntryUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<BedWaitlistEntryTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BedWaitlistEntryTable>? orderBy,
    _i1.OrderByListBuilder<BedWaitlistEntryTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<BedWaitlistEntry>(
      columnValues: columnValues(BedWaitlistEntry.t.updateTable),
      where: where(BedWaitlistEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BedWaitlistEntry.t),
      orderByList: orderByList?.call(BedWaitlistEntry.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [BedWaitlistEntry]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<BedWaitlistEntry>> delete(
    _i1.DatabaseSession session,
    List<BedWaitlistEntry> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<BedWaitlistEntry>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [BedWaitlistEntry].
  Future<BedWaitlistEntry> deleteRow(
    _i1.DatabaseSession session,
    BedWaitlistEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<BedWaitlistEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<BedWaitlistEntry>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BedWaitlistEntryTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<BedWaitlistEntry>(
      where: where(BedWaitlistEntry.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BedWaitlistEntryTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<BedWaitlistEntry>(
      where: where?.call(BedWaitlistEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [BedWaitlistEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BedWaitlistEntryTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<BedWaitlistEntry>(
      where: where(BedWaitlistEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
