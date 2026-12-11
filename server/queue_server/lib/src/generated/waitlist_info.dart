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

abstract class WaitlistInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  WaitlistInfo._({
    required this.entryId,
    required this.ticketId,
    required this.name,
    required this.priority,
    required this.addedAt,
    this.offeredBedLabel,
  });

  factory WaitlistInfo({
    required int entryId,
    required int ticketId,
    required String name,
    required int priority,
    required DateTime addedAt,
    String? offeredBedLabel,
  }) = _WaitlistInfoImpl;

  factory WaitlistInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return WaitlistInfo(
      entryId: jsonSerialization['entryId'] as int,
      ticketId: jsonSerialization['ticketId'] as int,
      name: jsonSerialization['name'] as String,
      priority: jsonSerialization['priority'] as int,
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
      offeredBedLabel: jsonSerialization['offeredBedLabel'] as String?,
    );
  }

  int entryId;

  int ticketId;

  String name;

  int priority;

  DateTime addedAt;

  String? offeredBedLabel;

  /// Returns a shallow copy of this [WaitlistInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  WaitlistInfo copyWith({
    int? entryId,
    int? ticketId,
    String? name,
    int? priority,
    DateTime? addedAt,
    String? offeredBedLabel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WaitlistInfo',
      'entryId': entryId,
      'ticketId': ticketId,
      'name': name,
      'priority': priority,
      'addedAt': addedAt.toJson(),
      if (offeredBedLabel != null) 'offeredBedLabel': offeredBedLabel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WaitlistInfo',
      'entryId': entryId,
      'ticketId': ticketId,
      'name': name,
      'priority': priority,
      'addedAt': addedAt.toJson(),
      if (offeredBedLabel != null) 'offeredBedLabel': offeredBedLabel,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WaitlistInfoImpl extends WaitlistInfo {
  _WaitlistInfoImpl({
    required int entryId,
    required int ticketId,
    required String name,
    required int priority,
    required DateTime addedAt,
    String? offeredBedLabel,
  }) : super._(
         entryId: entryId,
         ticketId: ticketId,
         name: name,
         priority: priority,
         addedAt: addedAt,
         offeredBedLabel: offeredBedLabel,
       );

  /// Returns a shallow copy of this [WaitlistInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  WaitlistInfo copyWith({
    int? entryId,
    int? ticketId,
    String? name,
    int? priority,
    DateTime? addedAt,
    Object? offeredBedLabel = _Undefined,
  }) {
    return WaitlistInfo(
      entryId: entryId ?? this.entryId,
      ticketId: ticketId ?? this.ticketId,
      name: name ?? this.name,
      priority: priority ?? this.priority,
      addedAt: addedAt ?? this.addedAt,
      offeredBedLabel: offeredBedLabel is String?
          ? offeredBedLabel
          : this.offeredBedLabel,
    );
  }
}
