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

/// FR-14: one appointment slot (UTC instant) and seats left.
abstract class SlotInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SlotInfo._({
    required this.start,
    required this.remaining,
  });

  factory SlotInfo({
    required DateTime start,
    required int remaining,
  }) = _SlotInfoImpl;

  factory SlotInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return SlotInfo(
      start: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['start']),
      remaining: jsonSerialization['remaining'] as int,
    );
  }

  DateTime start;

  int remaining;

  /// Returns a shallow copy of this [SlotInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SlotInfo copyWith({
    DateTime? start,
    int? remaining,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SlotInfo',
      'start': start.toJson(),
      'remaining': remaining,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SlotInfo',
      'start': start.toJson(),
      'remaining': remaining,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _SlotInfoImpl extends SlotInfo {
  _SlotInfoImpl({
    required DateTime start,
    required int remaining,
  }) : super._(
         start: start,
         remaining: remaining,
       );

  /// Returns a shallow copy of this [SlotInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SlotInfo copyWith({
    DateTime? start,
    int? remaining,
  }) {
    return SlotInfo(
      start: start ?? this.start,
      remaining: remaining ?? this.remaining,
    );
  }
}
