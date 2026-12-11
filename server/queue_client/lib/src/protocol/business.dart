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

import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'package:queue_client/src/protocol/protocol.dart' as _i2;

/// A registered organisation (tenant). Every other row carries its id.
abstract class Business implements _i1.SerializableModel {
  Business._({
    this.id,
    required this.name,
    required this.slug,
    required this.type,
    required this.status,
    this.modules,
    bool? listedInDiscovery,
    this.ownerUserId,
    required this.createdAt,
  }) : listedInDiscovery = listedInDiscovery ?? true;

  factory Business({
    int? id,
    required String name,
    required String slug,
    required String type,
    required String status,
    List<String>? modules,
    bool? listedInDiscovery,
    int? ownerUserId,
    required DateTime createdAt,
  }) = _BusinessImpl;

  factory Business.fromJson(Map<String, dynamic> jsonSerialization) {
    return Business(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      type: jsonSerialization['type'] as String,
      status: jsonSerialization['status'] as String,
      modules: jsonSerialization['modules'] == null
          ? null
          : _i2.Protocol().deserialize<List<String>>(
              jsonSerialization['modules'],
            ),
      listedInDiscovery: jsonSerialization['listedInDiscovery'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['listedInDiscovery'],
            ),
      ownerUserId: jsonSerialization['ownerUserId'] as int?,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String slug;

  /// barber | salon | clinic | hospital | bank | lab | other (queue_domain BusinessType)
  String type;

  /// pending | approved | suspended
  String status;

  /// queue | appointments | triage | beds. Null = defaults for the type.
  List<String>? modules;

  /// FR-35: shown in customer search.
  bool listedInDiscovery;

  /// Who registered it (platform admin sees their phone).
  int? ownerUserId;

  DateTime createdAt;

  /// Returns a shallow copy of this [Business]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Business copyWith({
    int? id,
    String? name,
    String? slug,
    String? type,
    String? status,
    List<String>? modules,
    bool? listedInDiscovery,
    int? ownerUserId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Business',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      'type': type,
      'status': status,
      if (modules != null) 'modules': modules?.toJson(),
      'listedInDiscovery': listedInDiscovery,
      if (ownerUserId != null) 'ownerUserId': ownerUserId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BusinessImpl extends Business {
  _BusinessImpl({
    int? id,
    required String name,
    required String slug,
    required String type,
    required String status,
    List<String>? modules,
    bool? listedInDiscovery,
    int? ownerUserId,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         slug: slug,
         type: type,
         status: status,
         modules: modules,
         listedInDiscovery: listedInDiscovery,
         ownerUserId: ownerUserId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Business]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Business copyWith({
    Object? id = _Undefined,
    String? name,
    String? slug,
    String? type,
    String? status,
    Object? modules = _Undefined,
    bool? listedInDiscovery,
    Object? ownerUserId = _Undefined,
    DateTime? createdAt,
  }) {
    return Business(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      type: type ?? this.type,
      status: status ?? this.status,
      modules: modules is List<String>?
          ? modules
          : this.modules?.map((e0) => e0).toList(),
      listedInDiscovery: listedInDiscovery ?? this.listedInDiscovery,
      ownerUserId: ownerUserId is int? ? ownerUserId : this.ownerUserId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
