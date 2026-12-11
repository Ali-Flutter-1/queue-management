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

/// A physical location. Queues, token numbers and counters are per branch.
abstract class Branch implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Branch._({
    this.id,
    required this.businessId,
    required this.name,
    String? address,
    this.lat,
    this.lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    this.scheduleJson,
    this.displayToken,
  }) : address = address ?? '',
       utcOffsetMinutes = utcOffsetMinutes ?? 300,
       requireCheckIn = requireCheckIn ?? false,
       noShowMinutes = noShowMinutes ?? 10,
       customerChoosesStaff = customerChoosesStaff ?? false,
       assignmentMode = assignmentMode ?? 'manual',
       notifyChannel = notifyChannel ?? 'off',
       nearTurnAt = nearTurnAt ?? 3;

  factory Branch({
    int? id,
    required int businessId,
    required String name,
    String? address,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    String? scheduleJson,
    String? displayToken,
  }) = _BranchImpl;

  factory Branch.fromJson(Map<String, dynamic> jsonSerialization) {
    return Branch(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      name: jsonSerialization['name'] as String,
      address: jsonSerialization['address'] as String?,
      lat: (jsonSerialization['lat'] as num?)?.toDouble(),
      lng: (jsonSerialization['lng'] as num?)?.toDouble(),
      utcOffsetMinutes: jsonSerialization['utcOffsetMinutes'] as int?,
      requireCheckIn: jsonSerialization['requireCheckIn'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['requireCheckIn']),
      noShowMinutes: jsonSerialization['noShowMinutes'] as int?,
      customerChoosesStaff: jsonSerialization['customerChoosesStaff'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['customerChoosesStaff'],
            ),
      assignmentMode: jsonSerialization['assignmentMode'] as String?,
      notifyChannel: jsonSerialization['notifyChannel'] as String?,
      nearTurnAt: jsonSerialization['nearTurnAt'] as int?,
      scheduleJson: jsonSerialization['scheduleJson'] as String?,
      displayToken: jsonSerialization['displayToken'] as String?,
    );
  }

  static final t = BranchTable();

  static const db = BranchRepository._();

  @override
  int? id;

  int businessId;

  String name;

  String address;

  double? lat;

  double? lng;

  /// Branch-local time = UTC + this. Pakistan is +300 all year (no DST).
  int utcOffsetMinutes;

  bool requireCheckIn;

  int noShowMinutes;

  /// FR-29
  bool customerChoosesStaff;

  /// manual | auto
  String assignmentMode;

  /// FR-27: off | whatsapp | sms
  String notifyChannel;

  int nearTurnAt;

  /// BranchSchedule as JSON (queue_domain schedule codec). Null = default hours.
  String? scheduleJson;

  /// Waiting-room display link secret (FR-17).
  String? displayToken;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Branch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Branch copyWith({
    int? id,
    int? businessId,
    String? name,
    String? address,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    String? scheduleJson,
    String? displayToken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Branch',
      if (id != null) 'id': id,
      'businessId': businessId,
      'name': name,
      'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'utcOffsetMinutes': utcOffsetMinutes,
      'requireCheckIn': requireCheckIn,
      'noShowMinutes': noShowMinutes,
      'customerChoosesStaff': customerChoosesStaff,
      'assignmentMode': assignmentMode,
      'notifyChannel': notifyChannel,
      'nearTurnAt': nearTurnAt,
      if (scheduleJson != null) 'scheduleJson': scheduleJson,
      if (displayToken != null) 'displayToken': displayToken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Branch',
      if (id != null) 'id': id,
      'businessId': businessId,
      'name': name,
      'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'utcOffsetMinutes': utcOffsetMinutes,
      'requireCheckIn': requireCheckIn,
      'noShowMinutes': noShowMinutes,
      'customerChoosesStaff': customerChoosesStaff,
      'assignmentMode': assignmentMode,
      'notifyChannel': notifyChannel,
      'nearTurnAt': nearTurnAt,
      if (scheduleJson != null) 'scheduleJson': scheduleJson,
      if (displayToken != null) 'displayToken': displayToken,
    };
  }

  static BranchInclude include() {
    return BranchInclude._();
  }

  static BranchIncludeList includeList({
    _i1.WhereExpressionBuilder<BranchTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BranchTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BranchTable>? orderByList,
    BranchInclude? include,
  }) {
    return BranchIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Branch.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Branch.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BranchImpl extends Branch {
  _BranchImpl({
    int? id,
    required int businessId,
    required String name,
    String? address,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    String? scheduleJson,
    String? displayToken,
  }) : super._(
         id: id,
         businessId: businessId,
         name: name,
         address: address,
         lat: lat,
         lng: lng,
         utcOffsetMinutes: utcOffsetMinutes,
         requireCheckIn: requireCheckIn,
         noShowMinutes: noShowMinutes,
         customerChoosesStaff: customerChoosesStaff,
         assignmentMode: assignmentMode,
         notifyChannel: notifyChannel,
         nearTurnAt: nearTurnAt,
         scheduleJson: scheduleJson,
         displayToken: displayToken,
       );

  /// Returns a shallow copy of this [Branch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Branch copyWith({
    Object? id = _Undefined,
    int? businessId,
    String? name,
    String? address,
    Object? lat = _Undefined,
    Object? lng = _Undefined,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    Object? scheduleJson = _Undefined,
    Object? displayToken = _Undefined,
  }) {
    return Branch(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat is double? ? lat : this.lat,
      lng: lng is double? ? lng : this.lng,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      requireCheckIn: requireCheckIn ?? this.requireCheckIn,
      noShowMinutes: noShowMinutes ?? this.noShowMinutes,
      customerChoosesStaff: customerChoosesStaff ?? this.customerChoosesStaff,
      assignmentMode: assignmentMode ?? this.assignmentMode,
      notifyChannel: notifyChannel ?? this.notifyChannel,
      nearTurnAt: nearTurnAt ?? this.nearTurnAt,
      scheduleJson: scheduleJson is String? ? scheduleJson : this.scheduleJson,
      displayToken: displayToken is String? ? displayToken : this.displayToken,
    );
  }
}

class BranchUpdateTable extends _i1.UpdateTable<BranchTable> {
  BranchUpdateTable(super.table);

  _i1.ColumnValue<int, int> businessId(int value) => _i1.ColumnValue(
    table.businessId,
    value,
  );

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> address(String value) => _i1.ColumnValue(
    table.address,
    value,
  );

  _i1.ColumnValue<double, double> lat(double? value) => _i1.ColumnValue(
    table.lat,
    value,
  );

  _i1.ColumnValue<double, double> lng(double? value) => _i1.ColumnValue(
    table.lng,
    value,
  );

  _i1.ColumnValue<int, int> utcOffsetMinutes(int value) => _i1.ColumnValue(
    table.utcOffsetMinutes,
    value,
  );

  _i1.ColumnValue<bool, bool> requireCheckIn(bool value) => _i1.ColumnValue(
    table.requireCheckIn,
    value,
  );

  _i1.ColumnValue<int, int> noShowMinutes(int value) => _i1.ColumnValue(
    table.noShowMinutes,
    value,
  );

  _i1.ColumnValue<bool, bool> customerChoosesStaff(bool value) =>
      _i1.ColumnValue(
        table.customerChoosesStaff,
        value,
      );

  _i1.ColumnValue<String, String> assignmentMode(String value) =>
      _i1.ColumnValue(
        table.assignmentMode,
        value,
      );

  _i1.ColumnValue<String, String> notifyChannel(String value) =>
      _i1.ColumnValue(
        table.notifyChannel,
        value,
      );

  _i1.ColumnValue<int, int> nearTurnAt(int value) => _i1.ColumnValue(
    table.nearTurnAt,
    value,
  );

  _i1.ColumnValue<String, String> scheduleJson(String? value) =>
      _i1.ColumnValue(
        table.scheduleJson,
        value,
      );

  _i1.ColumnValue<String, String> displayToken(String? value) =>
      _i1.ColumnValue(
        table.displayToken,
        value,
      );
}

class BranchTable extends _i1.Table<int?> {
  BranchTable({super.tableRelation}) : super(tableName: 'branch') {
    updateTable = BranchUpdateTable(this);
    businessId = _i1.ColumnInt(
      'businessId',
      this,
    );
    name = _i1.ColumnString(
      'name',
      this,
    );
    address = _i1.ColumnString(
      'address',
      this,
      hasDefault: true,
    );
    lat = _i1.ColumnDouble(
      'lat',
      this,
    );
    lng = _i1.ColumnDouble(
      'lng',
      this,
    );
    utcOffsetMinutes = _i1.ColumnInt(
      'utcOffsetMinutes',
      this,
      hasDefault: true,
    );
    requireCheckIn = _i1.ColumnBool(
      'requireCheckIn',
      this,
      hasDefault: true,
    );
    noShowMinutes = _i1.ColumnInt(
      'noShowMinutes',
      this,
      hasDefault: true,
    );
    customerChoosesStaff = _i1.ColumnBool(
      'customerChoosesStaff',
      this,
      hasDefault: true,
    );
    assignmentMode = _i1.ColumnString(
      'assignmentMode',
      this,
      hasDefault: true,
    );
    notifyChannel = _i1.ColumnString(
      'notifyChannel',
      this,
      hasDefault: true,
    );
    nearTurnAt = _i1.ColumnInt(
      'nearTurnAt',
      this,
      hasDefault: true,
    );
    scheduleJson = _i1.ColumnString(
      'scheduleJson',
      this,
    );
    displayToken = _i1.ColumnString(
      'displayToken',
      this,
    );
  }

  late final BranchUpdateTable updateTable;

  late final _i1.ColumnInt businessId;

  late final _i1.ColumnString name;

  late final _i1.ColumnString address;

  late final _i1.ColumnDouble lat;

  late final _i1.ColumnDouble lng;

  /// Branch-local time = UTC + this. Pakistan is +300 all year (no DST).
  late final _i1.ColumnInt utcOffsetMinutes;

  late final _i1.ColumnBool requireCheckIn;

  late final _i1.ColumnInt noShowMinutes;

  /// FR-29
  late final _i1.ColumnBool customerChoosesStaff;

  /// manual | auto
  late final _i1.ColumnString assignmentMode;

  /// FR-27: off | whatsapp | sms
  late final _i1.ColumnString notifyChannel;

  late final _i1.ColumnInt nearTurnAt;

  /// BranchSchedule as JSON (queue_domain schedule codec). Null = default hours.
  late final _i1.ColumnString scheduleJson;

  /// Waiting-room display link secret (FR-17).
  late final _i1.ColumnString displayToken;

  @override
  List<_i1.Column> get columns => [
    id,
    businessId,
    name,
    address,
    lat,
    lng,
    utcOffsetMinutes,
    requireCheckIn,
    noShowMinutes,
    customerChoosesStaff,
    assignmentMode,
    notifyChannel,
    nearTurnAt,
    scheduleJson,
    displayToken,
  ];
}

class BranchInclude extends _i1.IncludeObject {
  BranchInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Branch.t;
}

class BranchIncludeList extends _i1.IncludeList {
  BranchIncludeList._({
    _i1.WhereExpressionBuilder<BranchTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Branch.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Branch.t;
}

class BranchRepository {
  const BranchRepository._();

  /// Returns a list of [Branch]s matching the given query parameters.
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
  Future<List<Branch>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BranchTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BranchTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BranchTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Branch>(
      where: where?.call(Branch.t),
      orderBy: orderBy?.call(Branch.t),
      orderByList: orderByList?.call(Branch.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [Branch] matching the given query parameters.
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
  Future<Branch?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BranchTable>? where,
    int? offset,
    _i1.OrderByBuilder<BranchTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<BranchTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Branch>(
      where: where?.call(Branch.t),
      orderBy: orderBy?.call(Branch.t),
      orderByList: orderByList?.call(Branch.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Branch] by its [id] or null if no such row exists.
  Future<Branch?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Branch>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Branch]s in the list and returns the inserted rows.
  ///
  /// The returned [Branch]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<Branch>> insert(
    _i1.DatabaseSession session,
    List<Branch> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<Branch>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [Branch] and returns the inserted row.
  ///
  /// The returned [Branch] will have its `id` field set.
  Future<Branch> insertRow(
    _i1.DatabaseSession session,
    Branch row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Branch>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Branch]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Branch>> update(
    _i1.DatabaseSession session,
    List<Branch> rows, {
    _i1.ColumnSelections<BranchTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Branch>(
      rows,
      columns: columns?.call(Branch.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Branch]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Branch> updateRow(
    _i1.DatabaseSession session,
    Branch row, {
    _i1.ColumnSelections<BranchTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Branch>(
      row,
      columns: columns?.call(Branch.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Branch] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Branch?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<BranchUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Branch>(
      id,
      columnValues: columnValues(Branch.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Branch]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Branch>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<BranchUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<BranchTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<BranchTable>? orderBy,
    _i1.OrderByListBuilder<BranchTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Branch>(
      columnValues: columnValues(Branch.t.updateTable),
      where: where(Branch.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Branch.t),
      orderByList: orderByList?.call(Branch.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Branch]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Branch>> delete(
    _i1.DatabaseSession session,
    List<Branch> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Branch>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Branch].
  Future<Branch> deleteRow(
    _i1.DatabaseSession session,
    Branch row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Branch>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Branch>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BranchTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Branch>(
      where: where(Branch.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<BranchTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Branch>(
      where: where?.call(Branch.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Branch] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<BranchTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Branch>(
      where: where(Branch.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
