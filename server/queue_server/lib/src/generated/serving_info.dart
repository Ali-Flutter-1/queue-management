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

abstract class ServingInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ServingInfo._({
    required this.tokenNo,
    required this.counterName,
    required this.isCalled,
  });

  factory ServingInfo({
    required int tokenNo,
    required String counterName,
    required bool isCalled,
  }) = _ServingInfoImpl;

  factory ServingInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return ServingInfo(
      tokenNo: jsonSerialization['tokenNo'] as int,
      counterName: jsonSerialization['counterName'] as String,
      isCalled: _i1.BoolJsonExtension.fromJson(jsonSerialization['isCalled']),
    );
  }

  int tokenNo;

  String counterName;

  bool isCalled;

  /// Returns a shallow copy of this [ServingInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ServingInfo copyWith({
    int? tokenNo,
    String? counterName,
    bool? isCalled,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ServingInfo',
      'tokenNo': tokenNo,
      'counterName': counterName,
      'isCalled': isCalled,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ServingInfo',
      'tokenNo': tokenNo,
      'counterName': counterName,
      'isCalled': isCalled,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ServingInfoImpl extends ServingInfo {
  _ServingInfoImpl({
    required int tokenNo,
    required String counterName,
    required bool isCalled,
  }) : super._(
         tokenNo: tokenNo,
         counterName: counterName,
         isCalled: isCalled,
       );

  /// Returns a shallow copy of this [ServingInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ServingInfo copyWith({
    int? tokenNo,
    String? counterName,
    bool? isCalled,
  }) {
    return ServingInfo(
      tokenNo: tokenNo ?? this.tokenNo,
      counterName: counterName ?? this.counterName,
      isCalled: isCalled ?? this.isCalled,
    );
  }
}
