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

abstract class CandidateInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  CandidateInfo._({
    required this.ticketId,
    required this.name,
    required this.tokenNo,
    required this.priority,
    required this.serviceName,
  });

  factory CandidateInfo({
    required int ticketId,
    required String name,
    required int tokenNo,
    required int priority,
    required String serviceName,
  }) = _CandidateInfoImpl;

  factory CandidateInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return CandidateInfo(
      ticketId: jsonSerialization['ticketId'] as int,
      name: jsonSerialization['name'] as String,
      tokenNo: jsonSerialization['tokenNo'] as int,
      priority: jsonSerialization['priority'] as int,
      serviceName: jsonSerialization['serviceName'] as String,
    );
  }

  int ticketId;

  String name;

  int tokenNo;

  int priority;

  String serviceName;

  /// Returns a shallow copy of this [CandidateInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CandidateInfo copyWith({
    int? ticketId,
    String? name,
    int? tokenNo,
    int? priority,
    String? serviceName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CandidateInfo',
      'ticketId': ticketId,
      'name': name,
      'tokenNo': tokenNo,
      'priority': priority,
      'serviceName': serviceName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CandidateInfo',
      'ticketId': ticketId,
      'name': name,
      'tokenNo': tokenNo,
      'priority': priority,
      'serviceName': serviceName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _CandidateInfoImpl extends CandidateInfo {
  _CandidateInfoImpl({
    required int ticketId,
    required String name,
    required int tokenNo,
    required int priority,
    required String serviceName,
  }) : super._(
         ticketId: ticketId,
         name: name,
         tokenNo: tokenNo,
         priority: priority,
         serviceName: serviceName,
       );

  /// Returns a shallow copy of this [CandidateInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CandidateInfo copyWith({
    int? ticketId,
    String? name,
    int? tokenNo,
    int? priority,
    String? serviceName,
  }) {
    return CandidateInfo(
      ticketId: ticketId ?? this.ticketId,
      name: name ?? this.name,
      tokenNo: tokenNo ?? this.tokenNo,
      priority: priority ?? this.priority,
      serviceName: serviceName ?? this.serviceName,
    );
  }
}
