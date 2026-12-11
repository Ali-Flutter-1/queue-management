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

abstract class Service
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Service._({
    this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.avgMinutes,
    bool? isActive,
    this.price,
    this.maxQueue,
    bool? allowsAppointments,
    this.slotMinutes,
    int? slotCapacity,
  }) : isActive = isActive ?? true,
       allowsAppointments = allowsAppointments ?? false,
       slotCapacity = slotCapacity ?? 1;

  factory Service({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required int avgMinutes,
    bool? isActive,
    double? price,
    int? maxQueue,
    bool? allowsAppointments,
    int? slotMinutes,
    int? slotCapacity,
  }) = _ServiceImpl;

  factory Service.fromJson(Map<String, dynamic> jsonSerialization) {
    return Service(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      branchId: jsonSerialization['branchId'] as int,
      name: jsonSerialization['name'] as String,
      avgMinutes: jsonSerialization['avgMinutes'] as int,
      isActive: jsonSerialization['isActive'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      price: (jsonSerialization['price'] as num?)?.toDouble(),
      maxQueue: jsonSerialization['maxQueue'] as int?,
      allowsAppointments: jsonSerialization['allowsAppointments'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['allowsAppointments'],
            ),
      slotMinutes: jsonSerialization['slotMinutes'] as int?,
      slotCapacity: jsonSerialization['slotCapacity'] as int?,
    );
  }

  static final t = ServiceTable();

  static const db = ServiceRepository._();

  @override
  int? id;

  int businessId;

  int branchId;

  String name;

  int avgMinutes;

  bool isActive;

  double? price;

  int? maxQueue;

  bool allowsAppointments;

  int? slotMinutes;

  int slotCapacity;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Service]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Service copyWith({
    int? id,
    int? businessId,
    int? branchId,
    String? name,
    int? avgMinutes,
    bool? isActive,
    double? price,
    int? maxQueue,
    bool? allowsAppointments,
    int? slotMinutes,
    int? slotCapacity,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Service',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'name': name,
      'avgMinutes': avgMinutes,
      'isActive': isActive,
      if (price != null) 'price': price,
      if (maxQueue != null) 'maxQueue': maxQueue,
      'allowsAppointments': allowsAppointments,
      if (slotMinutes != null) 'slotMinutes': slotMinutes,
      'slotCapacity': slotCapacity,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Service',
      if (id != null) 'id': id,
      'businessId': businessId,
      'branchId': branchId,
      'name': name,
      'avgMinutes': avgMinutes,
      'isActive': isActive,
      if (price != null) 'price': price,
      if (maxQueue != null) 'maxQueue': maxQueue,
      'allowsAppointments': allowsAppointments,
      if (slotMinutes != null) 'slotMinutes': slotMinutes,
      'slotCapacity': slotCapacity,
    };
  }

  static ServiceInclude include() {
    return ServiceInclude._();
  }

  static ServiceIncludeList includeList({
    _i1.WhereExpressionBuilder<ServiceTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ServiceTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ServiceTable>? orderByList,
    ServiceInclude? include,
  }) {
    return ServiceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Service.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Service.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ServiceImpl extends Service {
  _ServiceImpl({
    int? id,
    required int businessId,
    required int branchId,
    required String name,
    required int avgMinutes,
    bool? isActive,
    double? price,
    int? maxQueue,
    bool? allowsAppointments,
    int? slotMinutes,
    int? slotCapacity,
  }) : super._(
         id: id,
         businessId: businessId,
         branchId: branchId,
         name: name,
         avgMinutes: avgMinutes,
         isActive: isActive,
         price: price,
         maxQueue: maxQueue,
         allowsAppointments: allowsAppointments,
         slotMinutes: slotMinutes,
         slotCapacity: slotCapacity,
       );

  /// Returns a shallow copy of this [Service]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Service copyWith({
    Object? id = _Undefined,
    int? businessId,
    int? branchId,
    String? name,
    int? avgMinutes,
    bool? isActive,
    Object? price = _Undefined,
    Object? maxQueue = _Undefined,
    bool? allowsAppointments,
    Object? slotMinutes = _Undefined,
    int? slotCapacity,
  }) {
    return Service(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      branchId: branchId ?? this.branchId,
      name: name ?? this.name,
      avgMinutes: avgMinutes ?? this.avgMinutes,
      isActive: isActive ?? this.isActive,
      price: price is double? ? price : this.price,
      maxQueue: maxQueue is int? ? maxQueue : this.maxQueue,
      allowsAppointments: allowsAppointments ?? this.allowsAppointments,
      slotMinutes: slotMinutes is int? ? slotMinutes : this.slotMinutes,
      slotCapacity: slotCapacity ?? this.slotCapacity,
    );
  }
}

class ServiceUpdateTable extends _i1.UpdateTable<ServiceTable> {
  ServiceUpdateTable(super.table);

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

  _i1.ColumnValue<int, int> avgMinutes(int value) => _i1.ColumnValue(
    table.avgMinutes,
    value,
  );

  _i1.ColumnValue<bool, bool> isActive(bool value) => _i1.ColumnValue(
    table.isActive,
    value,
  );

  _i1.ColumnValue<double, double> price(double? value) => _i1.ColumnValue(
    table.price,
    value,
  );

  _i1.ColumnValue<int, int> maxQueue(int? value) => _i1.ColumnValue(
    table.maxQueue,
    value,
  );

  _i1.ColumnValue<bool, bool> allowsAppointments(bool value) => _i1.ColumnValue(
    table.allowsAppointments,
    value,
  );

  _i1.ColumnValue<int, int> slotMinutes(int? value) => _i1.ColumnValue(
    table.slotMinutes,
    value,
  );

  _i1.ColumnValue<int, int> slotCapacity(int value) => _i1.ColumnValue(
    table.slotCapacity,
    value,
  );
}

class ServiceTable extends _i1.Table<int?> {
  ServiceTable({super.tableRelation}) : super(tableName: 'service') {
    updateTable = ServiceUpdateTable(this);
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
    avgMinutes = _i1.ColumnInt(
      'avgMinutes',
      this,
    );
    isActive = _i1.ColumnBool(
      'isActive',
      this,
      hasDefault: true,
    );
    price = _i1.ColumnDouble(
      'price',
      this,
    );
    maxQueue = _i1.ColumnInt(
      'maxQueue',
      this,
    );
    allowsAppointments = _i1.ColumnBool(
      'allowsAppointments',
      this,
      hasDefault: true,
    );
    slotMinutes = _i1.ColumnInt(
      'slotMinutes',
      this,
    );
    slotCapacity = _i1.ColumnInt(
      'slotCapacity',
      this,
      hasDefault: true,
    );
  }

  late final ServiceUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnInt branchId;

  late final _i1.ColumnString name;

  late final _i1.ColumnInt avgMinutes;

  late final _i1.ColumnBool isActive;

  late final _i1.ColumnDouble price;

  late final _i1.ColumnInt maxQueue;

  late final _i1.ColumnBool allowsAppointments;

  late final _i1.ColumnInt slotMinutes;

  late final _i1.ColumnInt slotCapacity;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    branchId,
    name,
    avgMinutes,
    isActive,
    price,
    maxQueue,
    allowsAppointments,
    slotMinutes,
    slotCapacity,
  ];
}

class ServiceInclude extends _i1.IncludeObject {
  ServiceInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Service.t;
}

class ServiceIncludeList extends _i1.IncludeList {
  ServiceIncludeList._({
    _i1.WhereExpressionBuilder<ServiceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Service.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Service.t;
}

class ServiceRepository {
  const ServiceRepository._();

  /// Returns a list of [Service]s matching the given query parameters.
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
  Future<List<Service>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ServiceTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ServiceTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ServiceTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Service>(
      where: where?.call(Service.t),
      orderBy: orderBy?.call(Service.t),
      orderByList: orderByList?.call(Service.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Service] matching the given query parameters.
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
  Future<Service?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ServiceTable>? where,
    int? offset,
    _i1.OrderByBuilder<ServiceTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ServiceTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Service>(
      where: where?.call(Service.t),
      orderBy: orderBy?.call(Service.t),
      orderByList: orderByList?.call(Service.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Service] by its [id] or null if no such row exists.
  Future<Service?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Service>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Service]s in the list and returns the inserted rows.
  ///
  /// The returned [Service]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Service>> insert(
    _i1.DatabaseSession session,
    List<Service> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Service>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Service] and returns the inserted row.
  ///
  /// The returned [Service] will have its `id` field set.
  Future<Service> insertRow(
    _i1.DatabaseSession session,
    Service row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Service>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Service]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Service>> update(
    _i1.DatabaseSession session,
    List<Service> rows, {
    _i1.ColumnSelections<ServiceTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Service>(
      rows,
      columns: columns?.call(Service.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Service]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Service> updateRow(
    _i1.DatabaseSession session,
    Service row, {
    _i1.ColumnSelections<ServiceTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Service>(
      row,
      columns: columns?.call(Service.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Service] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Service?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<ServiceUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Service>(
      id,
      columnValues: columnValues(Service.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Service]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Service>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<ServiceUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ServiceTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ServiceTable>? orderBy,
    _i1.OrderByListBuilder<ServiceTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Service>(
      columnValues: columnValues(Service.t.updateTable),
      where: where(Service.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Service.t),
      orderByList: orderByList?.call(Service.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Service]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Service>> delete(
    _i1.DatabaseSession session,
    List<Service> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Service>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Service].
  Future<Service> deleteRow(
    _i1.DatabaseSession session,
    Service row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Service>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Service>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<ServiceTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Service>(
      where: where(Service.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ServiceTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Service>(
      where: where?.call(Service.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Service] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<ServiceTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Service>(
      where: where(Service.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
