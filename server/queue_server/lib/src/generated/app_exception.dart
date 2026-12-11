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

/// Thrown to clients. code is an AppErrorCode wire value (ARCHITECTURE.md §3),
/// e.g. QUEUE_EMPTY, FORBIDDEN, INVALID_OTP.
abstract class AppException
    implements
        _i1.SerializableException,
        _i1.SerializableModel,
        _i1.ProtocolSerialization {
  AppException._({
    required this.code,
    this.message,
  });

  factory AppException({
    required String code,
    String? message,
  }) = _AppExceptionImpl;

  factory AppException.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppException(
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String?,
    );
  }

  String code;

  String? message;

  /// Returns a shallow copy of this [AppException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AppException copyWith({
    String? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppException',
      'code': code,
      if (message != null) 'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppException',
      'code': code,
      if (message != null) 'message': message,
    };
  }

  @override
  String toString() {
    return 'AppException(code: $code, message: $message)';
  }
}

class _Undefined {}

class _AppExceptionImpl extends AppException {
  _AppExceptionImpl({
    required String code,
    String? message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [AppException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AppException copyWith({
    String? code,
    Object? message = _Undefined,
  }) {
    return AppException(
      code: code ?? this.code,
      message: message is String? ? message : this.message,
    );
  }
}
