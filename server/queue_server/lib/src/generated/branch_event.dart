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

/// Pushed to everyone watching a branch; clients refetch (liveQuery).
abstract class BranchEvent
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BranchEvent._({
    required this.branchId,
    required this.kind,
    required this.at,
  });

  factory BranchEvent({
    required int branchId,
    required String kind,
    required DateTime at,
  }) = _BranchEventImpl;

  factory BranchEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return BranchEvent(
      branchId: jsonSerialization['branchId'] as int,
      kind: jsonSerialization['kind'] as String,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  int branchId;

  /// queue_updated
  String kind;

  DateTime at;

  /// Returns a shallow copy of this [BranchEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BranchEvent copyWith({
    int? branchId,
    String? kind,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BranchEvent',
      'branchId': branchId,
      'kind': kind,
      'at': at.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BranchEvent',
      'branchId': branchId,
      'kind': kind,
      'at': at.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _BranchEventImpl extends BranchEvent {
  _BranchEventImpl({
    required int branchId,
    required String kind,
    required DateTime at,
  }) : super._(
         branchId: branchId,
         kind: kind,
         at: at,
       );

  /// Returns a shallow copy of this [BranchEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BranchEvent copyWith({
    int? branchId,
    String? kind,
    DateTime? at,
  }) {
    return BranchEvent(
      branchId: branchId ?? this.branchId,
      kind: kind ?? this.kind,
      at: at ?? this.at,
    );
  }
}
