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

/// A physical location. Queues, token numbers and counters are per branch.
abstract class Branch implements _i1.SerializableModel {
  Branch._({
    this.id,
    required this.businessId,
    required this.name,
    String? address,
    this.lat,
    this.lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    this.scheduleJson,
    this.displayToken,
  }) : address = address ?? '',
       utcOffsetMinutes = utcOffsetMinutes ?? 300,
       requireCheckIn = requireCheckIn ?? false,
       noShowMinutes = noShowMinutes ?? 10,
       customerChoosesStaff = customerChoosesStaff ?? false,
       assignmentMode = assignmentMode ?? 'manual',
       notifyChannel = notifyChannel ?? 'off',
       nearTurnAt = nearTurnAt ?? 3;

  factory Branch({
    int? id,
    required int businessId,
    required String name,
    String? address,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    String? scheduleJson,
    String? displayToken,
  }) = _BranchImpl;

  factory Branch.fromJson(Map<String, dynamic> jsonSerialization) {
    return Branch(
      id: jsonSerialization['id'] as int?,
      businessId: jsonSerialization['businessId'] as int,
      name: jsonSerialization['name'] as String,
      address: jsonSerialization['address'] as String?,
      lat: (jsonSerialization['lat'] as num?)?.toDouble(),
      lng: (jsonSerialization['lng'] as num?)?.toDouble(),
      utcOffsetMinutes: jsonSerialization['utcOffsetMinutes'] as int?,
      requireCheckIn: jsonSerialization['requireCheckIn'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['requireCheckIn']),
      noShowMinutes: jsonSerialization['noShowMinutes'] as int?,
      customerChoosesStaff: jsonSerialization['customerChoosesStaff'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['customerChoosesStaff'],
            ),
      assignmentMode: jsonSerialization['assignmentMode'] as String?,
      notifyChannel: jsonSerialization['notifyChannel'] as String?,
      nearTurnAt: jsonSerialization['nearTurnAt'] as int?,
      scheduleJson: jsonSerialization['scheduleJson'] as String?,
      displayToken: jsonSerialization['displayToken'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int businessId;

  String name;

  String address;

  double? lat;

  double? lng;

  /// Branch-local time = UTC + this. Pakistan is +300 all year (no DST).
  int utcOffsetMinutes;

  bool requireCheckIn;

  int noShowMinutes;

  /// FR-29
  bool customerChoosesStaff;

  /// manual | auto
  String assignmentMode;

  /// FR-27: off | whatsapp | sms
  String notifyChannel;

  int nearTurnAt;

  /// BranchSchedule as JSON (queue_domain schedule codec). Null = default hours.
  String? scheduleJson;

  /// Waiting-room display link secret (FR-17).
  String? displayToken;

  /// Returns a shallow copy of this [Branch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Branch copyWith({
    int? id,
    int? businessId,
    String? name,
    String? address,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    String? scheduleJson,
    String? displayToken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Branch',
      if (id != null) 'id': id,
      'businessId': businessId,
      'name': name,
      'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'utcOffsetMinutes': utcOffsetMinutes,
      'requireCheckIn': requireCheckIn,
      'noShowMinutes': noShowMinutes,
      'customerChoosesStaff': customerChoosesStaff,
      'assignmentMode': assignmentMode,
      'notifyChannel': notifyChannel,
      'nearTurnAt': nearTurnAt,
      if (scheduleJson != null) 'scheduleJson': scheduleJson,
      if (displayToken != null) 'displayToken': displayToken,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BranchImpl extends Branch {
  _BranchImpl({
    int? id,
    required int businessId,
    required String name,
    String? address,
    double? lat,
    double? lng,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    String? scheduleJson,
    String? displayToken,
  }) : super._(
         id: id,
         businessId: businessId,
         name: name,
         address: address,
         lat: lat,
         lng: lng,
         utcOffsetMinutes: utcOffsetMinutes,
         requireCheckIn: requireCheckIn,
         noShowMinutes: noShowMinutes,
         customerChoosesStaff: customerChoosesStaff,
         assignmentMode: assignmentMode,
         notifyChannel: notifyChannel,
         nearTurnAt: nearTurnAt,
         scheduleJson: scheduleJson,
         displayToken: displayToken,
       );

  /// Returns a shallow copy of this [Branch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Branch copyWith({
    Object? id = _Undefined,
    int? businessId,
    String? name,
    String? address,
    Object? lat = _Undefined,
    Object? lng = _Undefined,
    int? utcOffsetMinutes,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    String? assignmentMode,
    String? notifyChannel,
    int? nearTurnAt,
    Object? scheduleJson = _Undefined,
    Object? displayToken = _Undefined,
  }) {
    return Branch(
      id: id is int? ? id : this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat is double? ? lat : this.lat,
      lng: lng is double? ? lng : this.lng,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      requireCheckIn: requireCheckIn ?? this.requireCheckIn,
      noShowMinutes: noShowMinutes ?? this.noShowMinutes,
      customerChoosesStaff: customerChoosesStaff ?? this.customerChoosesStaff,
      assignmentMode: assignmentMode ?? this.assignmentMode,
      notifyChannel: notifyChannel ?? this.notifyChannel,
      nearTurnAt: nearTurnAt ?? this.nearTurnAt,
      scheduleJson: scheduleJson is String? ? scheduleJson : this.scheduleJson,
      displayToken: displayToken is String? ? displayToken : this.displayToken,
    );
  }
}
