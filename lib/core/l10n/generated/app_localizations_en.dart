// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Queue';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => '03XXXXXXXXX';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeLabel => '6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get changePhone => 'Change number';

  @override
  String get signOut => 'Sign out';

  @override
  String get findPlaceTitle => 'Find a place';

  @override
  String get searchHint => 'Search by name';

  @override
  String get allCategories => 'All';

  @override
  String get categoryBarber => 'Barber';

  @override
  String get categorySalon => 'Salon';

  @override
  String get categoryClinic => 'Clinic';

  @override
  String get categoryHospital => 'Hospital';

  @override
  String get categoryBank => 'Bank';

  @override
  String get categoryLab => 'Lab';

  @override
  String get categoryOther => 'Other';

  @override
  String get noResults => 'Nothing found';

  @override
  String waitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
      zero: 'No one waiting',
    );
    return '$_temp0';
  }

  @override
  String yourTicketBanner(String token) {
    return 'Your ticket $token';
  }

  @override
  String get servicesTitle => 'Services';

  @override
  String get joinQueue => 'Join queue';

  @override
  String priceLabel(String price) {
    return 'Rs $price';
  }

  @override
  String estimateRange(int min, int max) {
    return '$min–$max min';
  }

  @override
  String get estimateNoWait => 'No wait';

  @override
  String get noCounterOpen => 'No counter open right now';

  @override
  String get viewMyTicket => 'View my ticket';

  @override
  String get notEmergencyNotice =>
      'This app is not an emergency service. In an emergency, call 1122.';

  @override
  String get urgentFirstNotice => 'Urgent cases may be seen first.';

  @override
  String get ticketTitle => 'Your ticket';

  @override
  String get tokenLabel => 'Token';

  @override
  String peopleAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people ahead of you',
      one: '1 person ahead of you',
      zero: 'You\'re next',
    );
    return '$_temp0';
  }

  @override
  String get estimatedWait => 'Estimated wait';

  @override
  String get statusBooked => 'Booked';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusCalled => 'It\'s your turn';

  @override
  String get statusInService => 'Being served';

  @override
  String get statusCompleted => 'Done';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'Missed';

  @override
  String goToCounter(String counter) {
    return 'Please go to $counter';
  }

  @override
  String get updatedJustNow => 'Updated just now';

  @override
  String updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Updated $minutes min ago',
      one: 'Updated 1 min ago',
    );
    return '$_temp0';
  }

  @override
  String get leaveQueue => 'Leave queue';

  @override
  String get leaveQueueConfirm => 'Leave the queue? You will lose your place.';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get backToHome => 'Back to home';

  @override
  String get staffConsoleTitle => 'Staff console';

  @override
  String get noBranches => 'You are not assigned to a branch yet.';

  @override
  String get counterLabel => 'Counter';

  @override
  String get counterOpen => 'Open';

  @override
  String get counterPaused => 'Paused';

  @override
  String get counterClosed => 'Closed';

  @override
  String get openCounterToCall => 'Open the counter to call customers.';

  @override
  String get callNext => 'Call next';

  @override
  String get nowServing => 'Now serving';

  @override
  String get actionCheckIn => 'Check in';

  @override
  String get actionCall => 'Call';

  @override
  String get actionRecall => 'Recall';

  @override
  String get actionStart => 'Start';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionNoShow => 'No-show';

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionTransfer => 'Transfer';

  @override
  String get actionCancel => 'Cancel ticket';

  @override
  String waitingListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting ($count)',
      zero: 'Waiting',
    );
    return '$_temp0';
  }

  @override
  String atCounter(String counter) {
    return 'At $counter';
  }

  @override
  String get addWalkIn => 'Add walk-in';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneOptionalLabel => 'Phone (optional)';

  @override
  String get serviceLabel => 'Service';

  @override
  String get add => 'Add';

  @override
  String get cancel => 'Cancel';

  @override
  String walkInAdded(String token) {
    return 'Token $token added';
  }

  @override
  String get transferTo => 'Transfer to';

  @override
  String get queueEmptyMessage => 'No one is waiting';

  @override
  String get adminTitle => 'Platform admin';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorInvalidOtp => 'That code is not correct.';

  @override
  String get errorAlreadyHasTicket => 'You already have an active ticket here.';

  @override
  String get errorQueueFull => 'This queue is full right now.';

  @override
  String get errorCounterBusy => 'Finish the current customer first.';

  @override
  String get errorForbidden => 'You don\'t have access to this.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorBusinessNotApproved =>
      'This business is not open for bookings yet.';

  @override
  String get errorBranchClosed => 'This place is closed right now.';

  @override
  String get errorInvalidTransition =>
      'That action is not possible any more. The list has been refreshed.';

  @override
  String get errorNetwork =>
      'No connection. Showing the last known information.';

  @override
  String get businessSetupTitle => 'Business setup';

  @override
  String get businessPendingNotice =>
      'Your business is waiting for approval. Customers can\'t see it yet, but you can finish setting it up.';

  @override
  String get businessSuspendedNotice =>
      'This business is suspended. Customers can\'t join its queues.';

  @override
  String get noCountersYet => 'No counters yet. Add one in Business setup.';

  @override
  String get registerBusinessTitle => 'Register your business';

  @override
  String get registerBusinessIntro =>
      'Free to start. We review every business before customers can see it.';

  @override
  String get businessNameLabel => 'Business name';

  @override
  String get businessTypeLabel => 'Type';

  @override
  String get branchNameLabel => 'Branch / area';

  @override
  String get branchNameHint => 'e.g. Gulberg';

  @override
  String get addressLabel => 'Address';

  @override
  String get register => 'Register';

  @override
  String get requiredField => 'Required';

  @override
  String get tabServices => 'Services';

  @override
  String get tabCounters => 'Counters';

  @override
  String get tabHours => 'Hours';

  @override
  String get tabStaff => 'Staff';

  @override
  String get addService => 'Add service';

  @override
  String get editService => 'Edit service';

  @override
  String get avgMinutesLabel => 'Average minutes per customer';

  @override
  String get priceOptionalLabel => 'Price (optional)';

  @override
  String get maxQueueOptionalLabel => 'Max people waiting (optional)';

  @override
  String get activeLabel => 'Active';

  @override
  String get inactiveLabel => 'Inactive';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get noServicesYet => 'No services yet.';

  @override
  String get addCounter => 'Add counter';

  @override
  String get editCounter => 'Edit counter';

  @override
  String get counterKindLabel => 'Kind';

  @override
  String get counterKindDesk => 'Desk';

  @override
  String get counterKindChair => 'Chair';

  @override
  String get counterKindDoctor => 'Doctor';

  @override
  String get counterKindRoom => 'Room';

  @override
  String get servicesServedLabel => 'Services served here';

  @override
  String get addServiceFirst => 'Add a service first.';

  @override
  String get dayClosed => 'Closed';

  @override
  String get addBreak => 'Add break';

  @override
  String breakLabel(String from, String to) {
    return 'Break $from–$to';
  }

  @override
  String get holidaysTitle => 'Holidays';

  @override
  String get addHoliday => 'Add holiday';

  @override
  String get holidayReasonLabel => 'Reason (optional)';

  @override
  String get noHolidays => 'No holidays';

  @override
  String get scheduleOpenAfterClose =>
      'Closing time must be after opening time.';

  @override
  String get scheduleBreakOutside => 'Breaks must be inside opening hours.';

  @override
  String get scheduleBreaksOverlap => 'Breaks overlap.';

  @override
  String get inviteStaff => 'Invite staff';

  @override
  String get roleLabel => 'Role';

  @override
  String get roleBusinessAdmin => 'Admin';

  @override
  String get roleStaff => 'Staff';

  @override
  String get invitePending => 'Invited · not signed up yet';

  @override
  String inviteSent(String phone) {
    return 'Invited $phone. They get access when they sign in.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get closedNow => 'Closed now';

  @override
  String openToday(String from, String to) {
    return 'Open today $from–$to';
  }

  @override
  String get closedToday => 'Closed today';

  @override
  String get holidayToday => 'Closed today (holiday)';

  @override
  String get pendingTitle => 'Waiting for approval';

  @override
  String get allBusinessesTitle => 'All businesses';

  @override
  String get approve => 'Approve';

  @override
  String get suspend => 'Suspend';

  @override
  String get reapprove => 'Re-approve';

  @override
  String get statusPendingBusiness => 'Pending';

  @override
  String get statusApprovedBusiness => 'Approved';

  @override
  String get statusSuspendedBusiness => 'Suspended';

  @override
  String get noPending => 'Nothing to review';

  @override
  String ownerLabel(String phone) {
    return 'Owner $phone';
  }

  @override
  String get errorInvalidInput => 'Please check the details and try again.';

  @override
  String get errorLastAdmin => 'A business needs at least one admin.';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get tabSettings => 'Settings';

  @override
  String get requireCheckInLabel => 'Require check-in';

  @override
  String get requireCheckInHelp =>
      'Customers keep their place in line but can only be called after they check in (scan the QR on the waiting-room screen, or staff check them in).';

  @override
  String get noShowMinutesLabel =>
      'Mark as no-show if not at the counter within';

  @override
  String get waitingRoomScreenTitle => 'Waiting-room screen';

  @override
  String get waitingRoomScreenHelp =>
      'Open this on a TV or tablet at the branch. It shows token numbers only, never names.';

  @override
  String get openScreen => 'Open screen';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get resetLink => 'Reset link';

  @override
  String get resetLinkHelp =>
      'Old screens stop working until you open the new link on them.';

  @override
  String get upNext => 'Up next';

  @override
  String get scanToCheckIn => 'Scan to check in';

  @override
  String checkInCodeValue(String code) {
    return 'Code: $code';
  }

  @override
  String get displayInvalidLink =>
      'This screen link is no longer valid. Open it again from Business setup.';

  @override
  String get checkInTitle => 'Check in when you arrive';

  @override
  String get checkInHelp =>
      'You keep your place in line, but you can only be called after you check in.';

  @override
  String get scanQr => 'Scan QR';

  @override
  String get enterCode => 'Enter code';

  @override
  String get checkInCodeLabel => 'Code shown on the screen';

  @override
  String get checkedIn => 'Checked in';

  @override
  String get notCheckedIn => 'Not checked in';

  @override
  String arriveWithin(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Please arrive within $minutes minutes',
      one: 'Please arrive within 1 minute',
      zero: 'Please go to the counter now',
    );
    return '$_temp0';
  }

  @override
  String get scanTitle => 'Scan the check-in QR';

  @override
  String get cameraUnavailable =>
      'Camera not available. Enter the code instead.';

  @override
  String get errorTooManyNoShows =>
      'You missed several turns here recently, so you can\'t join remotely for now. Please ask at the counter.';

  @override
  String get errorInvalidCheckInCode =>
      'That code is not valid. Check the screen at the counter.';

  @override
  String get bookAppointment => 'Book';

  @override
  String get bookTitle => 'Book an appointment';

  @override
  String get rescheduleTitle => 'Pick a new time';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get noSlots => 'No free times on this day.';

  @override
  String slotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
      zero: 'Full',
    );
    return '$_temp0';
  }

  @override
  String confirmBooking(String day, String time) {
    return 'Book $day at $time';
  }

  @override
  String confirmReschedule(String day, String time) {
    return 'Move to $day at $time';
  }

  @override
  String appointmentOn(String day, String time) {
    return 'Appointment $day at $time';
  }

  @override
  String get appointmentHelp =>
      'Arrive a few minutes early. You\'ll be called at your time.';

  @override
  String get reschedule => 'Reschedule';

  @override
  String get cancelAppointment => 'Cancel appointment';

  @override
  String get cancelAppointmentConfirm => 'Cancel this appointment?';

  @override
  String get keepAppointment => 'Keep it';

  @override
  String bookedAt(String time) {
    return 'Booked $time';
  }

  @override
  String get allowAppointmentsLabel => 'Allow appointments';

  @override
  String get slotMinutesLabel => 'Appointment length (minutes)';

  @override
  String get slotCapacityLabel => 'Bookings per time slot';

  @override
  String get errorSlotUnavailable =>
      'That time is no longer available. Please pick another.';

  @override
  String get errorTooEarly =>
      'You can check in on the day of your appointment.';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get rangeToday => 'Today';

  @override
  String get range7Days => 'Last 7 days';

  @override
  String get range30Days => 'Last 30 days';

  @override
  String get kpiServed => 'Served';

  @override
  String get kpiAvgWait => 'Average wait';

  @override
  String get kpiNoShowRate => 'No-show rate';

  @override
  String get kpiAvgService => 'Average service time';

  @override
  String get noValue => '—';

  @override
  String get noDataForRange => 'No tickets in this period.';

  @override
  String get arrivalsByHourTitle => 'Arrivals by hour';

  @override
  String busiestHour(String hour) {
    return 'Busiest around $hour';
  }

  @override
  String arrivalsTooltip(String hour, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arrivals',
      one: '1 arrival',
    );
    return '$hour: $_temp0';
  }

  @override
  String get dailyTitle => 'Served and no-shows per day';

  @override
  String get legendServed => 'Served';

  @override
  String get legendNoShows => 'No-shows';

  @override
  String dayTooltip(String day, int served, int noShows) {
    return '$day: $served served, $noShows no-shows';
  }

  @override
  String get byServiceTitle => 'By service';

  @override
  String get colDay => 'Day';

  @override
  String get colService => 'Service';

  @override
  String get colServed => 'Served';

  @override
  String get colNoShows => 'No-shows';

  @override
  String get colAvgWait => 'Avg wait';

  @override
  String get colAvgService => 'Avg service';

  @override
  String ticketMix(int walkIns, int remote, int appointments, int cancelled) {
    return '$walkIns walk-ins · $remote joined online · $appointments appointments · $cancelled cancelled';
  }

  @override
  String get showTable => 'Show as table';

  @override
  String get showChart => 'Show as chart';

  @override
  String get setTriage => 'Set triage level';

  @override
  String get triage1 => '1 · Resuscitation';

  @override
  String get triage2 => '2 · Emergent';

  @override
  String get triage3 => '3 · Urgent';

  @override
  String get triage4 => '4 · Less urgent';

  @override
  String get triage5 => '5 · Non-urgent';

  @override
  String triageChip(int level) {
    return 'T$level';
  }

  @override
  String get urgentFlagged => 'Patient flagged urgent';

  @override
  String get flagUrgent => 'I need urgent attention';

  @override
  String get flagUrgentConfirm =>
      'Alert staff that you need urgent attention? Staff decide the order based on medical need.';

  @override
  String get alertStaff => 'Alert staff';

  @override
  String get urgentFlagSent => 'Staff have been alerted.';

  @override
  String get bedBoardTitle => 'Beds';

  @override
  String get bedAvailable => 'Available';

  @override
  String get bedReserved => 'Reserved';

  @override
  String get bedOccupied => 'Occupied';

  @override
  String get bedCleaning => 'Cleaning';

  @override
  String get bedMaintenance => 'Out of service';

  @override
  String wardOccupancy(int occupied, int total) {
    return '$occupied/$total occupied';
  }

  @override
  String bedsSummary(int available, int occupied, int cleaning) {
    return '$available available · $occupied occupied · $cleaning cleaning';
  }

  @override
  String get assignPatient => 'Assign patient';

  @override
  String get noCandidates => 'No patients today without a bed.';

  @override
  String get transferPatient => 'Move to another bed';

  @override
  String get chooseBed => 'Choose a bed';

  @override
  String get noFreeBeds => 'No free beds.';

  @override
  String get discharge => 'Discharge';

  @override
  String dischargeConfirm(String name, String bed) {
    return 'Discharge $name from $bed? The bed will go to cleaning.';
  }

  @override
  String get markCleaned => 'Mark cleaned';

  @override
  String get startMaintenance => 'Take out of service';

  @override
  String get endMaintenance => 'Back in service';

  @override
  String sinceTime(String time) {
    return 'since $time';
  }

  @override
  String get viewOnly =>
      'You can view beds. Ask an admin for bed access to make changes.';

  @override
  String get wardTypeGeneral => 'General';

  @override
  String get wardTypeIcu => 'ICU';

  @override
  String get wardTypeEmergency => 'Emergency';

  @override
  String get wardTypeMaternity => 'Maternity';

  @override
  String get wardTypePediatric => 'Pediatric';

  @override
  String get wardTypeOther => 'Other';

  @override
  String get tabWards => 'Wards';

  @override
  String get addWard => 'Add ward';

  @override
  String get wardNameLabel => 'Ward name';

  @override
  String get bedCountLabel => 'Number of beds';

  @override
  String get bedPrefixLabel => 'Bed label prefix';

  @override
  String get addBed => 'Add bed';

  @override
  String get bedLabel => 'Bed label';

  @override
  String get noWardsYet => 'No wards yet.';

  @override
  String bedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beds',
      one: '1 bed',
    );
    return '$_temp0';
  }

  @override
  String get canManageBedsLabel => 'Can manage beds';

  @override
  String get errorBedTaken =>
      'That bed was just taken. The board has been refreshed.';

  @override
  String waitlistTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waitlist ($count)',
      zero: 'Waitlist',
    );
    return '$_temp0';
  }

  @override
  String get addToWaitlist => 'Add to waitlist';

  @override
  String get waitlistEmpty => 'No one waiting for a bed.';

  @override
  String offeredBed(String bed) {
    return 'Bed $bed held';
  }

  @override
  String addedAtTime(String time) {
    return 'added $time';
  }

  @override
  String get reserveForPatient => 'Hold for a patient';

  @override
  String reservedFor(String name) {
    return 'Held for $name';
  }

  @override
  String admitPatient(String name) {
    return 'Admit $name';
  }

  @override
  String get cancelReservation => 'Release hold';

  @override
  String get cancelReservationConfirm =>
      'Release this bed? A waitlisted patient is taken off the waitlist and the bed goes to the next patient.';

  @override
  String get bedsSection => 'Beds';

  @override
  String get kpiOccupancy => 'Bed occupancy';

  @override
  String get kpiAdmissions => 'Admissions';

  @override
  String get kpiAvgStay => 'Average stay';

  @override
  String get kpiOccupiedNow => 'Occupied now';

  @override
  String occupiedNowValue(int occupied, int total) {
    return '$occupied/$total';
  }

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }
}
