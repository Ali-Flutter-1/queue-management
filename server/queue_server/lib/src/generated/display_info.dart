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
import 'serving_info.dart' as _i2;
import 'package:queue_server/src/generated/protocol.dart' as _i3;

/// Waiting-room board (FR-17). Token numbers only, never names.
abstract class DisplayInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DisplayInfo._({
    required this.businessName,
    required this.branchName,
    required this.nowServing,
    required this.upNext,
    required this.waitingCount,
    required this.isOpen,
    this.checkInPayload,
  });

  factory DisplayInfo({
    required String businessName,
    required String branchName,
    required List<_i2.ServingInfo> nowServing,
    required List<int> upNext,
    required int waitingCount,
    required bool isOpen,
    String? checkInPayload,
  }) = _DisplayInfoImpl;

  factory DisplayInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return DisplayInfo(
      businessName: jsonSerialization['businessName'] as String,
      branchName: jsonSerialization['branchName'] as String,
      nowServing: _i3.Protocol().deserialize<List<_i2.ServingInfo>>(
        jsonSerialization['nowServing'],
      ),
      upNext: _i3.Protocol().deserialize<List<int>>(
        jsonSerialization['upNext'],
      ),
      waitingCount: jsonSerialization['waitingCount'] as int,
      isOpen: _i1.BoolJsonExtension.fromJson(jsonSerialization['isOpen']),
      checkInPayload: jsonSerialization['checkInPayload'] as String?,
    );
  }

  String businessName;

  String branchName;

  List<_i2.ServingInfo> nowServing;

  List<int> upNext;

  int waitingCount;

  bool isOpen;

  String? checkInPayload;

  /// Returns a shallow copy of this [DisplayInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DisplayInfo copyWith({
    String? businessName,
    String? branchName,
    List<_i2.ServingInfo>? nowServing,
    List<int>? upNext,
    int? waitingCount,
    bool? isOpen,
    String? checkInPayload,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DisplayInfo',
      'businessName': businessName,
      'branchName': branchName,
      'nowServing': nowServing.toJson(valueToJson: (v) => v.toJson()),
      'upNext': upNext.toJson(),
      'waitingCount': waitingCount,
      'isOpen': isOpen,
      if (checkInPayload != null) 'checkInPayload': checkInPayload,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DisplayInfo',
      'businessName': businessName,
      'branchName': branchName,
      'nowServing': nowServing.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'upNext': upNext.toJson(),
      'waitingCount': waitingCount,
      'isOpen': isOpen,
      if (checkInPayload != null) 'checkInPayload': checkInPayload,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DisplayInfoImpl extends DisplayInfo {
  _DisplayInfoImpl({
    required String businessName,
    required String branchName,
    required List<_i2.ServingInfo> nowServing,
    required List<int> upNext,
    required int waitingCount,
    required bool isOpen,
    String? checkInPayload,
  }) : super._(
         businessName: businessName,
         branchName: branchName,
         nowServing: nowServing,
         upNext: upNext,
         waitingCount: waitingCount,
         isOpen: isOpen,
         checkInPayload: checkInPayload,
       );

  /// Returns a shallow copy of this [DisplayInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DisplayInfo copyWith({
    String? businessName,
    String? branchName,
    List<_i2.ServingInfo>? nowServing,
    List<int>? upNext,
    int? waitingCount,
    bool? isOpen,
    Object? checkInPayload = _Undefined,
  }) {
    return DisplayInfo(
      businessName: businessName ?? this.businessName,
      branchName: branchName ?? this.branchName,
      nowServing:
          nowServing ?? this.nowServing.map((e0) => e0.copyWith()).toList(),
      upNext: upNext ?? this.upNext.map((e0) => e0).toList(),
      waitingCount: waitingCount ?? this.waitingCount,
      isOpen: isOpen ?? this.isOpen,
      checkInPayload: checkInPayload is String?
          ? checkInPayload
          : this.checkInPayload,
    );
  }
}
