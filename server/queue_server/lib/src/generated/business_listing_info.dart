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
import 'package:queue_server/src/generated/protocol.dart' as _i3;

abstract class BusinessListingInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BusinessListingInfo._({
    required this.business,
    required this.ownerPhone,
    this.branchName,
    this.address,
  });

  factory BusinessListingInfo({
    required _i2.Business business,
    required String ownerPhone,
    String? branchName,
    String? address,
  }) = _BusinessListingInfoImpl;

  factory BusinessListingInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return BusinessListingInfo(
      business: _i3.Protocol().deserialize<_i2.Business>(
        jsonSerialization['business'],
      ),
      ownerPhone: jsonSerialization['ownerPhone'] as String,
      branchName: jsonSerialization['branchName'] as String?,
      address: jsonSerialization['address'] as String?,
    );
  }

  _i2.Business business;

  String ownerPhone;

  String? branchName;

  String? address;

  /// Returns a shallow copy of this [BusinessListingInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BusinessListingInfo copyWith({
    _i2.Business? business,
    String? ownerPhone,
    String? branchName,
    String? address,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BusinessListingInfo',
      'business': business.toJson(),
      'ownerPhone': ownerPhone,
      if (branchName != null) 'branchName': branchName,
      if (address != null) 'address': address,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BusinessListingInfo',
      'business': business.toJsonForProtocol(),
      'ownerPhone': ownerPhone,
      if (branchName != null) 'branchName': branchName,
      if (address != null) 'address': address,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BusinessListingInfoImpl extends BusinessListingInfo {
  _BusinessListingInfoImpl({
    required _i2.Business business,
    required String ownerPhone,
    String? branchName,
    String? address,
  }) : super._(
         business: business,
         ownerPhone: ownerPhone,
         branchName: branchName,
         address: address,
       );

  /// Returns a shallow copy of this [BusinessListingInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BusinessListingInfo copyWith({
    _i2.Business? business,
    String? ownerPhone,
    Object? branchName = _Undefined,
    Object? address = _Undefined,
  }) {
    return BusinessListingInfo(
      business: business ?? this.business.copyWith(),
      ownerPhone: ownerPhone ?? this.ownerPhone,
      branchName: branchName is String? ? branchName : this.branchName,
      address: address is String? ? address : this.address,
    );
  }
}
