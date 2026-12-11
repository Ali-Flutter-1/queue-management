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

import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class Service implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
