/// Core entities shared by several features (ADR-016). Pure Dart: no Flutter or
/// backend imports. Field names follow the schema in docs/ARCHITECTURE.md §2.
library;

import 'notifications.dart';
import 'ticket_status.dart';

export 'notifications.dart' show NotifyChannel;

enum BusinessType { barber, salon, clinic, hospital, bank, lab, other }

enum BusinessStatus { pending, approved, suspended }

/// Platform admin moves (ADR-049): approve or decline an application,
/// suspend a live business, restore a suspended one. Nothing goes back to
/// pending. Setting the current status again is a no-op.
bool canChangeBusinessStatus(BusinessStatus from, BusinessStatus to) =>
    from == to ||
    switch ((from, to)) {
      (BusinessStatus.pending, BusinessStatus.approved) ||
      (BusinessStatus.pending, BusinessStatus.suspended) ||
      (BusinessStatus.approved, BusinessStatus.suspended) ||
      (BusinessStatus.suspended, BusinessStatus.approved) =>
        true,
      _ => false,
    };

enum BusinessModule { queue, appointments, triage, beds }

/// Modules switched on at registration (ADR-001). Platform admin can change later.
Set<BusinessModule> defaultModulesFor(BusinessType type) => switch (type) {
      BusinessType.hospital => {
          BusinessModule.queue,
          BusinessModule.appointments,
          BusinessModule.triage,
          BusinessModule.beds,
        },
      _ => {BusinessModule.queue, BusinessModule.appointments},
    };

class Business {
  const Business({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.modules,
    this.slug = '',
    this.listedInDiscovery = true,
  });

  final String id;
  final String name;
  final BusinessType type;
  final BusinessStatus status;
  final Set<BusinessModule> modules;

  /// Public page path `/b/<slug>` (FR-26). Unique, lowercase, a-z 0-9 and `-`.
  final String slug;

  /// FR-35: appears in customer search. When false, only people with the link
  /// can find the business.
  final bool listedInDiscovery;

  bool has(BusinessModule m) => modules.contains(m);

  Business copyWith({BusinessStatus? status, String? slug, bool? listedInDiscovery}) => Business(
        id: id,
        name: name,
        type: type,
        status: status ?? this.status,
        modules: modules,
        slug: slug ?? this.slug,
        listedInDiscovery: listedInDiscovery ?? this.listedInDiscovery,
      );
}

final _slugPattern = RegExp(r'^[a-z0-9](?:[a-z0-9-]{1,38}[a-z0-9])$');

/// Valid public link name: 3–40 chars, lowercase letters, digits, inner dashes.
bool isValidSlug(String s) => _slugPattern.hasMatch(s) && !s.contains('--');

/// "Fade Barbers & Co." → "fade-barbers-co". May need a suffix to be unique.
String slugify(String name) {
  final s = name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final cut = s.length > 40 ? s.substring(0, 40).replaceAll(RegExp(r'-+$'), '') : s;
  return cut.length < 3 ? 'business-$cut'.replaceAll(RegExp(r'-+$'), '') : cut;
}

/// FR-29: who decides which customer a free counter serves next.
enum AssignmentMode { manual, auto }

class Branch {
  const Branch({
    required this.id,
    required this.businessId,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    this.timezone = 'Asia/Karachi',
    this.requireCheckIn = false,
    this.noShowMinutes = 10,
    this.customerChoosesStaff = false,
    this.assignmentMode = AssignmentMode.manual,
    this.notifyChannel = NotifyChannel.off,
    this.nearTurnAt = defaultNearTurnAt,
  });

  final String id;
  final String businessId;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final String timezone;

  /// FR-15: only checked-in tickets can be called.
  final bool requireCheckIn;

  /// FR-16: a CALLED ticket becomes NO_SHOW after this many minutes.
  final int noShowMinutes;

  /// FR-29: customers may ask for a specific counter / staff member.
  final bool customerChoosesStaff;

  /// FR-29: manual = staff press Call next / call a person; auto = a free
  /// open counter is given the next customer automatically (ADR-033).
  final AssignmentMode assignmentMode;

  /// FR-27: WhatsApp / SMS for customers without the app (ADR-037).
  final NotifyChannel notifyChannel;

  /// FR-27: send "N ahead" when this many people or fewer are ahead.
  final int nearTurnAt;

  Branch copyWith({
    String? address,
    double? lat,
    double? lng,
    bool? requireCheckIn,
    int? noShowMinutes,
    bool? customerChoosesStaff,
    AssignmentMode? assignmentMode,
    NotifyChannel? notifyChannel,
    int? nearTurnAt,
  }) =>
      Branch(
        id: id,
        businessId: businessId,
        name: name,
        address: address ?? this.address,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        timezone: timezone,
        requireCheckIn: requireCheckIn ?? this.requireCheckIn,
        noShowMinutes: noShowMinutes ?? this.noShowMinutes,
        customerChoosesStaff: customerChoosesStaff ?? this.customerChoosesStaff,
        assignmentMode: assignmentMode ?? this.assignmentMode,
        notifyChannel: notifyChannel ?? this.notifyChannel,
        nearTurnAt: nearTurnAt ?? this.nearTurnAt,
      );
}

class Service {
  const Service({
    required this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.avgMinutes,
    this.price,
    this.maxQueue,
    this.isActive = true,
    this.allowsAppointments = false,
    this.slotMinutes,
    this.slotCapacity = 1,
  });

  final String id;
  final String businessId;
  final String branchId;
  final String name;
  final int avgMinutes;
  final num? price;
  final int? maxQueue;
  final bool isActive;

  /// FR-14: customers can book time slots for this service.
  final bool allowsAppointments;

  /// Appointment length; `null` = [avgMinutes].
  final int? slotMinutes;

  /// How many bookings one slot accepts (e.g. number of providers).
  final int slotCapacity;
}

enum CounterStatus { open, paused, closed }

enum CounterKind { desk, chair, doctor, room }

class Counter {
  const Counter({
    required this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.serviceIds,
    this.kind = CounterKind.desk,
    this.status = CounterStatus.closed,
    this.currentStaffId,
  });

  final String id;
  final String businessId;
  final String branchId;
  final String name;
  final Set<String> serviceIds;
  final CounterKind kind;
  final CounterStatus status;
  final String? currentStaffId;

  Counter copyWith({CounterStatus? status, String? Function()? currentStaffId}) => Counter(
        id: id,
        businessId: businessId,
        branchId: branchId,
        name: name,
        serviceIds: serviceIds,
        kind: kind,
        status: status ?? this.status,
        currentStaffId: currentStaffId != null ? currentStaffId() : this.currentStaffId,
      );
}

enum TicketKind { queue, appointment }

/// How a ticket was created: customer app, no-install web page (FR-25), or
/// staff at the counter (walk-in).
enum TicketSource { app, web, staff }

/// Default triage level for everyone (ADR-010). 1 = most urgent, 5 = least.
const int defaultPriority = 3;

class Ticket {
  const Ticket({
    required this.id,
    required this.businessId,
    required this.branchId,
    required this.serviceId,
    required this.kind,
    required this.serviceDate,
    required this.tokenNo,
    required this.status,
    this.counterId,
    this.customerId,
    this.walkInName,
    this.walkInPhone,
    this.preferredCounterId,
    this.etaMinAtJoin,
    this.etaMaxAtJoin,
    TicketSource? source,
    this.slotTime,
    this.priority = defaultPriority,
    this.urgentFlag = false,
    this.queueEnteredAt,
    this.checkedInAt,
    this.calledAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.heldUntil,
  })  : source = source ?? (customerId == null ? TicketSource.staff : TicketSource.app),
        assert(customerId != null || walkInName != null, 'A ticket needs a customer or a walk-in name');

  final String id;
  final String businessId;
  final String branchId;
  final String serviceId;
  final String? counterId;
  final String? customerId;
  final String? walkInName;

  /// Optional phone of a walk-in or web guest (for SMS/WhatsApp, limits).
  final String? walkInPhone;
  final TicketSource source;

  /// FR-29: only this counter may call the ticket. `null` = anyone.
  final String? preferredCounterId;

  /// Q-14 / ADR-034: the estimate shown when the ticket joined (minutes), to
  /// measure prediction accuracy in reports.
  final int? etaMinAtJoin;
  final int? etaMaxAtJoin;
  final TicketKind kind;

  /// Branch-local date the ticket belongs to (ADR-012). Time part is ignored.
  final DateTime serviceDate;
  final int tokenNo;
  final DateTime? slotTime;
  final int priority;
  final bool urgentFlag;
  final TicketStatus status;
  final DateTime? queueEnteredAt;
  final DateTime? checkedInAt;
  final DateTime? calledAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  /// "Need 5 more minutes": not called before this time. Set once per
  /// ticket; non-null also means the pushback was used.
  final DateTime? heldUntil;

  /// Created by staff at the counter.
  bool get isWalkIn => source == TicketSource.staff;

  /// No account: staff walk-in or web guest.
  bool get isAnonymous => customerId == null;

  /// Human-readable token, e.g. `017`.
  String get tokenLabel => tokenNo.toString().padLeft(3, '0');

  /// Nullable fields take a function so they can be explicitly cleared.
  Ticket copyWith({
    int? etaMinAtJoin,
    int? etaMaxAtJoin,
    String? serviceId,
    DateTime? serviceDate,
    int? tokenNo,
    DateTime? Function()? slotTime,
    String? Function()? counterId,
    String? Function()? preferredCounterId,
    int? priority,
    bool? urgentFlag,
    TicketStatus? status,
    DateTime? Function()? queueEnteredAt,
    DateTime? Function()? checkedInAt,
    DateTime? Function()? calledAt,
    DateTime? Function()? startedAt,
    DateTime? Function()? completedAt,
    DateTime? Function()? cancelledAt,
    DateTime? Function()? heldUntil,
  }) =>
      Ticket(
        id: id,
        businessId: businessId,
        branchId: branchId,
        serviceId: serviceId ?? this.serviceId,
        kind: kind,
        serviceDate: serviceDate ?? this.serviceDate,
        tokenNo: tokenNo ?? this.tokenNo,
        customerId: customerId,
        walkInName: walkInName,
        walkInPhone: walkInPhone,
        preferredCounterId: preferredCounterId != null ? preferredCounterId() : this.preferredCounterId,
        etaMinAtJoin: etaMinAtJoin ?? this.etaMinAtJoin,
        etaMaxAtJoin: etaMaxAtJoin ?? this.etaMaxAtJoin,
        source: source,
        slotTime: slotTime != null ? slotTime() : this.slotTime,
        counterId: counterId != null ? counterId() : this.counterId,
        priority: priority ?? this.priority,
        urgentFlag: urgentFlag ?? this.urgentFlag,
        status: status ?? this.status,
        queueEnteredAt: queueEnteredAt != null ? queueEnteredAt() : this.queueEnteredAt,
        checkedInAt: checkedInAt != null ? checkedInAt() : this.checkedInAt,
        calledAt: calledAt != null ? calledAt() : this.calledAt,
        startedAt: startedAt != null ? startedAt() : this.startedAt,
        completedAt: completedAt != null ? completedAt() : this.completedAt,
        cancelledAt: cancelledAt != null ? cancelledAt() : this.cancelledAt,
        heldUntil: heldUntil != null ? heldUntil() : this.heldUntil,
      );
}
