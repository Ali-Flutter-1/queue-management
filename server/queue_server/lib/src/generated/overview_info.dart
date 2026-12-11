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
import 'venue_info.dart' as _i2;
import 'package:queue_server/src/generated/protocol.dart' as _i3;

abstract class OverviewInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  OverviewInfo._({
    required this.approvedBusinesses,
    required this.pendingApprovals,
    required this.waitingNow,
    required this.servedToday,
    required this.messagesToday,
    required this.businessesByType,
    required this.venues,
  });

  factory OverviewInfo({
    required int approvedBusinesses,
    required int pendingApprovals,
    required int waitingNow,
    required int servedToday,
    required Map<String, int> messagesToday,
    required Map<String, int> businessesByType,
    required List<_i2.VenueInfo> venues,
  }) = _OverviewInfoImpl;

  factory OverviewInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return OverviewInfo(
      approvedBusinesses: jsonSerialization['approvedBusinesses'] as int,
      pendingApprovals: jsonSerialization['pendingApprovals'] as int,
      waitingNow: jsonSerialization['waitingNow'] as int,
      servedToday: jsonSerialization['servedToday'] as int,
      messagesToday: _i3.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['messagesToday'],
      ),
      businessesByType: _i3.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['businessesByType'],
      ),
      venues: _i3.Protocol().deserialize<List<_i2.VenueInfo>>(
        jsonSerialization['venues'],
      ),
    );
  }

  int approvedBusinesses;

  int pendingApprovals;

  int waitingNow;

  int servedToday;

  /// MessageChannel wire → count today.
  Map<String, int> messagesToday;

  /// BusinessType name → approved count.
  Map<String, int> businessesByType;

  List<_i2.VenueInfo> venues;

  /// Returns a shallow copy of this [OverviewInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  OverviewInfo copyWith({
    int? approvedBusinesses,
    int? pendingApprovals,
    int? waitingNow,
    int? servedToday,
    Map<String, int>? messagesToday,
    Map<String, int>? businessesByType,
    List<_i2.VenueInfo>? venues,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OverviewInfo',
      'approvedBusinesses': approvedBusinesses,
      'pendingApprovals': pendingApprovals,
      'waitingNow': waitingNow,
      'servedToday': servedToday,
      'messagesToday': messagesToday.toJson(),
      'businessesByType': businessesByType.toJson(),
      'venues': venues.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OverviewInfo',
      'approvedBusinesses': approvedBusinesses,
      'pendingApprovals': pendingApprovals,
      'waitingNow': waitingNow,
      'servedToday': servedToday,
      'messagesToday': messagesToday.toJson(),
      'businessesByType': businessesByType.toJson(),
      'venues': venues.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _OverviewInfoImpl extends OverviewInfo {
  _OverviewInfoImpl({
    required int approvedBusinesses,
    required int pendingApprovals,
    required int waitingNow,
    required int servedToday,
    required Map<String, int> messagesToday,
    required Map<String, int> businessesByType,
    required List<_i2.VenueInfo> venues,
  }) : super._(
         approvedBusinesses: approvedBusinesses,
         pendingApprovals: pendingApprovals,
         waitingNow: waitingNow,
         servedToday: servedToday,
         messagesToday: messagesToday,
         businessesByType: businessesByType,
         venues: venues,
       );

  /// Returns a shallow copy of this [OverviewInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  OverviewInfo copyWith({
    int? approvedBusinesses,
    int? pendingApprovals,
    int? waitingNow,
    int? servedToday,
    Map<String, int>? messagesToday,
    Map<String, int>? businessesByType,
    List<_i2.VenueInfo>? venues,
  }) {
    return OverviewInfo(
      approvedBusinesses: approvedBusinesses ?? this.approvedBusinesses,
      pendingApprovals: pendingApprovals ?? this.pendingApprovals,
      waitingNow: waitingNow ?? this.waitingNow,
      servedToday: servedToday ?? this.servedToday,
      messagesToday:
          messagesToday ??
          this.messagesToday.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      businessesByType:
          businessesByType ??
          this.businessesByType.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      venues: venues ?? this.venues.map((e0) => e0.copyWith()).toList(),
    );
  }
}
