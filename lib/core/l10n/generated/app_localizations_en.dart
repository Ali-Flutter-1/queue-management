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
      'No internet connection. Check your connection and try again.';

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

  @override
  String get guestJoinTitle => 'Join the queue';

  @override
  String get guestJoinIntro =>
      'No app needed. You\'ll get a live ticket page you can keep open.';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get phoneForUpdatesLabel => 'Phone (optional, for updates)';

  @override
  String get guestTicketHint =>
      'Keep this page open or save the link. It shows your live place in line.';

  @override
  String get copyTicketLink => 'Copy ticket link';

  @override
  String get signInToBook => 'Sign in to book';

  @override
  String get signInForHistory => 'Have an account? Sign in';

  @override
  String get pageNotFound => 'This page doesn\'t exist or isn\'t open yet.';

  @override
  String get ticketLinkInvalid => 'This ticket link is not valid.';

  @override
  String get publicPageTitle => 'Public page';

  @override
  String get publicPageHelp =>
      'Share this link or print the QR. Customers can join from any phone browser, no app needed.';

  @override
  String get slugLabel => 'Link name';

  @override
  String get slugHelp => 'Lowercase letters, numbers and dashes.';

  @override
  String get listedInSearchLabel => 'Show in search';

  @override
  String get listedInSearchHelp =>
      'When off, only people with your link or QR can find you.';

  @override
  String get scanToJoin => 'Scan to join the queue';

  @override
  String get openPublicPage => 'Open page';

  @override
  String get webBadge => 'Web';

  @override
  String get errorSlugTaken => 'That link name is already taken.';

  @override
  String get chooseStaffTitle => 'Who would you like?';

  @override
  String get anyoneAvailable => 'Anyone available';

  @override
  String get anyoneAvailableHelp => 'Usually the shortest wait';

  @override
  String withStaff(String name) {
    return 'With $name';
  }

  @override
  String forStaff(String name) {
    return 'for $name';
  }

  @override
  String get callToMyCounter => 'Call to my counter';

  @override
  String get customerChoosesStaffLabel =>
      'Customers can choose who serves them';

  @override
  String get customerChoosesStaffHelp =>
      'They see each person\'s wait and can ask for someone specific.';

  @override
  String get assignmentLabel => 'Assign the next customer';

  @override
  String get assignmentManual => 'Manually';

  @override
  String get assignmentAuto => 'Automatically';

  @override
  String get assignmentHelp =>
      'Automatically: as soon as a counter is free, the next customer is called to it.';

  @override
  String get autoAssignOn =>
      'Automatic assignment is on: the next customer is called as soon as you\'re free.';

  @override
  String get staffClosed => 'Not working now';

  @override
  String get anyoneOption => 'Anyone';

  @override
  String get errorWrongCounter => 'This customer is waiting for someone else.';

  @override
  String get errorNotCheckedIn => 'This customer hasn\'t checked in yet.';

  @override
  String get staffMemberLabel => 'Staff member';

  @override
  String get etaSection => 'Wait estimates';

  @override
  String get kpiEtaOnTarget => 'Within the range we showed';

  @override
  String get kpiEtaError => 'Average estimate error';

  @override
  String etaSamples(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on $count customers',
      one: 'Based on 1 customer',
    );
    return '$_temp0';
  }

  @override
  String get sortShortestWait => 'Shortest wait first';

  @override
  String get closedShort => 'Closed';

  @override
  String get kpiRevenue => 'Revenue';

  @override
  String get kpiLeftWithoutService => 'Left without service';

  @override
  String leftAfterWaiting(int minutes) {
    return 'People who left had waited $minutes min on average';
  }

  @override
  String get staffSection => 'Staff';

  @override
  String get colStaff => 'Staff';

  @override
  String get colRevenue => 'Revenue';

  @override
  String get colSpeed => 'Speed';

  @override
  String speedFaster(String pct) {
    return '$pct faster';
  }

  @override
  String speedSlower(String pct) {
    return '$pct slower';
  }

  @override
  String get speedAverage => 'Average';

  @override
  String get skipTheLine => 'Skip the line.';

  @override
  String get loginTagline => 'Join queues and book from your phone.';

  @override
  String get liveQueuing => 'Live virtual queuing';

  @override
  String get mobileNumberLabel => 'Mobile number';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get authenticationLabel => 'Authentication';

  @override
  String get enterCodeTitle => 'Enter 6-digit code';

  @override
  String sentTo(String phone) {
    return 'Sent to $phone';
  }

  @override
  String get edit => 'Edit';

  @override
  String get verifyContinue => 'Verify & continue';

  @override
  String resendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get otpSecureNote => 'Secured with a one-time SMS code';

  @override
  String get otpSecureDetail => 'We never share your number with businesses.';

  @override
  String hiName(String name) {
    return 'Hi $name';
  }

  @override
  String get hiThere => 'Hi there';

  @override
  String get searchPlacesHint => 'Search barbers, clinics, banks…';

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get activeInQueue => 'Active in queue';

  @override
  String estShort(String estimate) {
    return 'Est. $estimate';
  }

  @override
  String get yourTokenLabel => 'Your token';

  @override
  String get stepJoined => 'Joined';

  @override
  String get stepWaiting => 'Waiting';

  @override
  String get stepTurn => 'Turn';

  @override
  String get stepInService => 'In service';

  @override
  String get viewLiveTicket => 'View live ticket';

  @override
  String get exploreTitle => 'Explore & join queues';

  @override
  String get statusOpen => 'Open';

  @override
  String get availableNow => 'Available now';

  @override
  String waitInline(String estimate) {
    return '$estimate wait';
  }

  @override
  String get selectedService => 'Selected service';

  @override
  String get chooseServiceTitle => 'Choose a service';

  @override
  String get selectWhoTitle => 'Choose who serves you';

  @override
  String get liveStatus => 'Live status';

  @override
  String get recommended => 'Recommended';

  @override
  String get faster => 'Faster';

  @override
  String get away => 'Away';

  @override
  String get shortestWaitTime => 'Shortest wait time';

  @override
  String get joinFree => 'Join queue · Free';

  @override
  String get freeCancelNote =>
      'Instant digital token · Free cancellation anytime';

  @override
  String aheadCount(int count) {
    return '$count ahead';
  }

  @override
  String get qrCheckInAvailable => 'Digital QR check-in';

  @override
  String get businessTag => 'Business';

  @override
  String get locationBranch => 'Location & branch';

  @override
  String get tabConsole => 'Console';

  @override
  String get tabTriageBeds => 'Triage / Beds';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabSetup => 'Setup';

  @override
  String get activeWorkstation => 'Active workstation';

  @override
  String staffName(String name) {
    return 'Staff: $name';
  }

  @override
  String nowServingAt(String counter) {
    return 'Now serving · $counter';
  }

  @override
  String get elapsedLabel => 'Elapsed';

  @override
  String estDurationProgress(int minutes, int pct) {
    return 'Est. duration $minutes min · $pct% done';
  }

  @override
  String calledAgo(String time) {
    return 'Called $time ago';
  }

  @override
  String get startService => 'Start service';

  @override
  String get completeAndNext => 'Complete & call next';

  @override
  String get readyForNext => 'Ready for the next customer';

  @override
  String get servedToday => 'Served today';

  @override
  String get revenueToday => 'Revenue today';

  @override
  String get waitingListHeader => 'Waiting list';

  @override
  String get addShort => 'Add';

  @override
  String get onlineJoin => 'Online';

  @override
  String waitedMinutes(int minutes) {
    return 'Waited ${minutes}m';
  }

  @override
  String get quickWalkIn => 'Quick walk-in';

  @override
  String get customerNameHint => 'Customer name';

  @override
  String get performanceOverview => 'Performance overview';

  @override
  String get customRange => 'Custom range';

  @override
  String walkOutInsight(int minutes, String hour) {
    return 'People who left had waited $minutes min on average. Most walk-outs happen around $hour.';
  }

  @override
  String get walkOutInsightTitle => 'Queue drop-off';

  @override
  String get outcomeTitle => 'Outcomes';

  @override
  String get outcomeServed => 'Completed & served';

  @override
  String get outcomeLeft => 'Left without service';

  @override
  String get outcomeNoShow => 'No-shows';

  @override
  String outcomeTotal(int count) {
    return 'Total: $count';
  }

  @override
  String peakAt(String hour, int count) {
    return 'Peak: $hour ($count)';
  }

  @override
  String get queueFlowRules => 'Queue flow rules';

  @override
  String get queueFlowRulesHelp => 'Check-in, who serves whom, and no-shows.';

  @override
  String get publicBookingPage => 'Public booking page';

  @override
  String get publicBookingPageHelp =>
      'Customers join or book from any phone, no app needed.';

  @override
  String get tvDisplayHelp =>
      'Live token board for a TV or tablet in the waiting area.';

  @override
  String get unsavedChanges => 'Unsaved changes';

  @override
  String get discardChanges => 'Discard';

  @override
  String get saveApply => 'Save & apply';

  @override
  String get bedsReady => 'Ready';

  @override
  String get bedsInUse => 'In use';

  @override
  String get bedsCleaningShort => 'Cleaning';

  @override
  String get bedsHeld => 'Held';

  @override
  String get bedsOutOfService => 'Out of service';

  @override
  String get triageQueueTitle => 'Triage queue';

  @override
  String get selectedPatient => 'Selected patient';

  @override
  String get assignBed => 'Assign bed';

  @override
  String get reTriage => 'Re-triage';

  @override
  String get tapToAssign => 'Tap to assign';

  @override
  String position(int n) {
    return 'Pos #$n';
  }

  @override
  String get noPatientsWaiting => 'No patients waiting.';

  @override
  String get selectPatientHint =>
      'Select a patient to assign a bed or re-triage.';

  @override
  String get webTicketActive => 'Web ticket active · keep this page open';

  @override
  String get saveLink => 'Save link';

  @override
  String get yourTokenNumber => 'Your token number';

  @override
  String get estWaitShort => 'Est. wait';

  @override
  String get serviceShort => 'Service';

  @override
  String get anyAvailable => 'Any available';

  @override
  String get webWalkInPass => 'Web walk-in pass';

  @override
  String get joinNoApp => 'Join the queue — no app needed';

  @override
  String get getWebTicket => 'Get live web ticket';

  @override
  String get noPasswordNote => 'No password or app needed · bookmark this page';

  @override
  String get privacyNote => 'Names are never shown on this screen.';

  @override
  String get nextLabel => 'Next';

  @override
  String liveWaiting(int count) {
    return 'Live · $count waiting';
  }

  @override
  String get customerMessagesTitle => 'Customer messages';

  @override
  String get customerMessagesHelp =>
      'App users get free notifications. Walk-ins and web guests who give a phone number get WhatsApp or SMS (charged per message).';

  @override
  String get notifyChannelLabel => 'Message customers without the app by';

  @override
  String get notifyOff => 'Off';

  @override
  String get notifyWhatsapp => 'WhatsApp';

  @override
  String get notifySms => 'SMS';

  @override
  String get notifyPush => 'App';

  @override
  String get nearTurnLabel =>
      'Send “almost your turn” when this many people are ahead';

  @override
  String get messagesTodayTitle => 'Messages today';

  @override
  String get messagesTodayEmpty => 'No messages sent today.';

  @override
  String messagesSentCount(int count) {
    return '$count sent';
  }

  @override
  String get msgConfirmed => 'Confirmed';

  @override
  String get msgNearTurn => 'Almost your turn';

  @override
  String get msgYourTurn => 'Your turn';

  @override
  String msgAhead(int count) {
    return '$count ahead';
  }

  @override
  String get msgDelayed => 'Running late';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get locationUnavailable => 'Turn on location to sort by distance.';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get changeLabel => 'Change';

  @override
  String get selectDate => 'Select date';

  @override
  String get morning => 'Morning';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get dateAndTime => 'Date & time';

  @override
  String get totalLabel => 'Total';

  @override
  String payAtVenue(String price) {
    return '$price · Pay at venue';
  }

  @override
  String get bookingNotifyNote =>
      'We\'ll notify you when your turn is near. Cancel or reschedule any time from your ticket.';

  @override
  String get noPinYet => 'No map pin yet';

  @override
  String get pinnedLabel => 'Pinned on the map';

  @override
  String get pinHelp =>
      'Stand at the venue and use your location, so customers can find you with “Nearest”.';

  @override
  String get clearPin => 'Remove pin';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get locationUnavailablePin =>
      'Couldn\'t get your location. Turn on location and try again.';

  @override
  String get stepInfo => 'Business info';

  @override
  String get stepLocation => 'Location & hours';

  @override
  String get stepReview => 'Review';

  @override
  String get businessIdentity => 'Business identity';

  @override
  String get venueLocation => 'Venue location';

  @override
  String get operatingHours => 'Operating hours';

  @override
  String get defaultHoursNote =>
      'You start with Mon–Sat, 9:00 AM – 9:00 PM. Change hours, breaks (e.g. Jummah) and holidays in Setup → Hours.';

  @override
  String get readyToSubmit => 'Ready to submit';

  @override
  String get afterSubmitTitle => 'What happens next';

  @override
  String get afterSubmitNote =>
      'While we review, add your services, counters and staff in Setup. Customers see you once you\'re approved.';

  @override
  String get businessSetupLabel => 'Business setup';

  @override
  String continueTo(String name) {
    return 'Continue to $name';
  }

  @override
  String get submitForApproval => 'Submit for approval';

  @override
  String get venueLocationHelp =>
      'Customers use it for directions and “Nearest”.';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get overviewHelp =>
      'Live counts across every business. No customer details.';

  @override
  String get pendingHelp =>
      'Check the business is real before customers can find it.';

  @override
  String get activeBusinesses => 'Active businesses';

  @override
  String get waitingNowLabel => 'Waiting now';

  @override
  String get servedTodayLabel => 'Served today';

  @override
  String get messagesNotSentYet =>
      'Counted from the outbox; real sending starts once a provider is chosen.';

  @override
  String get businessTypesTitle => 'Business types';

  @override
  String get liveVenuesTitle => 'Live venues';

  @override
  String get liveVenuesHelp =>
      'Counters, waiting and today\'s average wait per branch, busiest first.';

  @override
  String get venueColumn => 'Venue & branch';

  @override
  String get countersOpenColumn => 'Counters open';

  @override
  String get avgWaitTodayColumn => 'Avg wait today';

  @override
  String get statusColumn => 'Status';

  @override
  String get busyLabel => 'Busy';

  @override
  String get liveLabel => 'Live';

  @override
  String get refresh => 'Refresh';

  @override
  String get navExplore => 'Explore';

  @override
  String get navLiveTicket => 'Live ticket';

  @override
  String get navProfile => 'Profile';

  @override
  String get noActiveTicket => 'You\'re not in any line right now.';

  @override
  String get profileTitle => 'Profile & history';

  @override
  String get phoneVerified => 'Verified';

  @override
  String get visitsTotal => 'Visits';

  @override
  String get activeNow => 'In line now';

  @override
  String get avgWaitLabel => 'Avg wait';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsHelp =>
      'Sent to this app for every visit. Turn them off in your phone\'s settings.';

  @override
  String get recentVisitsTitle => 'Recent visits';

  @override
  String get filterAll => 'All';

  @override
  String get noVisitsYet => 'No visits yet.';

  @override
  String get bookAgain => 'Book again';

  @override
  String get savedPlacesTitle => 'Saved places';

  @override
  String savedPlacesRow(int count) {
    return 'Saved places ($count)';
  }

  @override
  String get searchSavedHint => 'Search saved places…';

  @override
  String get noSavedPlaces => 'No saved places yet.';

  @override
  String get savedPlacesHint =>
      'Tap the bookmark on any place to keep it here.';

  @override
  String get savePlace => 'Save place';

  @override
  String get unsavePlace => 'Remove from saved';

  @override
  String get placeSaved => 'Saved';

  @override
  String get placeRemoved => 'Removed from saved';

  @override
  String get openAllDay => 'Open 24 hours';

  @override
  String openClosesAt(String time) {
    return 'Open · closes $time';
  }

  @override
  String get onBreak => 'On break';

  @override
  String onBreakBackAt(String time) {
    return 'On break · back at $time';
  }

  @override
  String closedOpensAt(String when) {
    return 'Closed · opens $when';
  }

  @override
  String get viewDetails => 'View details';

  @override
  String openBreakAt(String time) {
    return 'Open · break at $time';
  }

  @override
  String get helpSupport => 'Help & support';

  @override
  String get searchHelpHint => 'Search questions…';

  @override
  String get reportCardTitle => 'Problem with a visit?';

  @override
  String get reportCardBody =>
      'Tell the business if the wait time was wrong or your turn was missed. They see your token number and what you write.';

  @override
  String get reportIssue => 'Report a queue issue';

  @override
  String get reportIssueHint => 'For wrong wait times or missed turns';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get faqTitle => 'Frequently asked questions';

  @override
  String get noHelpResults => 'No questions match your search.';

  @override
  String get faqTurnQ => 'How do I know when it\'s my turn?';

  @override
  String get faqTurnA =>
      'Your ticket shows your place in line and the estimated wait, live. The app also sends a message when only a few people are ahead of you and again when you are called.';

  @override
  String get faqMissedQ => 'What happens if I miss my call?';

  @override
  String get faqMissedA =>
      'Staff can call you again for a short while. If you still don\'t come, your ticket is marked as missed and you need to join again.';

  @override
  String get faqCancelQ => 'Can I cancel or reschedule an appointment?';

  @override
  String get faqCancelA =>
      'Yes. Open your ticket and tap Reschedule or Cancel. In a walk-in line, tap Leave queue so the people behind you move up.';

  @override
  String get faqWaitQ => 'How is my wait time worked out?';

  @override
  String get faqWaitA =>
      'From the people ahead of you, the counters that are open and how long each service usually takes. It updates as the line moves. It is an estimate, not a promise.';

  @override
  String get faqNoAppQ => 'Do I need the app?';

  @override
  String get faqNoAppA =>
      'No. Scan the business\'s QR code or open its link to join in your browser, and keep the ticket link. Some businesses also send WhatsApp or SMS updates.';

  @override
  String get faqEmergencyQ => 'Can I use this in an emergency?';

  @override
  String get faqEmergencyA =>
      'No. This app is not an emergency service. In an emergency, call 1122 or go straight to the hospital\'s emergency department.';

  @override
  String get reportWhichVisit => 'Which visit?';

  @override
  String get reportWhatWrong => 'What went wrong?';

  @override
  String get issueWrongWait => 'Wait time was wrong';

  @override
  String get issueMissedTurn => 'My turn was missed';

  @override
  String get issueOther => 'Something else';

  @override
  String get issueNoteLabel => 'What happened? (optional)';

  @override
  String get issueNoteHint => 'Please don\'t include medical details.';

  @override
  String get sendReport => 'Send report';

  @override
  String get reportSent => 'Report sent to the business';

  @override
  String get noRecentVisits =>
      'You have no visits from the last 7 days to report.';

  @override
  String get errorAlreadyReported => 'You already reported this visit.';

  @override
  String get customerReportsTitle => 'Customer reports';

  @override
  String get noCustomerReports => 'No reports in this period.';

  @override
  String needMoreTime(int minutes) {
    return 'Need $minutes more minutes';
  }

  @override
  String needMoreTimeHelp(int minutes) {
    return 'Running late? You keep your place and won\'t be called for $minutes minutes. You can do this once.';
  }

  @override
  String pushedBackUntil(String time) {
    return 'Got it. You keep your place and won\'t be called before $time.';
  }

  @override
  String heldUntilPill(String time) {
    return 'Back at $time';
  }

  @override
  String get faqPushBackQ => 'Can I push my turn back a few minutes?';

  @override
  String get faqPushBackA =>
      'Yes, once per ticket, before you are called. Tap \"Need 5 more minutes\" on your ticket. You keep your place, and the counter calls the next person until your 5 minutes are up.';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get legalDraftNotice =>
      'Draft: not yet reviewed by a lawyer. Bracketed parts are still to be decided.';

  @override
  String appVersion(String name, String version) {
    return '$name v$version';
  }

  @override
  String get agreeToTerms => 'By continuing you agree to the';

  @override
  String get errorRateLimited =>
      'Too many tries. Please wait a few minutes and try again.';

  @override
  String savePlaceNamed(String name) {
    return 'Save $name';
  }

  @override
  String unsavePlaceNamed(String name) {
    return 'Remove $name from saved places';
  }

  @override
  String joinQueueAt(String name) {
    return 'Join the queue at $name';
  }

  @override
  String bookAgainAt(String name) {
    return 'Book again at $name';
  }

  @override
  String callTokenToMyCounter(String token) {
    return 'Call token $token to my counter';
  }

  @override
  String moreActionsForToken(String token) {
    return 'More actions for token $token';
  }

  @override
  String get loading => 'Loading…';

  @override
  String get offlineTitle => 'You\'re offline';

  @override
  String get offlineBody => 'Check your internet connection, then try again.';

  @override
  String get offlineBanner =>
      'You\'re offline. We\'ll reconnect automatically.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get tryAgain => 'Try again';

  @override
  String get exportReport => 'Export';

  @override
  String get serviceFormHint =>
      'Something customers queue for, and how long it usually takes.';

  @override
  String get counterFormHint =>
      'A desk, chair, doctor or room where staff call customers.';

  @override
  String get inviteFormHint =>
      'They sign in with this number and see your console.';

  @override
  String get wardFormHint => 'Beds are created and numbered for you.';

  @override
  String bedFormHint(String ward) {
    return 'Add one more bed to $ward.';
  }

  @override
  String get minutesShort => 'min';

  @override
  String get currencyShort => 'Rs';

  @override
  String get serviceNameHint => 'e.g. Haircut, OPD consultation';

  @override
  String get counterNameHint => 'e.g. Chair 1, Room 4, Dr. Ayesha';

  @override
  String get wardNameHint => 'e.g. Maternity';

  @override
  String get avgMinutesHelp => 'Used to estimate how long people wait.';

  @override
  String get maxQueueHelp => 'Optional. Leave empty for no limit.';

  @override
  String get maxQueueShortLabel => 'Max people waiting';

  @override
  String get pricingSection => 'Price and limits';

  @override
  String get appointmentsSection => 'Appointments';

  @override
  String get activeHelp => 'Customers can join this service.';

  @override
  String get appointmentsHelp => 'Customers can also book a time.';

  @override
  String get counterServicesHelp =>
      'Choose at least one. Customers for these services are called here.';

  @override
  String get wardTypeLabel => 'Type';

  @override
  String bedPrefixHelp(String prefix) {
    return 'Beds will be named $prefix-1, $prefix-2 …';
  }

  @override
  String get roleStaffHelp => 'Runs the console: calls and serves customers.';

  @override
  String get roleAdminHelp =>
      'Everything staff can do, plus setup, staff and reports.';

  @override
  String get canManageBedsHelp => 'Admit, move and discharge patients.';

  @override
  String removeStaffTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeStaffBody =>
      'They lose access to this business straight away. You can invite them again later.';

  @override
  String get remove => 'Remove';

  @override
  String get decline => 'Decline';

  @override
  String get noVenuesYet => 'No live businesses yet.';

  @override
  String suspendTitle(String name) {
    return 'Suspend $name?';
  }

  @override
  String get suspendBody =>
      'It disappears from search and can\'t take customers. Everyone waiting or booked is told their ticket is cancelled. You can restore it later.';

  @override
  String declineTitle(String name) {
    return 'Decline $name?';
  }

  @override
  String get declineBody =>
      'The application is not approved. You can still approve it later.';

  @override
  String get exportCsv => 'Spreadsheet (CSV)';

  @override
  String get exportCsvHint => 'Opens in Excel or Google Sheets';

  @override
  String get exportPdf => 'PDF report';

  @override
  String get exportPdfHint => 'To print or share';

  @override
  String get exportSummary => 'Summary';

  @override
  String get exportPeriod => 'Period';

  @override
  String get exportBranch => 'Branch';

  @override
  String exportGenerated(String date) {
    return 'Generated $date';
  }

  @override
  String get exportTotalTickets => 'Total tickets';

  @override
  String get exportCancelled => 'Cancelled';

  @override
  String get exportWalkIns => 'Walk-ins';

  @override
  String get exportJoinedOnline => 'Joined online';

  @override
  String get exportAppointments => 'Appointments';

  @override
  String get exportWalkAwayRate => 'Walk-away rate';

  @override
  String get exportPeakHour => 'Busiest hour';

  @override
  String exportMinutes(String label) {
    return '$label (min)';
  }

  @override
  String exportPercent(String label) {
    return '$label (%)';
  }

  @override
  String exportRevenueRs(String label) {
    return '$label (Rs)';
  }

  @override
  String exportHours(String label) {
    return '$label (h)';
  }

  @override
  String get exportHour => 'Hour';

  @override
  String get exportArrivals => 'Arrivals';

  @override
  String get exportBeds => 'Beds';

  @override
  String get exportEtaSamples => 'Estimates checked';

  @override
  String get exportSpeedRatio => 'Speed (1.00 = average)';

  @override
  String get exportNoPersonalData =>
      'No customer names or phone numbers are included.';

  @override
  String get demoCodeHint => 'Demo: the code is always 123456.';
}
