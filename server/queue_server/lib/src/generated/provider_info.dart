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

abstract class ProviderInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ProviderInfo._({
    required this.counterId,
    required this.name,
    required this.isOpen,
    required this.peopleAhead,
    required this.estimateMinMinutes,
    required this.estimateMaxMinutes,
  });

  factory ProviderInfo({
    required int counterId,
    required String name,
    required bool isOpen,
    required int peopleAhead,
    required int estimateMinMinutes,
    required int estimateMaxMinutes,
  }) = _ProviderInfoImpl;

  factory ProviderInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProviderInfo(
      counterId: jsonSerialization['counterId'] as int,
      name: jsonSerialization['name'] as String,
      isOpen: _i1.BoolJsonExtension.fromJson(jsonSerialization['isOpen']),
      peopleAhead: jsonSerialization['peopleAhead'] as int,
      estimateMinMinutes: jsonSerialization['estimateMinMinutes'] as int,
      estimateMaxMinutes: jsonSerialization['estimateMaxMinutes'] as int,
    );
  }

  int counterId;

  String name;

  bool isOpen;

  int peopleAhead;

  int estimateMinMinutes;

  int estimateMaxMinutes;

  /// Returns a shallow copy of this [ProviderInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ProviderInfo copyWith({
    int? counterId,
    String? name,
    bool? isOpen,
    int? peopleAhead,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProviderInfo',
      'counterId': counterId,
      'name': name,
      'isOpen': isOpen,
      'peopleAhead': peopleAhead,
      'estimateMinMinutes': estimateMinMinutes,
      'estimateMaxMinutes': estimateMaxMinutes,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProviderInfo',
      'counterId': counterId,
      'name': name,
      'isOpen': isOpen,
      'peopleAhead': peopleAhead,
      'estimateMinMinutes': estimateMinMinutes,
      'estimateMaxMinutes': estimateMaxMinutes,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ProviderInfoImpl extends ProviderInfo {
  _ProviderInfoImpl({
    required int counterId,
    required String name,
    required bool isOpen,
    required int peopleAhead,
    required int estimateMinMinutes,
    required int estimateMaxMinutes,
  }) : super._(
         counterId: counterId,
         name: name,
         isOpen: isOpen,
         peopleAhead: peopleAhead,
         estimateMinMinutes: estimateMinMinutes,
         estimateMaxMinutes: estimateMaxMinutes,
       );

  /// Returns a shallow copy of this [ProviderInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ProviderInfo copyWith({
    int? counterId,
    String? name,
    bool? isOpen,
    int? peopleAhead,
    int? estimateMinMinutes,
    int? estimateMaxMinutes,
  }) {
    return ProviderInfo(
      counterId: counterId ?? this.counterId,
      name: name ?? this.name,
      isOpen: isOpen ?? this.isOpen,
      peopleAhead: peopleAhead ?? this.peopleAhead,
      estimateMinMinutes: estimateMinMinutes ?? this.estimateMinMinutes,
      estimateMaxMinutes: estimateMaxMinutes ?? this.estimateMaxMinutes,
    );
  }
}
