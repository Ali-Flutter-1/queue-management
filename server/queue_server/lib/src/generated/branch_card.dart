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

/// A branch in customer search. No other customers' data, only counts.
abstract class BranchCard
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BranchCard._({
    required this.business,
    required this.branch,
    required this.waitingCount,
    this.estimateMinMinutes,
    this.estimateMaxMinutes,
    required this.openStatus,
    this.openChangesAt,
    required this.openBreakNext,
  });

  factory BranchCard({
    required _i2.Business business,
    required _i3.Branch branch,
    required int waitingCount,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    required String openStatus,
    DateTime? openChangesAt,
    required bool openBreakNext,
  }) = _BranchCardImpl;

  factory BranchCard.fromJson(Map<String, dynamic> jsonSerialization) {
    return BranchCard(
      business: _i4.Protocol().deserialize<_i2.Business>(
        jsonSerialization['business'],
      ),
      branch: _i4.Protocol().deserialize<_i3.Branch>(
        jsonSerialization['branch'],
      ),
      waitingCount: jsonSerialization['waitingCount'] as int,
      estimateMinMinutes: jsonSerialization['estimateMinMinutes'] as int?,
      estimateMaxMinutes: jsonSerialization['estimateMaxMinutes'] as int?,
      openStatus: jsonSerialization['openStatus'] as String,
      openChangesAt: jsonSerialization['openChangesAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['openChangesAt'],
            ),
      openBreakNext: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['openBreakNext'],
      ),
    );
  }

  _i2.Business business;

  _i3.Branch branch;

  int waitingCount;

  /// Shortest "join now" wait across its services; null when no counter is open.
  int? estimateMinMinutes;

  int? estimateMaxMinutes;

  /// open | onBreak | closed (branch-local schedule), and when that changes.
  String openStatus;

  DateTime? openChangesAt;

  bool openBreakNext;

  /// Returns a shallow copy of this [BranchCard]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BranchCard copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    int? waitingCount,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    String? openStatus,
    DateTime? openChangesAt,
    bool? openBreakNext,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BranchCard',
      'business': business.toJson(),
      'branch': branch.toJson(),
      'waitingCount': waitingCount,
      if (estimateMinMinutes != null) 'estimateMinMinutes': estimateMinMinutes,
      if (estimateMaxMinutes != null) 'estimateMaxMinutes': estimateMaxMinutes,
      'openStatus': openStatus,
      if (openChangesAt != null) 'openChangesAt': openChangesAt?.toJson(),
      'openBreakNext': openBreakNext,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BranchCard',
      'business': business.toJsonForProtocol(),
      'branch': branch.toJsonForProtocol(),
      'waitingCount': waitingCount,
      if (estimateMinMinutes != null) 'estimateMinMinutes': estimateMinMinutes,
      if (estimateMaxMinutes != null) 'estimateMaxMinutes': estimateMaxMinutes,
      'openStatus': openStatus,
      if (openChangesAt != null) 'openChangesAt': openChangesAt?.toJson(),
      'openBreakNext': openBreakNext,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BranchCardImpl extends BranchCard {
  _BranchCardImpl({
    required _i2.Business business,
    required _i3.Branch branch,
    required int waitingCount,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
    required String openStatus,
    DateTime? openChangesAt,
    required bool openBreakNext,
  }) : super._(
         business: business,
         branch: branch,
         waitingCount: waitingCount,
         estimateMinMinutes: estimateMinMinutes,
         estimateMaxMinutes: estimateMaxMinutes,
         openStatus: openStatus,
         openChangesAt: openChangesAt,
         openBreakNext: openBreakNext,
       );

  /// Returns a shallow copy of this [BranchCard]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BranchCard copyWith({
    _i2.Business? business,
    _i3.Branch? branch,
    int? waitingCount,
    Object? estimateMinMinutes = _Undefined,
    Object? estimateMaxMinutes = _Undefined,
    String? openStatus,
    Object? openChangesAt = _Undefined,
    bool? openBreakNext,
  }) {
    return BranchCard(
      business: business ?? this.business.copyWith(),
      branch: branch ?? this.branch.copyWith(),
      waitingCount: waitingCount ?? this.waitingCount,
      estimateMinMinutes: estimateMinMinutes is int?
          ? estimateMinMinutes
          : this.estimateMinMinutes,
      estimateMaxMinutes: estimateMaxMinutes is int?
          ? estimateMaxMinutes
          : this.estimateMaxMinutes,
      openStatus: openStatus ?? this.openStatus,
      openChangesAt: openChangesAt is DateTime?
          ? openChangesAt
          : this.openChangesAt,
      openBreakNext: openBreakNext ?? this.openBreakNext,
    );
  }
}
