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
import 'ward.dart' as _i2;
import 'bed_info.dart' as _i3;
import 'waitlist_info.dart' as _i4;
import 'package:queue_server/src/generated/protocol.dart' as _i5;

abstract class WardInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  WardInfo._({
    required this.ward,
    required this.beds,
    required this.waitlist,
  });

  factory WardInfo({
    required _i2.Ward ward,
    required List<_i3.BedInfo> beds,
    required List<_i4.WaitlistInfo> waitlist,
  }) = _WardInfoImpl;

  factory WardInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return WardInfo(
      ward: _i5.Protocol().deserialize<_i2.Ward>(jsonSerialization['ward']),
      beds: _i5.Protocol().deserialize<List<_i3.BedInfo>>(
        jsonSerialization['beds'],
      ),
      waitlist: _i5.Protocol().deserialize<List<_i4.WaitlistInfo>>(
        jsonSerialization['waitlist'],
      ),
    );
  }

  _i2.Ward ward;

  List<_i3.BedInfo> beds;

  List<_i4.WaitlistInfo> waitlist;

  /// Returns a shallow copy of this [WardInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  WardInfo copyWith({
    _i2.Ward? ward,
    List<_i3.BedInfo>? beds,
    List<_i4.WaitlistInfo>? waitlist,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WardInfo',
      'ward': ward.toJson(),
      'beds': beds.toJson(valueToJson: (v) => v.toJson()),
      'waitlist': waitlist.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WardInfo',
      'ward': ward.toJsonForProtocol(),
      'beds': beds.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'waitlist': waitlist.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _WardInfoImpl extends WardInfo {
  _WardInfoImpl({
    required _i2.Ward ward,
    required List<_i3.BedInfo> beds,
    required List<_i4.WaitlistInfo> waitlist,
  }) : super._(
         ward: ward,
         beds: beds,
         waitlist: waitlist,
       );

  /// Returns a shallow copy of this [WardInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  WardInfo copyWith({
    _i2.Ward? ward,
    List<_i3.BedInfo>? beds,
    List<_i4.WaitlistInfo>? waitlist,
  }) {
    return WardInfo(
      ward: ward ?? this.ward.copyWith(),
      beds: beds ?? this.beds.map((e0) => e0.copyWith()).toList(),
      waitlist: waitlist ?? this.waitlist.map((e0) => e0.copyWith()).toList(),
    );
  }
}
