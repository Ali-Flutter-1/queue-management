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

/// A registered organisation (tenant). Every other row carries its id.
abstract class Business
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Business._({
    this.id,
    required this.name,
    required this.slug,
    required this.type,
    required this.status,
    this.modules,
    bool? listedInDiscovery,
    this.ownerUserId,
    required this.createdAt,
  }) : listedInDiscovery = listedInDiscovery ?? true;

  factory Business({
    int? id,
    required String name,
    required String slug,
    required String type,
    required String status,
    List<String>? modules,
    bool? listedInDiscovery,
    int? ownerUserId,
    required DateTime createdAt,
  }) = _BusinessImpl;

  factory Business.fromJson(Map<String, dynamic> jsonSerialization) {
    return Business(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      type: jsonSerialization['type'] as String,
      status: jsonSerialization['status'] as String,
      modules: jsonSerialization['modules'] == null
          ? null
          : _i2.Protocol().deserialize<List<String>>(
              jsonSerialization['modules'],
            ),
      listedInDiscovery: jsonSerialization['listedInDiscovery'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['listedInDiscovery'],
            ),
      ownerUserId: jsonSerialization['ownerUserId'] as int?,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = BusinessTable();

  static const db = BusinessRepository._();

  @override
  int? id;

  String name;

  String slug;

  /// barber | salon | clinic | hospital | bank | lab | other (queue_domain BusinessType)
  String type;

  /// pending | approved | suspended
  String status;

  /// queue | appointments | triage | beds. Null = defaults for the type.
  List<String>? modules;

  /// FR-35: shown in customer search.
  bool listedInDiscovery;

  /// Who registered it (platform admin sees their phone).
  int? ownerUserId;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Business]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Business copyWith({
    int? id,
    String? name,
    String? slug,
    String? type,
    String? status,
    List<String>? modules,
    bool? listedInDiscovery,
    int? ownerUserId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Business',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      'type': type,
      'status': status,
      if (modules != null) 'modules': modules?.toJson(),
      'listedInDiscovery': listedInDiscovery,
      if (ownerUserId != null) 'ownerUserId': ownerUserId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Business',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      'type': type,
      'status': status,
      if (modules != null) 'modules': modules?.toJson(),
      'listedInDiscovery': listedInDiscovery,
      if (ownerUserId != null) 'ownerUserId': ownerUserId,
      'createdAt': createdAt.toJson(),
    };
  }

  static BusinessInclude include() {
    return BusinessInclude._();
  }

  static BusinessIncludeList includeList({
    _i1.WhereExpressionBuilder<BusinessTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BusinessTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BusinessTable>? orderByList,
    BusinessInclude? include,
  }) {
    return BusinessIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Business.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Business.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BusinessImpl extends Business {
  _BusinessImpl({
    int? id,
    required String name,
    required String slug,
    required String type,
    required String status,
    List<String>? modules,
    bool? listedInDiscovery,
    int? ownerUserId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         slug: slug,
         type: type,
         status: status,
         modules: modules,
         listedInDiscovery: listedInDiscovery,
         ownerUserId: ownerUserId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Business]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Business copyWith({
    Object? id = _Undefined,
    String? name,
    String? slug,
    String? type,
    String? status,
    Object? modules = _Undefined,
    bool? listedInDiscovery,
    Object? ownerUserId = _Undefined,
    DateTime? createdAt,
  }) {
    return Business(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      type: type ?? this.type,
      status: status ?? this.status,
      modules: modules is List<String>?
          ? modules
          : this.modules?.map((e0) => e0).toList(),
      listedInDiscovery: listedInDiscovery ?? this.listedInDiscovery,
      ownerUserId: ownerUserId is int? ? ownerUserId : this.ownerUserId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BusinessUpdateTable extends _i1.UpdateTable<BusinessTable> {
  BusinessUpdateTable(super.table);

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> slug(String value) => _i1.ColumnValue(
    table.slug,
    value,
  );

  _i1.ColumnValue<String, String> type(String value) => _i1.ColumnValue(
    table.type,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> modules(List<String>? value) =>
      _i1.ColumnValue(
        table.modules,
        value,
      );

  _i1.ColumnValue<bool, bool> listedInDiscovery(bool value) => _i1.ColumnValue(
    table.listedInDiscovery,
    value,
  );

  _i1.ColumnValue<int, int> ownerUserId(int? value) => _i1.ColumnValue(
    table.ownerUserId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class BusinessTable extends _i1.Table<int?> {
  BusinessTable({super.tableRelation}) : super(tableName: 'business') {
    updateTable = BusinessUpdateTable(this);
    name = _i1.ColumnString(
      'name',
      this,
    );
    slug = _i1.ColumnString(
      'slug',
      this,
    );
    type = _i1.ColumnString(
      'type',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    modules = _i1.ColumnSerializable<List<String>>(
      'modules',
      this,
    );
    listedInDiscovery = _i1.ColumnBool(
      'listedInDiscovery',
      this,
      hasDefault: true,
    );
    ownerUserId = _i1.ColumnInt(
      'ownerUserId',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final BusinessUpdateTable updateTable;

  late final _i1.ColumnString name;

  late final _i1.ColumnString slug;

  /// barber | salon | clinic | hospital | bank | lab | other (queue_domain BusinessType)
  late final _i1.ColumnString type;

  /// pending | approved | suspended
  late final _i1.ColumnString status;

  /// queue | appointments | triage | beds. Null = defaults for the type.
  late final _i1.ColumnSerializable<List<String>> modules;

  /// FR-35: shown in customer search.
  late final _i1.ColumnBool listedInDiscovery;

  /// Who registered it (platform admin sees their phone).
  late final _i1.ColumnInt ownerUserId;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    name,
    slug,
    type,
    status,
    modules,
    listedInDiscovery,
    ownerUserId,
    createdAt,
  ];
}

class BusinessInclude extends _i1.IncludeObject {
  BusinessInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Business.t;
}

class BusinessIncludeList extends _i1.IncludeList {
  BusinessIncludeList._({
    _i1.WhereExpressionBuilder<BusinessTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Business.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Business.t;
}

class BusinessRepository {
  const BusinessRepository._();

  /// Returns a list of [Business]s matching the given query parameters.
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
  Future<List<Business>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BusinessTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BusinessTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BusinessTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Business>(
      where: where?.call(Business.t),
      orderBy: orderBy?.call(Business.t),
      orderByList: orderByList?.call(Business.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Business] matching the given query parameters.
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
  Future<Business?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BusinessTable>? where,
    int? offset,
    _i1.OrderByBuilder<BusinessTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BusinessTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Business>(
      where: where?.call(Business.t),
      orderBy: orderBy?.call(Business.t),
      orderByList: orderByList?.call(Business.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Business] by its [id] or null if no such row exists.
  Future<Business?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Business>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Business]s in the list and returns the inserted rows.
  ///
  /// The returned [Business]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Business>> insert(
    _i1.DatabaseSession session,
    List<Business> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Business>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Business] and returns the inserted row.
  ///
  /// The returned [Business] will have its `id` field set.
  Future<Business> insertRow(
    _i1.DatabaseSession session,
    Business row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Business>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Business]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Business>> update(
    _i1.DatabaseSession session,
    List<Business> rows, {
    _i1.ColumnSelections<BusinessTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Business>(
      rows,
      columns: columns?.call(Business.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Business]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Business> updateRow(
    _i1.DatabaseSession session,
    Business row, {
    _i1.ColumnSelections<BusinessTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Business>(
      row,
      columns: columns?.call(Business.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Business] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Business?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<BusinessUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Business>(
      id,
      columnValues: columnValues(Business.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Business]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Business>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<BusinessUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<BusinessTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BusinessTable>? orderBy,
    _i1.OrderByListBuilder<BusinessTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Business>(
      columnValues: columnValues(Business.t.updateTable),
      where: where(Business.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Business.t),
      orderByList: orderByList?.call(Business.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Business]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Business>> delete(
    _i1.DatabaseSession session,
    List<Business> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Business>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Business].
  Future<Business> deleteRow(
    _i1.DatabaseSession session,
    Business row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Business>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Business>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BusinessTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Business>(
      where: where(Business.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BusinessTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Business>(
      where: where?.call(Business.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Business] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BusinessTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Business>(
      where: where(Business.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
