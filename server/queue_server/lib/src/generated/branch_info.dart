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
import 'service_info.dart' as _i4;
import 'package:queue_server/src/generated/protocol.dart' as _i5;

/// Branch page: the business, the branch and its active services.
abstract class BranchInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BranchInfo._({
    required this.business,
    required this.branch,
    required this.services,
    required this.isOpenNow,
    required this.isHolidayToday,
    required this.scheduleJson,
    required this.localWeekday,
  });

  factory BranchInfo({
    required _i2.Business business,
    required _i3.Branch branch,
    required List<_i4.ServiceInfo> services,
    required bool isOpenNow,
    required bool isHolidayToday,
    required String scheduleJson,
    required int localWeekday,
  }) = _BranchInfoImpl;

  factory BranchInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return BranchInfo(
      business: _i5.Protocol().deserialize<_i2.Business>(
        jsonSerialization['business'],
      ),
      branch: _i5.Protocol().deserialize<_i3.Branch>(
        jsonSerialization['branch'],
      ),
      services: _i5.Protocol().deserialize<List<_i4.ServiceInfo>>(
        jsonSerialization['services'],
      ),
      isOpenNow: _i1.BoolJsonExtension.fromJson(jsonSerialization['isOpenNow']),
      isHolidayToday: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isHolidayToday'],
      ),
      scheduleJson: jsonSerialization['scheduleJson'] as String,
      localWeekday: jsonSerialization['localWeekday'] as int,
    );
  }

  _i2.Business business;

  _i3.Branch branch;

  List<_i4.ServiceInfo> services;

  /// Decided on the server in branch time (FR-5).
  bool isOpenNow;

  bool isHolidayToday;

  /// BranchSchedule JSON and today's branch-local weekday (1 = Monday).
  String scheduleJson;

  int localWeekday;

  /// Returns a shallow copy of this [BranchInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BranchInfo copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    List<_i4.ServiceInfo>? services,
    bool? isOpenNow,
    bool? isHolidayToday,
    String? scheduleJson,
    int? localWeekday,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BranchInfo',
      'business': business.toJson(),
      'branch': branch.toJson(),
      'services': services.toJson(valueToJson: (v) => v.toJson()),
      'isOpenNow': isOpenNow,
      'isHolidayToday': isHolidayToday,
      'scheduleJson': scheduleJson,
      'localWeekday': localWeekday,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BranchInfo',
      'business': business.toJsonForProtocol(),
      'branch': branch.toJsonForProtocol(),
      'services': services.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'isOpenNow': isOpenNow,
      'isHolidayToday': isHolidayToday,
      'scheduleJson': scheduleJson,
      'localWeekday': localWeekday,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _BranchInfoImpl extends BranchInfo {
  _BranchInfoImpl({
    required _i2.Business business,
    required _i3.Branch branch,
    required List<_i4.ServiceInfo> services,
    required bool isOpenNow,
    required bool isHolidayToday,
    required String scheduleJson,
    required int localWeekday,
  }) : super._(
         business: business,
         branch: branch,
         services: services,
         isOpenNow: isOpenNow,
         isHolidayToday: isHolidayToday,
         scheduleJson: scheduleJson,
         localWeekday: localWeekday,
       );

  /// Returns a shallow copy of this [BranchInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BranchInfo copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    List<_i4.ServiceInfo>? services,
    bool? isOpenNow,
    bool? isHolidayToday,
    String? scheduleJson,
    int? localWeekday,
  }) {
    return BranchInfo(
      business: business ?? this.business.copyWith(),
      branch: branch ?? this.branch.copyWith(),
      services: services ?? this.services.map((e0) => e0.copyWith()).toList(),
      isOpenNow: isOpenNow ?? this.isOpenNow,
      isHolidayToday: isHolidayToday ?? this.isHolidayToday,
      scheduleJson: scheduleJson ?? this.scheduleJson,
      localWeekday: localWeekday ?? this.localWeekday,
    );
  }
}
