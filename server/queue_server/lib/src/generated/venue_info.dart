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
import 'business.dart' as _i2;
import 'branch.dart' as _i3;
import 'package:queue_server/src/generated/protocol.dart' as _i4;

/// Platform overview row: counts only (ADR-039).
abstract class VenueInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  VenueInfo._({
    required this.business,
    required this.branch,
    required this.openCounters,
    required this.totalCounters,
    required this.waiting,
    required this.isOpenNow,
    this.avgWaitMinutesToday,
  });

  factory VenueInfo({
    required _i2.Business business,
    required _i3.Branch branch,
    required int openCounters,
    required int totalCounters,
    required int waiting,
    required bool isOpenNow,
    int? avgWaitMinutesToday,
  }) = _VenueInfoImpl;

  factory VenueInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return VenueInfo(
      business: _i4.Protocol().deserialize<_i2.Business>(
        jsonSerialization['business'],
      ),
      branch: _i4.Protocol().deserialize<_i3.Branch>(
        jsonSerialization['branch'],
      ),
      openCounters: jsonSerialization['openCounters'] as int,
      totalCounters: jsonSerialization['totalCounters'] as int,
      waiting: jsonSerialization['waiting'] as int,
      isOpenNow: _i1.BoolJsonExtension.fromJson(jsonSerialization['isOpenNow']),
      avgWaitMinutesToday: jsonSerialization['avgWaitMinutesToday'] as int?,
    );
  }

  _i2.Business business;

  _i3.Branch branch;

  int openCounters;

  int totalCounters;

  int waiting;

  bool isOpenNow;

  int? avgWaitMinutesToday;

  /// Returns a shallow copy of this [VenueInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  VenueInfo copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    int? openCounters,
    int? totalCounters,
    int? waiting,
    bool? isOpenNow,
    int? avgWaitMinutesToday,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VenueInfo',
      'business': business.toJson(),
      'branch': branch.toJson(),
      'openCounters': openCounters,
      'totalCounters': totalCounters,
      'waiting': waiting,
      'isOpenNow': isOpenNow,
      if (avgWaitMinutesToday != null)
        'avgWaitMinutesToday': avgWaitMinutesToday,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VenueInfo',
      'business': business.toJsonForProtocol(),
      'branch': branch.toJsonForProtocol(),
      'openCounters': openCounters,
      'totalCounters': totalCounters,
      'waiting': waiting,
      'isOpenNow': isOpenNow,
      if (avgWaitMinutesToday != null)
        'avgWaitMinutesToday': avgWaitMinutesToday,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VenueInfoImpl extends VenueInfo {
  _VenueInfoImpl({
    required _i2.Business business,
    required _i3.Branch branch,
    required int openCounters,
    required int totalCounters,
    required int waiting,
    required bool isOpenNow,
    int? avgWaitMinutesToday,
  }) : super._(
         business: business,
         branch: branch,
         openCounters: openCounters,
         totalCounters: totalCounters,
         waiting: waiting,
         isOpenNow: isOpenNow,
         avgWaitMinutesToday: avgWaitMinutesToday,
       );

  /// Returns a shallow copy of this [VenueInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  VenueInfo copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    int? openCounters,
    int? totalCounters,
    int? waiting,
    bool? isOpenNow,
    Object? avgWaitMinutesToday = _Undefined,
  }) {
    return VenueInfo(
      business: business ?? this.business.copyWith(),
      branch: branch ?? this.branch.copyWith(),
      openCounters: openCounters ?? this.openCounters,
      totalCounters: totalCounters ?? this.totalCounters,
      waiting: waiting ?? this.waiting,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      avgWaitMinutesToday: avgWaitMinutesToday is int?
          ? avgWaitMinutesToday
          : this.avgWaitMinutesToday,
    );
  }
}
