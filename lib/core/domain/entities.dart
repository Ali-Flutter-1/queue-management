/// Core entities shared by several features (ADR-016). Pure Dart: no Flutter or
/// backend imports. Field names follow the schema in docs/ARCHITECTURE.md §2.
library;

import 'ticket_status.dart';

enum BusinessType { barber, salon, clinic, hospital, bank, lab, other }

enum BusinessStatus { pending, approved, suspended }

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
  });

  final String id;
  final String name;
  final BusinessType type;
  final BusinessStatus status;
  final Set<BusinessModule> modules;

  bool has(BusinessModule m) => modules.contains(m);
}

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

  Branch copyWith({bool? requireCheckIn, int? noShowMinutes}) => Branch(
        id: id,
        businessId: businessId,
        name: name,
        address: address,
        lat: lat,
        lng: lng,
        timezone: timezone,
        requireCheckIn: requireCheckIn ?? this.requireCheckIn,
        noShowMinutes: noShowMinutes ?? this.noShowMinutes,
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
    this.slotTime,
    this.priority = defaultPriority,
    this.urgentFlag = false,
    this.queueEnteredAt,
    this.checkedInAt,
    this.calledAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
  }) : assert(customerId != null || walkInName != null,
            'A ticket needs a customer or a walk-in name');

  final String id;
  final String businessId;
  final String branchId;
  final String serviceId;
  final String? counterId;
  final String? customerId;
  final String? walkInName;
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

  bool get isWalkIn => customerId == null;

  /// Human-readable token, e.g. `017`.
  String get tokenLabel => tokenNo.toString().padLeft(3, '0');

  /// Nullable fields take a function so they can be explicitly cleared.
  Ticket copyWith({
    String? serviceId,
    DateTime? serviceDate,
    int? tokenNo,
    DateTime? Function()? slotTime,
    String? Function()? counterId,
    int? priority,
    bool? urgentFlag,
    TicketStatus? status,
    DateTime? Function()? queueEnteredAt,
    DateTime? Function()? checkedInAt,
    DateTime? Function()? calledAt,
    DateTime? Function()? startedAt,
    DateTime? Function()? completedAt,
    DateTime? Function()? cancelledAt,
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
      );
}
