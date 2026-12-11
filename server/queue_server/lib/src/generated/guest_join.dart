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

/// FR-25: a guest ticket and the secret for its link (shown once).
abstract class GuestJoin
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GuestJoin._({
    required this.ticket,
    required this.accessToken,
  });

  factory GuestJoin({
    required _i2.Ticket ticket,
    required String accessToken,
  }) = _GuestJoinImpl;

  factory GuestJoin.fromJson(Map<String, dynamic> jsonSerialization) {
    return GuestJoin(
      ticket: _i3.Protocol().deserialize<_i2.Ticket>(
        jsonSerialization['ticket'],
      ),
      accessToken: jsonSerialization['accessToken'] as String,
    );
  }

  _i2.Ticket ticket;

  String accessToken;

  /// Returns a shallow copy of this [GuestJoin]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GuestJoin copyWith({
    _i2.Ticket? ticket,
    String? accessToken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GuestJoin',
      'ticket': ticket.toJson(),
      'accessToken': accessToken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GuestJoin',
      'ticket': ticket.toJsonForProtocol(),
      'accessToken': accessToken,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GuestJoinImpl extends GuestJoin {
  _GuestJoinImpl({
    required _i2.Ticket ticket,
    required String accessToken,
  }) : super._(
         ticket: ticket,
         accessToken: accessToken,
       );

  /// Returns a shallow copy of this [GuestJoin]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GuestJoin copyWith({
    _i2.Ticket? ticket,
    String? accessToken,
  }) {
    return GuestJoin(
      ticket: ticket ?? this.ticket.copyWith(),
      accessToken: accessToken ?? this.accessToken,
    );
  }
}
