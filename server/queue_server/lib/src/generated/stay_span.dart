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

abstract class StaySpan
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StaySpan._({
    required this.startedAt,
    this.endedAt,
  });

  factory StaySpan({
    required DateTime startedAt,
    DateTime? endedAt,
  }) = _StaySpanImpl;

  factory StaySpan.fromJson(Map<String, dynamic> jsonSerialization) {
    return StaySpan(
      startedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
    );
  }

  DateTime startedAt;

  DateTime? endedAt;

  /// Returns a shallow copy of this [StaySpan]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StaySpan copyWith({
    DateTime? startedAt,
    DateTime? endedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StaySpan',
      'startedAt': startedAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StaySpan',
      'startedAt': startedAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StaySpanImpl extends StaySpan {
  _StaySpanImpl({
    required DateTime startedAt,
    DateTime? endedAt,
  }) : super._(
         startedAt: startedAt,
         endedAt: endedAt,
       );

  /// Returns a shallow copy of this [StaySpan]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StaySpan copyWith({
    DateTime? startedAt,
    Object? endedAt = _Undefined,
  }) {
    return StaySpan(
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt is DateTime? ? endedAt : this.endedAt,
    );
  }
}
