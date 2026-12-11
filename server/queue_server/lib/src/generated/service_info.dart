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
import 'service.dart' as _i2;
import 'provider_info.dart' as _i3;
import 'package:queue_server/src/generated/protocol.dart' as _i4;

/// One service's queue as a newcomer would see it.
abstract class ServiceInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ServiceInfo._({
    required this.service,
    required this.waitingCount,
    required this.openCounters,
    required this.estimateMinMinutes,
    required this.estimateMaxMinutes,
    required this.providers,
  });

  factory ServiceInfo({
    required _i2.Service service,
    required int waitingCount,
    required int openCounters,
    required int estimateMinMinutes,
    required int estimateMaxMinutes,
    required List<_i3.ProviderInfo> providers,
  }) = _ServiceInfoImpl;

  factory ServiceInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return ServiceInfo(
      service: _i4.Protocol().deserialize<_i2.Service>(
        jsonSerialization['service'],
      ),
      waitingCount: jsonSerialization['waitingCount'] as int,
      openCounters: jsonSerialization['openCounters'] as int,
      estimateMinMinutes: jsonSerialization['estimateMinMinutes'] as int,
      estimateMaxMinutes: jsonSerialization['estimateMaxMinutes'] as int,
      providers: _i4.Protocol().deserialize<List<_i3.ProviderInfo>>(
        jsonSerialization['providers'],
      ),
    );
  }

  _i2.Service service;

  int waitingCount;

  int openCounters;

  int estimateMinMinutes;

  int estimateMaxMinutes;

  /// FR-29: counters a customer may ask for; empty unless the branch allows it.
  List<_i3.ProviderInfo> providers;

  /// Returns a shallow copy of this [ServiceInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ServiceInfo copyWith({
    _i2.Service? service,
    int? waitingCount,
    int? openCounters,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    List<_i3.ProviderInfo>? providers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ServiceInfo',
      'service': service.toJson(),
      'waitingCount': waitingCount,
      'openCounters': openCounters,
      'estimateMinMinutes': estimateMinMinutes,
      'estimateMaxMinutes': estimateMaxMinutes,
      'providers': providers.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ServiceInfo',
      'service': service.toJsonForProtocol(),
      'waitingCount': waitingCount,
      'openCounters': openCounters,
      'estimateMinMinutes': estimateMinMinutes,
      'estimateMaxMinutes': estimateMaxMinutes,
      'providers': providers.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ServiceInfoImpl extends ServiceInfo {
  _ServiceInfoImpl({
    required _i2.Service service,
    required int waitingCount,
    required int openCounters,
    required int estimateMinMinutes,
    required int estimateMaxMinutes,
    required List<_i3.ProviderInfo> providers,
  }) : super._(
         service: service,
         waitingCount: waitingCount,
         openCounters: openCounters,
         estimateMinMinutes: estimateMinMinutes,
         estimateMaxMinutes: estimateMaxMinutes,
         providers: providers,
       );

  /// Returns a shallow copy of this [ServiceInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ServiceInfo copyWith({
    _i2.Service? service,
    int? waitingCount,
    int? openCounters,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    List<_i3.ProviderInfo>? providers,
  }) {
    return ServiceInfo(
      service: service ?? this.service.copyWith(),
      waitingCount: waitingCount ?? this.waitingCount,
      openCounters: openCounters ?? this.openCounters,
      estimateMinMinutes: estimateMinMinutes ?? this.estimateMinMinutes,
      estimateMaxMinutes: estimateMaxMinutes ?? this.estimateMaxMinutes,
      providers:
          providers ?? this.providers.map((e0) => e0.copyWith()).toList(),
    );
  }
}
