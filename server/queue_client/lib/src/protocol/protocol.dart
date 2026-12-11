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
import 'app_exception.dart' as _i2;
import 'bed.dart' as _i3;
import 'bed_allocation.dart' as _i4;
import 'bed_info.dart' as _i5;
import 'bed_waitlist_entry.dart' as _i6;
import 'board_row.dart' as _i7;
import 'branch.dart' as _i8;
import 'branch_card.dart' as _i9;
import 'branch_event.dart' as _i10;
import 'branch_info.dart' as _i11;
import 'business.dart' as _i12;
import 'business_listing_info.dart' as _i13;
import 'candidate_info.dart' as _i14;
import 'counter.dart' as _i15;
import 'counter_day.dart' as _i16;
import 'display_info.dart' as _i17;
import 'guest_join.dart' as _i18;
import 'issue_report.dart' as _i19;
import 'me_info.dart' as _i20;
import 'outbound_message.dart' as _i21;
import 'overview_info.dart' as _i22;
import 'provider_info.dart' as _i23;
import 'report_data.dart' as _i24;
import 'service.dart' as _i25;
import 'service_info.dart' as _i26;
import 'serving_info.dart' as _i27;
import 'slot_info.dart' as _i28;
import 'staff_at.dart' as _i29;
import 'staff_branch_info.dart' as _i30;
import 'staff_member.dart' as _i31;
import 'stay_span.dart' as _i32;
import 'ticket.dart' as _i33;
import 'ticket_event.dart' as _i34;
import 'ticket_position.dart' as _i35;
import 'venue_info.dart' as _i36;
import 'visit_info.dart' as _i37;
import 'waitlist_info.dart' as _i38;
import 'ward.dart' as _i39;
import 'ward_info.dart' as _i40;
import 'package:queue_client/src/protocol/business_listing_info.dart' as _i41;
import 'package:queue_client/src/protocol/ward_info.dart' as _i42;
import 'package:queue_client/src/protocol/candidate_info.dart' as _i43;
import 'package:queue_client/src/protocol/branch_card.dart' as _i44;
import 'package:queue_client/src/protocol/ticket.dart' as _i45;
import 'package:queue_client/src/protocol/visit_info.dart' as _i46;
import 'package:queue_client/src/protocol/slot_info.dart' as _i47;
import 'package:queue_client/src/protocol/issue_report.dart' as _i48;
import 'package:queue_client/src/protocol/business.dart' as _i49;
import 'package:queue_client/src/protocol/branch.dart' as _i50;
import 'package:queue_client/src/protocol/service.dart' as _i51;
import 'package:queue_client/src/protocol/counter.dart' as _i52;
import 'package:queue_client/src/protocol/outbound_message.dart' as _i53;
import 'package:queue_client/src/protocol/staff_member.dart' as _i54;
import 'package:queue_client/src/protocol/staff_branch_info.dart' as _i55;
import 'package:queue_client/src/protocol/board_row.dart' as _i56;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i57;
export 'app_exception.dart';
export 'bed.dart';
export 'bed_allocation.dart';
export 'bed_info.dart';
export 'bed_waitlist_entry.dart';
export 'board_row.dart';
export 'branch.dart';
export 'branch_card.dart';
export 'branch_event.dart';
export 'branch_info.dart';
export 'business.dart';
export 'business_listing_info.dart';
export 'candidate_info.dart';
export 'counter.dart';
export 'counter_day.dart';
export 'display_info.dart';
export 'guest_join.dart';
export 'issue_report.dart';
export 'me_info.dart';
export 'outbound_message.dart';
export 'overview_info.dart';
export 'provider_info.dart';
export 'report_data.dart';
export 'service.dart';
export 'service_info.dart';
export 'serving_info.dart';
export 'slot_info.dart';
export 'staff_at.dart';
export 'staff_branch_info.dart';
export 'staff_member.dart';
export 'stay_span.dart';
export 'ticket.dart';
export 'ticket_event.dart';
export 'ticket_position.dart';
export 'venue_info.dart';
export 'visit_info.dart';
export 'waitlist_info.dart';
export 'ward.dart';
export 'ward_info.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AppException) {
      return _i2.AppException.fromJson(data) as T;
    }
    if (t == _i3.Bed) {
      return _i3.Bed.fromJson(data) as T;
    }
    if (t == _i4.BedAllocation) {
      return _i4.BedAllocation.fromJson(data) as T;
    }
    if (t == _i5.BedInfo) {
      return _i5.BedInfo.fromJson(data) as T;
    }
    if (t == _i6.BedWaitlistEntry) {
      return _i6.BedWaitlistEntry.fromJson(data) as T;
    }
    if (t == _i7.BoardRow) {
      return _i7.BoardRow.fromJson(data) as T;
    }
    if (t == _i8.Branch) {
      return _i8.Branch.fromJson(data) as T;
    }
    if (t == _i9.BranchCard) {
      return _i9.BranchCard.fromJson(data) as T;
    }
    if (t == _i10.BranchEvent) {
      return _i10.BranchEvent.fromJson(data) as T;
    }
    if (t == _i11.BranchInfo) {
      return _i11.BranchInfo.fromJson(data) as T;
    }
    if (t == _i12.Business) {
      return _i12.Business.fromJson(data) as T;
    }
    if (t == _i13.BusinessListingInfo) {
      return _i13.BusinessListingInfo.fromJson(data) as T;
    }
    if (t == _i14.CandidateInfo) {
      return _i14.CandidateInfo.fromJson(data) as T;
    }
    if (t == _i15.Counter) {
      return _i15.Counter.fromJson(data) as T;
    }
    if (t == _i16.CounterDay) {
      return _i16.CounterDay.fromJson(data) as T;
    }
    if (t == _i17.DisplayInfo) {
      return _i17.DisplayInfo.fromJson(data) as T;
    }
    if (t == _i18.GuestJoin) {
      return _i18.GuestJoin.fromJson(data) as T;
    }
    if (t == _i19.IssueReport) {
      return _i19.IssueReport.fromJson(data) as T;
    }
    if (t == _i20.MeInfo) {
      return _i20.MeInfo.fromJson(data) as T;
    }
    if (t == _i21.OutboundMessage) {
      return _i21.OutboundMessage.fromJson(data) as T;
    }
    if (t == _i22.OverviewInfo) {
      return _i22.OverviewInfo.fromJson(data) as T;
    }
    if (t == _i23.ProviderInfo) {
      return _i23.ProviderInfo.fromJson(data) as T;
    }
    if (t == _i24.ReportData) {
      return _i24.ReportData.fromJson(data) as T;
    }
    if (t == _i25.Service) {
      return _i25.Service.fromJson(data) as T;
    }
    if (t == _i26.ServiceInfo) {
      return _i26.ServiceInfo.fromJson(data) as T;
    }
    if (t == _i27.ServingInfo) {
      return _i27.ServingInfo.fromJson(data) as T;
    }
    if (t == _i28.SlotInfo) {
      return _i28.SlotInfo.fromJson(data) as T;
    }
    if (t == _i29.StaffAt) {
      return _i29.StaffAt.fromJson(data) as T;
    }
    if (t == _i30.StaffBranchInfo) {
      return _i30.StaffBranchInfo.fromJson(data) as T;
    }
    if (t == _i31.StaffMember) {
      return _i31.StaffMember.fromJson(data) as T;
    }
    if (t == _i32.StaySpan) {
      return _i32.StaySpan.fromJson(data) as T;
    }
    if (t == _i33.Ticket) {
      return _i33.Ticket.fromJson(data) as T;
    }
    if (t == _i34.TicketEvent) {
      return _i34.TicketEvent.fromJson(data) as T;
    }
    if (t == _i35.TicketPosition) {
      return _i35.TicketPosition.fromJson(data) as T;
    }
    if (t == _i36.VenueInfo) {
      return _i36.VenueInfo.fromJson(data) as T;
    }
    if (t == _i37.VisitInfo) {
      return _i37.VisitInfo.fromJson(data) as T;
    }
    if (t == _i38.WaitlistInfo) {
      return _i38.WaitlistInfo.fromJson(data) as T;
    }
    if (t == _i39.Ward) {
      return _i39.Ward.fromJson(data) as T;
    }
    if (t == _i40.WardInfo) {
      return _i40.WardInfo.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AppException?>()) {
      return (data != null ? _i2.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.Bed?>()) {
      return (data != null ? _i3.Bed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.BedAllocation?>()) {
      return (data != null ? _i4.BedAllocation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.BedInfo?>()) {
      return (data != null ? _i5.BedInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.BedWaitlistEntry?>()) {
      return (data != null ? _i6.BedWaitlistEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.BoardRow?>()) {
      return (data != null ? _i7.BoardRow.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.Branch?>()) {
      return (data != null ? _i8.Branch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.BranchCard?>()) {
      return (data != null ? _i9.BranchCard.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.BranchEvent?>()) {
      return (data != null ? _i10.BranchEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.BranchInfo?>()) {
      return (data != null ? _i11.BranchInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.Business?>()) {
      return (data != null ? _i12.Business.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.BusinessListingInfo?>()) {
      return (data != null ? _i13.BusinessListingInfo.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i14.CandidateInfo?>()) {
      return (data != null ? _i14.CandidateInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.Counter?>()) {
      return (data != null ? _i15.Counter.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.CounterDay?>()) {
      return (data != null ? _i16.CounterDay.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.DisplayInfo?>()) {
      return (data != null ? _i17.DisplayInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.GuestJoin?>()) {
      return (data != null ? _i18.GuestJoin.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.IssueReport?>()) {
      return (data != null ? _i19.IssueReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.MeInfo?>()) {
      return (data != null ? _i20.MeInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.OutboundMessage?>()) {
      return (data != null ? _i21.OutboundMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.OverviewInfo?>()) {
      return (data != null ? _i22.OverviewInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.ProviderInfo?>()) {
      return (data != null ? _i23.ProviderInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.ReportData?>()) {
      return (data != null ? _i24.ReportData.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i25.Service?>()) {
      return (data != null ? _i25.Service.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.ServiceInfo?>()) {
      return (data != null ? _i26.ServiceInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.ServingInfo?>()) {
      return (data != null ? _i27.ServingInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.SlotInfo?>()) {
      return (data != null ? _i28.SlotInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.StaffAt?>()) {
      return (data != null ? _i29.StaffAt.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.StaffBranchInfo?>()) {
      return (data != null ? _i30.StaffBranchInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.StaffMember?>()) {
      return (data != null ? _i31.StaffMember.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.StaySpan?>()) {
      return (data != null ? _i32.StaySpan.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.Ticket?>()) {
      return (data != null ? _i33.Ticket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.TicketEvent?>()) {
      return (data != null ? _i34.TicketEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.TicketPosition?>()) {
      return (data != null ? _i35.TicketPosition.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.VenueInfo?>()) {
      return (data != null ? _i36.VenueInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.VisitInfo?>()) {
      return (data != null ? _i37.VisitInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.WaitlistInfo?>()) {
      return (data != null ? _i38.WaitlistInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.Ward?>()) {
      return (data != null ? _i39.Ward.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.WardInfo?>()) {
      return (data != null ? _i40.WardInfo.fromJson(data) : null) as T;
    }
    if (t == List<_i26.ServiceInfo>) {
      return (data as List)
              .map((e) => deserialize<_i26.ServiceInfo>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i27.ServingInfo>) {
      return (data as List)
              .map((e) => deserialize<_i27.ServingInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i29.StaffAt>) {
      return (data as List).map((e) => deserialize<_i29.StaffAt>(e)).toList()
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<_i36.VenueInfo>) {
      return (data as List).map((e) => deserialize<_i36.VenueInfo>(e)).toList()
          as T;
    }
    if (t == List<_i33.Ticket>) {
      return (data as List).map((e) => deserialize<_i33.Ticket>(e)).toList()
          as T;
    }
    if (t == List<_i25.Service>) {
      return (data as List).map((e) => deserialize<_i25.Service>(e)).toList()
          as T;
    }
    if (t == List<_i15.Counter>) {
      return (data as List).map((e) => deserialize<_i15.Counter>(e)).toList()
          as T;
    }
    if (t == List<_i32.StaySpan>) {
      return (data as List).map((e) => deserialize<_i32.StaySpan>(e)).toList()
          as T;
    }
    if (t == List<_i23.ProviderInfo>) {
      return (data as List)
              .map((e) => deserialize<_i23.ProviderInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i5.BedInfo>) {
      return (data as List).map((e) => deserialize<_i5.BedInfo>(e)).toList()
          as T;
    }
    if (t == List<_i38.WaitlistInfo>) {
      return (data as List)
              .map((e) => deserialize<_i38.WaitlistInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i41.BusinessListingInfo>) {
      return (data as List)
              .map((e) => deserialize<_i41.BusinessListingInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i42.WardInfo>) {
      return (data as List).map((e) => deserialize<_i42.WardInfo>(e)).toList()
          as T;
    }
    if (t == List<_i43.CandidateInfo>) {
      return (data as List)
              .map((e) => deserialize<_i43.CandidateInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i44.BranchCard>) {
      return (data as List).map((e) => deserialize<_i44.BranchCard>(e)).toList()
          as T;
    }
    if (t == List<_i45.Ticket>) {
      return (data as List).map((e) => deserialize<_i45.Ticket>(e)).toList()
          as T;
    }
    if (t == List<_i46.VisitInfo>) {
      return (data as List).map((e) => deserialize<_i46.VisitInfo>(e)).toList()
          as T;
    }
    if (t == List<_i47.SlotInfo>) {
      return (data as List).map((e) => deserialize<_i47.SlotInfo>(e)).toList()
          as T;
    }
    if (t == List<_i48.IssueReport>) {
      return (data as List)
              .map((e) => deserialize<_i48.IssueReport>(e))
              .toList()
          as T;
    }
    if (t == List<_i49.Business>) {
      return (data as List).map((e) => deserialize<_i49.Business>(e)).toList()
          as T;
    }
    if (t == List<_i50.Branch>) {
      return (data as List).map((e) => deserialize<_i50.Branch>(e)).toList()
          as T;
    }
    if (t == List<_i51.Service>) {
      return (data as List).map((e) => deserialize<_i51.Service>(e)).toList()
          as T;
    }
    if (t == List<_i52.Counter>) {
      return (data as List).map((e) => deserialize<_i52.Counter>(e)).toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i53.OutboundMessage>) {
      return (data as List)
              .map((e) => deserialize<_i53.OutboundMessage>(e))
              .toList()
          as T;
    }
    if (t == List<_i54.StaffMember>) {
      return (data as List)
              .map((e) => deserialize<_i54.StaffMember>(e))
              .toList()
          as T;
    }
    if (t == List<_i55.StaffBranchInfo>) {
      return (data as List)
              .map((e) => deserialize<_i55.StaffBranchInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i56.BoardRow>) {
      return (data as List).map((e) => deserialize<_i56.BoardRow>(e)).toList()
          as T;
    }
    try {
      return _i57.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AppException => 'AppException',
      _i3.Bed => 'Bed',
      _i4.BedAllocation => 'BedAllocation',
      _i5.BedInfo => 'BedInfo',
      _i6.BedWaitlistEntry => 'BedWaitlistEntry',
      _i7.BoardRow => 'BoardRow',
      _i8.Branch => 'Branch',
      _i9.BranchCard => 'BranchCard',
      _i10.BranchEvent => 'BranchEvent',
      _i11.BranchInfo => 'BranchInfo',
      _i12.Business => 'Business',
      _i13.BusinessListingInfo => 'BusinessListingInfo',
      _i14.CandidateInfo => 'CandidateInfo',
      _i15.Counter => 'Counter',
      _i16.CounterDay => 'CounterDay',
      _i17.DisplayInfo => 'DisplayInfo',
      _i18.GuestJoin => 'GuestJoin',
      _i19.IssueReport => 'IssueReport',
      _i20.MeInfo => 'MeInfo',
      _i21.OutboundMessage => 'OutboundMessage',
      _i22.OverviewInfo => 'OverviewInfo',
      _i23.ProviderInfo => 'ProviderInfo',
      _i24.ReportData => 'ReportData',
      _i25.Service => 'Service',
      _i26.ServiceInfo => 'ServiceInfo',
      _i27.ServingInfo => 'ServingInfo',
      _i28.SlotInfo => 'SlotInfo',
      _i29.StaffAt => 'StaffAt',
      _i30.StaffBranchInfo => 'StaffBranchInfo',
      _i31.StaffMember => 'StaffMember',
      _i32.StaySpan => 'StaySpan',
      _i33.Ticket => 'Ticket',
      _i34.TicketEvent => 'TicketEvent',
      _i35.TicketPosition => 'TicketPosition',
      _i36.VenueInfo => 'VenueInfo',
      _i37.VisitInfo => 'VisitInfo',
      _i38.WaitlistInfo => 'WaitlistInfo',
      _i39.Ward => 'Ward',
      _i40.WardInfo => 'WardInfo',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('queue.', '');
    }

    switch (data) {
      case _i2.AppException():
        return 'AppException';
      case _i3.Bed():
        return 'Bed';
      case _i4.BedAllocation():
        return 'BedAllocation';
      case _i5.BedInfo():
        return 'BedInfo';
      case _i6.BedWaitlistEntry():
        return 'BedWaitlistEntry';
      case _i7.BoardRow():
        return 'BoardRow';
      case _i8.Branch():
        return 'Branch';
      case _i9.BranchCard():
        return 'BranchCard';
      case _i10.BranchEvent():
        return 'BranchEvent';
      case _i11.BranchInfo():
        return 'BranchInfo';
      case _i12.Business():
        return 'Business';
      case _i13.BusinessListingInfo():
        return 'BusinessListingInfo';
      case _i14.CandidateInfo():
        return 'CandidateInfo';
      case _i15.Counter():
        return 'Counter';
      case _i16.CounterDay():
        return 'CounterDay';
      case _i17.DisplayInfo():
        return 'DisplayInfo';
      case _i18.GuestJoin():
        return 'GuestJoin';
      case _i19.IssueReport():
        return 'IssueReport';
      case _i20.MeInfo():
        return 'MeInfo';
      case _i21.OutboundMessage():
        return 'OutboundMessage';
      case _i22.OverviewInfo():
        return 'OverviewInfo';
      case _i23.ProviderInfo():
        return 'ProviderInfo';
      case _i24.ReportData():
        return 'ReportData';
      case _i25.Service():
        return 'Service';
      case _i26.ServiceInfo():
        return 'ServiceInfo';
      case _i27.ServingInfo():
        return 'ServingInfo';
      case _i28.SlotInfo():
        return 'SlotInfo';
      case _i29.StaffAt():
        return 'StaffAt';
      case _i30.StaffBranchInfo():
        return 'StaffBranchInfo';
      case _i31.StaffMember():
        return 'StaffMember';
      case _i32.StaySpan():
        return 'StaySpan';
      case _i33.Ticket():
        return 'Ticket';
      case _i34.TicketEvent():
        return 'TicketEvent';
      case _i35.TicketPosition():
        return 'TicketPosition';
      case _i36.VenueInfo():
        return 'VenueInfo';
      case _i37.VisitInfo():
        return 'VisitInfo';
      case _i38.WaitlistInfo():
        return 'WaitlistInfo';
      case _i39.Ward():
        return 'Ward';
      case _i40.WardInfo():
        return 'WardInfo';
    }
    className = _i57.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i2.AppException>(data['data']);
    }
    if (dataClassName == 'Bed') {
      return deserialize<_i3.Bed>(data['data']);
    }
    if (dataClassName == 'BedAllocation') {
      return deserialize<_i4.BedAllocation>(data['data']);
    }
    if (dataClassName == 'BedInfo') {
      return deserialize<_i5.BedInfo>(data['data']);
    }
    if (dataClassName == 'BedWaitlistEntry') {
      return deserialize<_i6.BedWaitlistEntry>(data['data']);
    }
    if (dataClassName == 'BoardRow') {
      return deserialize<_i7.BoardRow>(data['data']);
    }
    if (dataClassName == 'Branch') {
      return deserialize<_i8.Branch>(data['data']);
    }
    if (dataClassName == 'BranchCard') {
      return deserialize<_i9.BranchCard>(data['data']);
    }
    if (dataClassName == 'BranchEvent') {
      return deserialize<_i10.BranchEvent>(data['data']);
    }
    if (dataClassName == 'BranchInfo') {
      return deserialize<_i11.BranchInfo>(data['data']);
    }
    if (dataClassName == 'Business') {
      return deserialize<_i12.Business>(data['data']);
    }
    if (dataClassName == 'BusinessListingInfo') {
      return deserialize<_i13.BusinessListingInfo>(data['data']);
    }
    if (dataClassName == 'CandidateInfo') {
      return deserialize<_i14.CandidateInfo>(data['data']);
    }
    if (dataClassName == 'Counter') {
      return deserialize<_i15.Counter>(data['data']);
    }
    if (dataClassName == 'CounterDay') {
      return deserialize<_i16.CounterDay>(data['data']);
    }
    if (dataClassName == 'DisplayInfo') {
      return deserialize<_i17.DisplayInfo>(data['data']);
    }
    if (dataClassName == 'GuestJoin') {
      return deserialize<_i18.GuestJoin>(data['data']);
    }
    if (dataClassName == 'IssueReport') {
      return deserialize<_i19.IssueReport>(data['data']);
    }
    if (dataClassName == 'MeInfo') {
      return deserialize<_i20.MeInfo>(data['data']);
    }
    if (dataClassName == 'OutboundMessage') {
      return deserialize<_i21.OutboundMessage>(data['data']);
    }
    if (dataClassName == 'OverviewInfo') {
      return deserialize<_i22.OverviewInfo>(data['data']);
    }
    if (dataClassName == 'ProviderInfo') {
      return deserialize<_i23.ProviderInfo>(data['data']);
    }
    if (dataClassName == 'ReportData') {
      return deserialize<_i24.ReportData>(data['data']);
    }
    if (dataClassName == 'Service') {
      return deserialize<_i25.Service>(data['data']);
    }
    if (dataClassName == 'ServiceInfo') {
      return deserialize<_i26.ServiceInfo>(data['data']);
    }
    if (dataClassName == 'ServingInfo') {
      return deserialize<_i27.ServingInfo>(data['data']);
    }
    if (dataClassName == 'SlotInfo') {
      return deserialize<_i28.SlotInfo>(data['data']);
    }
    if (dataClassName == 'StaffAt') {
      return deserialize<_i29.StaffAt>(data['data']);
    }
    if (dataClassName == 'StaffBranchInfo') {
      return deserialize<_i30.StaffBranchInfo>(data['data']);
    }
    if (dataClassName == 'StaffMember') {
      return deserialize<_i31.StaffMember>(data['data']);
    }
    if (dataClassName == 'StaySpan') {
      return deserialize<_i32.StaySpan>(data['data']);
    }
    if (dataClassName == 'Ticket') {
      return deserialize<_i33.Ticket>(data['data']);
    }
    if (dataClassName == 'TicketEvent') {
      return deserialize<_i34.TicketEvent>(data['data']);
    }
    if (dataClassName == 'TicketPosition') {
      return deserialize<_i35.TicketPosition>(data['data']);
    }
    if (dataClassName == 'VenueInfo') {
      return deserialize<_i36.VenueInfo>(data['data']);
    }
    if (dataClassName == 'VisitInfo') {
      return deserialize<_i37.VisitInfo>(data['data']);
    }
    if (dataClassName == 'WaitlistInfo') {
      return deserialize<_i38.WaitlistInfo>(data['data']);
    }
    if (dataClassName == 'Ward') {
      return deserialize<_i39.Ward>(data['data']);
    }
    if (dataClassName == 'WardInfo') {
      return deserialize<_i40.WardInfo>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i57.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i57.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
