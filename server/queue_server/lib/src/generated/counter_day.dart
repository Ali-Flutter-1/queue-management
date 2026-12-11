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

abstract class CounterDay
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CounterDay._({
    required this.served,
    required this.revenue,
    this.avgServiceSeconds,
  });

  factory CounterDay({
    required int served,
    required double revenue,
    int? avgServiceSeconds,
  }) = _CounterDayImpl;

  factory CounterDay.fromJson(Map<String, dynamic> jsonSerialization) {
    return CounterDay(
      served: jsonSerialization['served'] as int,
      revenue: (jsonSerialization['revenue'] as num).toDouble(),
      avgServiceSeconds: jsonSerialization['avgServiceSeconds'] as int?,
    );
  }

  int served;

  double revenue;

  int? avgServiceSeconds;

  /// Returns a shallow copy of this [CounterDay]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CounterDay copyWith({
    int? served,
    double? revenue,
    int? avgServiceSeconds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CounterDay',
      'served': served,
      'revenue': revenue,
      if (avgServiceSeconds != null) 'avgServiceSeconds': avgServiceSeconds,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CounterDay',
      'served': served,
      'revenue': revenue,
      if (avgServiceSeconds != null) 'avgServiceSeconds': avgServiceSeconds,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CounterDayImpl extends CounterDay {
  _CounterDayImpl({
    required int served,
    required double revenue,
    int? avgServiceSeconds,
  }) : super._(
         served: served,
         revenue: revenue,
         avgServiceSeconds: avgServiceSeconds,
       );

  /// Returns a shallow copy of this [CounterDay]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CounterDay copyWith({
    int? served,
    double? revenue,
    Object? avgServiceSeconds = _Undefined,
  }) {
    return CounterDay(
      served: served ?? this.served,
      revenue: revenue ?? this.revenue,
      avgServiceSeconds: avgServiceSeconds is int?
          ? avgServiceSeconds
          : this.avgServiceSeconds,
    );
  }
}
