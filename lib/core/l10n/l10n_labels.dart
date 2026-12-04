import '../domain/bed_status.dart';
import '../domain/entities.dart';
import '../domain/hospital.dart';
import '../domain/issue_report.dart';
import '../domain/notifications.dart';
import '../domain/queue_rules.dart';
import '../domain/roles.dart';
import '../domain/schedule.dart';
import '../domain/ticket_status.dart';
import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';

/// Translated labels for domain enums, kept in one place.
extension L10nLabels on AppLocalizations {
  String issueKind(IssueKind k) => switch (k) {
        IssueKind.wrongWait => issueWrongWait,
        IssueKind.missedTurn => issueMissedTurn,
        IssueKind.other => issueOther,
      };

  String businessType(BusinessType t) => switch (t) {
        BusinessType.barber => categoryBarber,
        BusinessType.salon => categorySalon,
        BusinessType.clinic => categoryClinic,
        BusinessType.hospital => categoryHospital,
        BusinessType.bank => categoryBank,
        BusinessType.lab => categoryLab,
        BusinessType.other => categoryOther,
      };

  String ticketStatus(TicketStatus s) => switch (s) {
        TicketStatus.booked => statusBooked,
        TicketStatus.waiting => statusWaiting,
        TicketStatus.called => statusCalled,
        TicketStatus.inService => statusInService,
        TicketStatus.completed => statusCompleted,
        TicketStatus.cancelled => statusCancelled,
        TicketStatus.noShow => statusNoShow,
      };

  String ticketAction(TicketAction a) => switch (a) {
        TicketAction.checkIn => actionCheckIn,
        TicketAction.call => actionCall,
        TicketAction.recall => actionRecall,
        TicketAction.start => actionStart,
        TicketAction.skip => actionSkip,
        TicketAction.noShow => actionNoShow,
        TicketAction.complete => actionComplete,
        TicketAction.transfer => actionTransfer,
        TicketAction.cancel => actionCancel,
      };

  String notifyChannel(NotifyChannel c) => switch (c) {
        NotifyChannel.off => notifyOff,
        NotifyChannel.whatsapp => notifyWhatsapp,
        NotifyChannel.sms => notifySms,
      };

  String messageChannel(MessageChannel c) => switch (c) {
        MessageChannel.push => notifyPush,
        MessageChannel.whatsapp => notifyWhatsapp,
        MessageChannel.sms => notifySms,
      };

  String messageType(MessageType t) => switch (t) {
        MessageType.confirmed => msgConfirmed,
        MessageType.nearTurn => msgNearTurn,
        MessageType.yourTurn => msgYourTurn,
        MessageType.delayed => msgDelayed,
      };

  String counterStatus(CounterStatus s) => switch (s) {
        CounterStatus.open => counterOpen,
        CounterStatus.paused => counterPaused,
        CounterStatus.closed => counterClosed,
      };

  String estimate(WaitEstimate e) =>
      e.isNow ? estimateNoWait : estimateRange(e.minMinutes, e.maxMinutes);

  String updatedAgo(DateTime fetchedAt, DateTime now) {
    final minutes = now.difference(fetchedAt).inMinutes;
    return minutes < 1 ? updatedJustNow : updatedMinutesAgo(minutes);
  }

  String counterKind(CounterKind k) => switch (k) {
        CounterKind.desk => counterKindDesk,
        CounterKind.chair => counterKindChair,
        CounterKind.doctor => counterKindDoctor,
        CounterKind.room => counterKindRoom,
      };

  String staffRole(StaffRole r) => switch (r) {
        StaffRole.businessAdmin => roleBusinessAdmin,
        StaffRole.staff => roleStaff,
      };

  String businessStatus(BusinessStatus s) => switch (s) {
        BusinessStatus.pending => statusPendingBusiness,
        BusinessStatus.approved => statusApprovedBusiness,
        BusinessStatus.suspended => statusSuspendedBusiness,
      };

  /// "Today", "Tomorrow", or e.g. "Mon, 30 Nov" in the current locale.
  String dayLabel(DateTime day, DateTime now) {
    final d = DateTime(day.year, day.month, day.day);
    final t = DateTime(now.year, now.month, now.day);
    final diff = d.difference(t).inDays;
    if (diff == 0) return today;
    if (diff == 1) return tomorrow;
    return DateFormat.MMMEd(localeName).format(d);
  }

  /// Time of a DateTime as "14:30".
  String timeOf(DateTime d) => formatMinutes(d.hour * 60 + d.minute);

  String triage(int level) => switch (level) {
        1 => triage1,
        2 => triage2,
        3 => triage3,
        4 => triage4,
        _ => triage5,
      };

  String bedStatus(BedStatus s) => switch (s) {
        BedStatus.available => bedAvailable,
        BedStatus.reserved => bedReserved,
        BedStatus.occupied => bedOccupied,
        BedStatus.cleaning => bedCleaning,
        BedStatus.maintenance => bedMaintenance,
      };

  String wardType(WardType t) => switch (t) {
        WardType.general => wardTypeGeneral,
        WardType.icu => wardTypeIcu,
        WardType.emergency => wardTypeEmergency,
        WardType.maternity => wardTypeMaternity,
        WardType.pediatric => wardTypePediatric,
        WardType.other => wardTypeOther,
      };

  String scheduleProblem(ScheduleProblem p) => switch (p) {
        ScheduleProblem.openAfterClose => scheduleOpenAfterClose,
        ScheduleProblem.breakOutsideHours => scheduleBreakOutside,
        ScheduleProblem.breaksOverlap => scheduleBreaksOverlap,
      };
}

/// "09:00" style, 24 h. 1440 shows as "24:00".
String formatMinutes(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
