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
import 'ticket.dart' as _i2;
import 'package:queue_server/src/generated/protocol.dart' as _i3;

/// One finished visit in the customer's own history.
abstract class VisitInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  VisitInfo._({
    required this.ticket,
    required this.businessName,
    required this.branchName,
    required this.serviceName,
  });

  factory VisitInfo({
    required _i2.Ticket ticket,
    required String businessName,
    required String branchName,
    required String serviceName,
  }) = _VisitInfoImpl;

  factory VisitInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return VisitInfo(
      ticket: _i3.Protocol().deserialize<_i2.Ticket>(
        jsonSerialization['ticket'],
      ),
      businessName: jsonSerialization['businessName'] as String,
      branchName: jsonSerialization['branchName'] as String,
      serviceName: jsonSerialization['serviceName'] as String,
    );
  }

  _i2.Ticket ticket;

  String businessName;

  String branchName;

  String serviceName;

  /// Returns a shallow copy of this [VisitInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  VisitInfo copyWith({
    _i2.Ticket? ticket,
    String? businessName,
    String? branchName,
    String? serviceName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VisitInfo',
      'ticket': ticket.toJson(),
      'businessName': businessName,
      'branchName': branchName,
      'serviceName': serviceName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VisitInfo',
      'ticket': ticket.toJsonForProtocol(),
      'businessName': businessName,
      'branchName': branchName,
      'serviceName': serviceName,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _VisitInfoImpl extends VisitInfo {
  _VisitInfoImpl({
    required _i2.Ticket ticket,
    required String businessName,
    required String branchName,
    required String serviceName,
  }) : super._(
         ticket: ticket,
         businessName: businessName,
         branchName: branchName,
         serviceName: serviceName,
       );

  /// Returns a shallow copy of this [VisitInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  VisitInfo copyWith({
    _i2.Ticket? ticket,
    String? businessName,
    String? branchName,
    String? serviceName,
  }) {
    return VisitInfo(
      ticket: ticket ?? this.ticket.copyWith(),
      businessName: businessName ?? this.businessName,
      branchName: branchName ?? this.branchName,
      serviceName: serviceName ?? this.serviceName,
    );
  }
}
