// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'قطار';

  @override
  String get loginTitle => 'سائن اِن';

  @override
  String get phoneLabel => 'فون نمبر';

  @override
  String get phoneHint => '03XXXXXXXXX';

  @override
  String get sendCode => 'کوڈ بھیجیں';

  @override
  String get codeLabel => '6 ہندسوں کا کوڈ';

  @override
  String get verify => 'تصدیق کریں';

  @override
  String get changePhone => 'نمبر تبدیل کریں';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get findPlaceTitle => 'جگہ تلاش کریں';

  @override
  String get searchHint => 'نام سے تلاش کریں';

  @override
  String get allCategories => 'سب';

  @override
  String get categoryBarber => 'حجام';

  @override
  String get categorySalon => 'سیلون';

  @override
  String get categoryClinic => 'کلینک';

  @override
  String get categoryHospital => 'ہسپتال';

  @override
  String get categoryBank => 'بینک';

  @override
  String get categoryLab => 'لیب';

  @override
  String get categoryOther => 'دیگر';

  @override
  String get noResults => 'کچھ نہیں ملا';

  @override
  String waitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count انتظار میں',
      one: '1 انتظار میں',
      zero: 'کوئی انتظار میں نہیں',
    );
    return '$_temp0';
  }

  @override
  String yourTicketBanner(String token) {
    return 'آپ کا ٹکٹ $token';
  }

  @override
  String get servicesTitle => 'سروسز';

  @override
  String get joinQueue => 'قطار میں شامل ہوں';

  @override
  String priceLabel(String price) {
    return 'Rs $price';
  }

  @override
  String estimateRange(int min, int max) {
    return '$min–$max منٹ';
  }

  @override
  String get estimateNoWait => 'کوئی انتظار نہیں';

  @override
  String get noCounterOpen => 'اس وقت کوئی کاؤنٹر کھلا نہیں';

  @override
  String get viewMyTicket => 'میرا ٹکٹ دیکھیں';

  @override
  String get notEmergencyNotice =>
      'یہ ایپ ایمرجنسی سروس نہیں ہے۔ ایمرجنسی میں 1122 پر کال کریں۔';

  @override
  String get urgentFirstNotice => 'ہنگامی مریضوں کو پہلے دیکھا جا سکتا ہے۔';

  @override
  String get ticketTitle => 'آپ کا ٹکٹ';

  @override
  String get tokenLabel => 'ٹوکن';

  @override
  String peopleAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آپ سے آگے $count افراد',
      one: 'آپ سے آگے 1 شخص',
      zero: 'اگلی باری آپ کی ہے',
    );
    return '$_temp0';
  }

  @override
  String get estimatedWait => 'متوقع انتظار';

  @override
  String get statusBooked => 'بُک شدہ';

  @override
  String get statusWaiting => 'انتظار میں';

  @override
  String get statusCalled => 'آپ کی باری ہے';

  @override
  String get statusInService => 'سروس جاری ہے';

  @override
  String get statusCompleted => 'مکمل';

  @override
  String get statusCancelled => 'منسوخ';

  @override
  String get statusNoShow => 'غیر حاضر';

  @override
  String goToCounter(String counter) {
    return 'براہ کرم $counter پر جائیں';
  }

  @override
  String get updatedJustNow => 'ابھی اپ ڈیٹ ہوا';

  @override
  String updatedMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes منٹ پہلے اپ ڈیٹ ہوا',
      one: '1 منٹ پہلے اپ ڈیٹ ہوا',
    );
    return '$_temp0';
  }

  @override
  String get leaveQueue => 'قطار چھوڑیں';

  @override
  String get leaveQueueConfirm => 'قطار چھوڑنی ہے؟ آپ کی باری ختم ہو جائے گی۔';

  @override
  String get stay => 'رُکیں';

  @override
  String get leave => 'چھوڑیں';

  @override
  String get backToHome => 'ہوم پر واپس';

  @override
  String get staffConsoleTitle => 'اسٹاف کنسول';

  @override
  String get noBranches => 'آپ کو ابھی کسی برانچ میں شامل نہیں کیا گیا۔';

  @override
  String get counterLabel => 'کاؤنٹر';

  @override
  String get counterOpen => 'کھلا';

  @override
  String get counterPaused => 'وقفہ';

  @override
  String get counterClosed => 'بند';

  @override
  String get openCounterToCall => 'گاہکوں کو بلانے کے لیے کاؤنٹر کھولیں۔';

  @override
  String get callNext => 'اگلے کو بلائیں';

  @override
  String get nowServing => 'اب باری';

  @override
  String get actionCheckIn => 'چیک اِن';

  @override
  String get actionCall => 'بلائیں';

  @override
  String get actionRecall => 'دوبارہ بلائیں';

  @override
  String get actionStart => 'شروع کریں';

  @override
  String get actionSkip => 'چھوڑ دیں';

  @override
  String get actionNoShow => 'غیر حاضر';

  @override
  String get actionComplete => 'مکمل کریں';

  @override
  String get actionTransfer => 'منتقل کریں';

  @override
  String get actionCancel => 'ٹکٹ منسوخ کریں';

  @override
  String waitingListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتظار میں ($count)',
      zero: 'انتظار میں',
    );
    return '$_temp0';
  }

  @override
  String atCounter(String counter) {
    return '$counter پر';
  }

  @override
  String get addWalkIn => 'واک اِن شامل کریں';

  @override
  String get nameLabel => 'نام';

  @override
  String get phoneOptionalLabel => 'فون (اختیاری)';

  @override
  String get serviceLabel => 'سروس';

  @override
  String get add => 'شامل کریں';

  @override
  String get cancel => 'منسوخ';

  @override
  String walkInAdded(String token) {
    return 'ٹوکن $token شامل ہو گیا';
  }

  @override
  String get transferTo => 'منتقل کریں';

  @override
  String get queueEmptyMessage => 'کوئی انتظار میں نہیں';

  @override
  String get adminTitle => 'پلیٹ فارم ایڈمن';

  @override
  String get comingSoon => 'جلد آ رہا ہے';

  @override
  String get errorGeneric => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get errorInvalidOtp => 'یہ کوڈ درست نہیں ہے۔';

  @override
  String get errorAlreadyHasTicket => 'یہاں آپ کا پہلے سے ایک فعال ٹکٹ ہے۔';

  @override
  String get errorQueueFull => 'یہ قطار اس وقت بھری ہوئی ہے۔';

  @override
  String get errorCounterBusy => 'پہلے موجودہ گاہک کو مکمل کریں۔';

  @override
  String get errorForbidden => 'آپ کو اس تک رسائی نہیں ہے۔';

  @override
  String get errorNotFound => 'نہیں ملا۔';

  @override
  String get errorBusinessNotApproved =>
      'یہ کاروبار ابھی بکنگ کے لیے دستیاب نہیں۔';

  @override
  String get errorBranchClosed => 'یہ جگہ اس وقت بند ہے۔';

  @override
  String get errorInvalidTransition =>
      'یہ عمل اب ممکن نہیں۔ فہرست تازہ کر دی گئی ہے۔';

  @override
  String get errorNetwork => 'کنکشن نہیں ہے۔ آخری معلومات دکھائی جا رہی ہیں۔';

  @override
  String get businessSetupTitle => 'کاروبار کی ترتیب';

  @override
  String get businessPendingNotice =>
      'آپ کا کاروبار منظوری کا منتظر ہے۔ گاہک ابھی اسے نہیں دیکھ سکتے، لیکن آپ ترتیب مکمل کر سکتے ہیں۔';

  @override
  String get businessSuspendedNotice =>
      'یہ کاروبار معطل ہے۔ گاہک اس کی قطار میں شامل نہیں ہو سکتے۔';

  @override
  String get noCountersYet =>
      'ابھی کوئی کاؤنٹر نہیں۔ کاروبار کی ترتیب میں شامل کریں۔';

  @override
  String get registerBusinessTitle => 'اپنا کاروبار رجسٹر کریں';

  @override
  String get registerBusinessIntro =>
      'شروع کرنا مفت ہے۔ گاہکوں کو دکھانے سے پہلے ہم ہر کاروبار کا جائزہ لیتے ہیں۔';

  @override
  String get businessNameLabel => 'کاروبار کا نام';

  @override
  String get businessTypeLabel => 'قسم';

  @override
  String get branchNameLabel => 'برانچ / علاقہ';

  @override
  String get branchNameHint => 'مثلاً گلبرگ';

  @override
  String get addressLabel => 'پتہ';

  @override
  String get register => 'رجسٹر کریں';

  @override
  String get requiredField => 'ضروری ہے';

  @override
  String get tabServices => 'سروسز';

  @override
  String get tabCounters => 'کاؤنٹرز';

  @override
  String get tabHours => 'اوقات';

  @override
  String get tabStaff => 'اسٹاف';

  @override
  String get addService => 'سروس شامل کریں';

  @override
  String get editService => 'سروس میں ترمیم';

  @override
  String get avgMinutesLabel => 'فی گاہک اوسط منٹ';

  @override
  String get priceOptionalLabel => 'قیمت (اختیاری)';

  @override
  String get maxQueueOptionalLabel =>
      'زیادہ سے زیادہ انتظار کرنے والے (اختیاری)';

  @override
  String get activeLabel => 'فعال';

  @override
  String get inactiveLabel => 'غیر فعال';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String minutesValue(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get noServicesYet => 'ابھی کوئی سروس نہیں۔';

  @override
  String get addCounter => 'کاؤنٹر شامل کریں';

  @override
  String get editCounter => 'کاؤنٹر میں ترمیم';

  @override
  String get counterKindLabel => 'قسم';

  @override
  String get counterKindDesk => 'ڈیسک';

  @override
  String get counterKindChair => 'کرسی';

  @override
  String get counterKindDoctor => 'ڈاکٹر';

  @override
  String get counterKindRoom => 'کمرہ';

  @override
  String get servicesServedLabel => 'یہاں دی جانے والی سروسز';

  @override
  String get addServiceFirst => 'پہلے ایک سروس شامل کریں۔';

  @override
  String get dayClosed => 'بند';

  @override
  String get addBreak => 'وقفہ شامل کریں';

  @override
  String breakLabel(String from, String to) {
    return 'وقفہ $from–$to';
  }

  @override
  String get holidaysTitle => 'چھٹیاں';

  @override
  String get addHoliday => 'چھٹی شامل کریں';

  @override
  String get holidayReasonLabel => 'وجہ (اختیاری)';

  @override
  String get noHolidays => 'کوئی چھٹی نہیں';

  @override
  String get scheduleOpenAfterClose =>
      'بند ہونے کا وقت کھلنے کے بعد ہونا چاہیے۔';

  @override
  String get scheduleBreakOutside => 'وقفہ کھلے اوقات کے اندر ہونا چاہیے۔';

  @override
  String get scheduleBreaksOverlap => 'وقفے ایک دوسرے پر آ رہے ہیں۔';

  @override
  String get inviteStaff => 'اسٹاف کو مدعو کریں';

  @override
  String get roleLabel => 'کردار';

  @override
  String get roleBusinessAdmin => 'ایڈمن';

  @override
  String get roleStaff => 'اسٹاف';

  @override
  String get invitePending => 'مدعو · ابھی سائن اپ نہیں کیا';

  @override
  String inviteSent(String phone) {
    return '$phone کو مدعو کر دیا۔ سائن اِن کرنے پر رسائی مل جائے گی۔';
  }

  @override
  String get remove => 'ہٹائیں';

  @override
  String get closedNow => 'اس وقت بند';

  @override
  String openToday(String from, String to) {
    return 'آج کھلا $from–$to';
  }

  @override
  String get closedToday => 'آج بند';

  @override
  String get holidayToday => 'آج بند (چھٹی)';

  @override
  String get pendingTitle => 'منظوری کے منتظر';

  @override
  String get allBusinessesTitle => 'تمام کاروبار';

  @override
  String get approve => 'منظور کریں';

  @override
  String get suspend => 'معطل کریں';

  @override
  String get reapprove => 'دوبارہ منظور کریں';

  @override
  String get statusPendingBusiness => 'زیرِ غور';

  @override
  String get statusApprovedBusiness => 'منظور شدہ';

  @override
  String get statusSuspendedBusiness => 'معطل';

  @override
  String get noPending => 'جائزے کے لیے کچھ نہیں';

  @override
  String ownerLabel(String phone) {
    return 'مالک $phone';
  }

  @override
  String get errorInvalidInput =>
      'براہ کرم تفصیلات چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get errorLastAdmin => 'ہر کاروبار میں کم از کم ایک ایڈمن ضروری ہے۔';

  @override
  String get language => 'زبان';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get tabSettings => 'ترتیبات';

  @override
  String get requireCheckInLabel => 'چیک اِن لازمی';

  @override
  String get requireCheckInHelp =>
      'گاہکوں کی جگہ قطار میں برقرار رہتی ہے لیکن چیک اِن کے بعد ہی انہیں بلایا جا سکتا ہے (ویٹنگ روم اسکرین پر QR اسکین کریں، یا اسٹاف چیک اِن کرے)۔';

  @override
  String get noShowMinutesLabel =>
      'اگر اتنی دیر میں کاؤنٹر پر نہ آئیں تو غیر حاضر شمار کریں';

  @override
  String get waitingRoomScreenTitle => 'ویٹنگ روم اسکرین';

  @override
  String get waitingRoomScreenHelp =>
      'اسے برانچ میں ٹی وی یا ٹیبلٹ پر کھولیں۔ اس پر صرف ٹوکن نمبر دکھائے جاتے ہیں، نام کبھی نہیں۔';

  @override
  String get openScreen => 'اسکرین کھولیں';

  @override
  String get copyLink => 'لنک کاپی کریں';

  @override
  String get linkCopied => 'لنک کاپی ہو گیا';

  @override
  String get resetLink => 'لنک تبدیل کریں';

  @override
  String get resetLinkHelp =>
      'پرانی اسکرینیں تب تک کام نہیں کریں گی جب تک آپ ان پر نیا لنک نہ کھولیں۔';

  @override
  String get upNext => 'اگلی باری';

  @override
  String get scanToCheckIn => 'چیک اِن کے لیے اسکین کریں';

  @override
  String checkInCodeValue(String code) {
    return 'کوڈ: $code';
  }

  @override
  String get displayInvalidLink =>
      'یہ اسکرین لنک اب درست نہیں۔ کاروبار کی ترتیب سے دوبارہ کھولیں۔';

  @override
  String get checkInTitle => 'پہنچ کر چیک اِن کریں';

  @override
  String get checkInHelp =>
      'قطار میں آپ کی جگہ برقرار رہے گی، لیکن چیک اِن کے بعد ہی آپ کو بلایا جائے گا۔';

  @override
  String get scanQr => 'QR اسکین کریں';

  @override
  String get enterCode => 'کوڈ درج کریں';

  @override
  String get checkInCodeLabel => 'اسکرین پر دکھایا گیا کوڈ';

  @override
  String get checkedIn => 'چیک اِن ہو گیا';

  @override
  String get notCheckedIn => 'چیک اِن نہیں ہوا';

  @override
  String arriveWithin(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'براہ کرم $minutes منٹ میں پہنچیں',
      one: 'براہ کرم 1 منٹ میں پہنچیں',
      zero: 'براہ کرم ابھی کاؤنٹر پر جائیں',
    );
    return '$_temp0';
  }

  @override
  String get scanTitle => 'چیک اِن QR اسکین کریں';

  @override
  String get cameraUnavailable =>
      'کیمرہ دستیاب نہیں۔ اس کے بجائے کوڈ درج کریں۔';

  @override
  String get errorTooManyNoShows =>
      'آپ حال ہی میں یہاں کئی باریاں چھوڑ چکے ہیں، اس لیے فی الحال آن لائن شامل نہیں ہو سکتے۔ براہ کرم کاؤنٹر پر رابطہ کریں۔';

  @override
  String get errorInvalidCheckInCode =>
      'یہ کوڈ درست نہیں۔ کاؤنٹر پر اسکرین دیکھیں۔';

  @override
  String get bookAppointment => 'وقت لیں';

  @override
  String get bookTitle => 'اپوائنٹمنٹ بُک کریں';

  @override
  String get rescheduleTitle => 'نیا وقت منتخب کریں';

  @override
  String get today => 'آج';

  @override
  String get tomorrow => 'کل';

  @override
  String get noSlots => 'اس دن کوئی وقت خالی نہیں۔';

  @override
  String slotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count باقی',
      one: '1 باقی',
      zero: 'بھرا ہوا',
    );
    return '$_temp0';
  }

  @override
  String confirmBooking(String day, String time) {
    return '$day $time بُک کریں';
  }

  @override
  String confirmReschedule(String day, String time) {
    return '$day $time پر منتقل کریں';
  }

  @override
  String appointmentOn(String day, String time) {
    return 'اپوائنٹمنٹ $day $time';
  }

  @override
  String get appointmentHelp =>
      'چند منٹ پہلے پہنچیں۔ آپ کو آپ کے وقت پر بلایا جائے گا۔';

  @override
  String get reschedule => 'وقت تبدیل کریں';

  @override
  String get cancelAppointment => 'اپوائنٹمنٹ منسوخ کریں';

  @override
  String get cancelAppointmentConfirm => 'یہ اپوائنٹمنٹ منسوخ کرنی ہے؟';

  @override
  String get keepAppointment => 'رہنے دیں';

  @override
  String bookedAt(String time) {
    return 'بُک شدہ $time';
  }

  @override
  String get allowAppointmentsLabel => 'اپوائنٹمنٹ کی اجازت';

  @override
  String get slotMinutesLabel => 'اپوائنٹمنٹ کا دورانیہ (منٹ)';

  @override
  String get slotCapacityLabel => 'ہر وقت کے لیے بکنگز';

  @override
  String get errorSlotUnavailable =>
      'یہ وقت اب دستیاب نہیں۔ براہ کرم کوئی اور وقت منتخب کریں۔';

  @override
  String get errorTooEarly => 'آپ اپوائنٹمنٹ والے دن ہی چیک اِن کر سکتے ہیں۔';

  @override
  String get reportsTitle => 'رپورٹس';

  @override
  String get rangeToday => 'آج';

  @override
  String get range7Days => 'پچھلے 7 دن';

  @override
  String get range30Days => 'پچھلے 30 دن';

  @override
  String get kpiServed => 'خدمت کی گئی';

  @override
  String get kpiAvgWait => 'اوسط انتظار';

  @override
  String get kpiNoShowRate => 'غیر حاضری کی شرح';

  @override
  String get kpiAvgService => 'اوسط سروس کا وقت';

  @override
  String get noValue => '—';

  @override
  String get noDataForRange => 'اس مدت میں کوئی ٹکٹ نہیں۔';

  @override
  String get arrivalsByHourTitle => 'فی گھنٹہ آمد';

  @override
  String busiestHour(String hour) {
    return 'سب سے زیادہ رش تقریباً $hour';
  }

  @override
  String arrivalsTooltip(String hour, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آمد',
      one: '1 آمد',
    );
    return '$hour: $_temp0';
  }

  @override
  String get dailyTitle => 'روزانہ خدمت اور غیر حاضری';

  @override
  String get legendServed => 'خدمت کی گئی';

  @override
  String get legendNoShows => 'غیر حاضر';

  @override
  String dayTooltip(String day, int served, int noShows) {
    return '$day: $served خدمت، $noShows غیر حاضر';
  }

  @override
  String get byServiceTitle => 'سروس کے لحاظ سے';

  @override
  String get colDay => 'دن';

  @override
  String get colService => 'سروس';

  @override
  String get colServed => 'خدمت';

  @override
  String get colNoShows => 'غیر حاضر';

  @override
  String get colAvgWait => 'اوسط انتظار';

  @override
  String get colAvgService => 'اوسط سروس';

  @override
  String ticketMix(int walkIns, int remote, int appointments, int cancelled) {
    return '$walkIns واک اِن · $remote آن لائن شامل · $appointments اپوائنٹمنٹس · $cancelled منسوخ';
  }

  @override
  String get showTable => 'ٹیبل کی صورت میں دکھائیں';

  @override
  String get showChart => 'چارٹ کی صورت میں دکھائیں';

  @override
  String get setTriage => 'ٹرائیج لیول مقرر کریں';

  @override
  String get triage1 => '1 · فوری بحالی';

  @override
  String get triage2 => '2 · ہنگامی';

  @override
  String get triage3 => '3 · فوری';

  @override
  String get triage4 => '4 · کم فوری';

  @override
  String get triage5 => '5 · غیر فوری';

  @override
  String triageChip(int level) {
    return 'T$level';
  }

  @override
  String get urgentFlagged => 'مریض نے فوری توجہ مانگی';

  @override
  String get flagUrgent => 'مجھے فوری توجہ چاہیے';

  @override
  String get flagUrgentConfirm =>
      'اسٹاف کو اطلاع دیں کہ آپ کو فوری توجہ چاہیے؟ ترتیب کا فیصلہ اسٹاف طبی ضرورت کے مطابق کرتا ہے۔';

  @override
  String get alertStaff => 'اسٹاف کو اطلاع دیں';

  @override
  String get urgentFlagSent => 'اسٹاف کو اطلاع دے دی گئی ہے۔';

  @override
  String get bedBoardTitle => 'بستر';

  @override
  String get bedAvailable => 'دستیاب';

  @override
  String get bedReserved => 'مخصوص';

  @override
  String get bedOccupied => 'زیرِ استعمال';

  @override
  String get bedCleaning => 'صفائی';

  @override
  String get bedMaintenance => 'ناقابلِ استعمال';

  @override
  String wardOccupancy(int occupied, int total) {
    return '$occupied/$total زیرِ استعمال';
  }

  @override
  String bedsSummary(int available, int occupied, int cleaning) {
    return '$available دستیاب · $occupied زیرِ استعمال · $cleaning صفائی';
  }

  @override
  String get assignPatient => 'مریض کو بستر دیں';

  @override
  String get noCandidates => 'آج کوئی ایسا مریض نہیں جس کے پاس بستر نہ ہو۔';

  @override
  String get transferPatient => 'دوسرے بستر پر منتقل کریں';

  @override
  String get chooseBed => 'بستر منتخب کریں';

  @override
  String get noFreeBeds => 'کوئی خالی بستر نہیں۔';

  @override
  String get discharge => 'ڈسچارج';

  @override
  String dischargeConfirm(String name, String bed) {
    return '$name کو $bed سے ڈسچارج کریں؟ بستر صفائی میں چلا جائے گا۔';
  }

  @override
  String get markCleaned => 'صاف ہو گیا';

  @override
  String get startMaintenance => 'استعمال سے ہٹائیں';

  @override
  String get endMaintenance => 'دوبارہ استعمال میں';

  @override
  String sinceTime(String time) {
    return '$time سے';
  }

  @override
  String get viewOnly =>
      'آپ بستر دیکھ سکتے ہیں۔ تبدیلی کے لیے ایڈمن سے رسائی لیں۔';

  @override
  String get wardTypeGeneral => 'جنرل';

  @override
  String get wardTypeIcu => 'آئی سی یو';

  @override
  String get wardTypeEmergency => 'ایمرجنسی';

  @override
  String get wardTypeMaternity => 'زچگی';

  @override
  String get wardTypePediatric => 'بچوں کا';

  @override
  String get wardTypeOther => 'دیگر';

  @override
  String get tabWards => 'وارڈز';

  @override
  String get addWard => 'وارڈ شامل کریں';

  @override
  String get wardNameLabel => 'وارڈ کا نام';

  @override
  String get bedCountLabel => 'بستروں کی تعداد';

  @override
  String get bedPrefixLabel => 'بستر کے نام کا آغاز';

  @override
  String get addBed => 'بستر شامل کریں';

  @override
  String get bedLabel => 'بستر کا نام';

  @override
  String get noWardsYet => 'ابھی کوئی وارڈ نہیں۔';

  @override
  String bedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بستر',
      one: '1 بستر',
    );
    return '$_temp0';
  }

  @override
  String get canManageBedsLabel => 'بستروں کا انتظام کر سکتا ہے';

  @override
  String get errorBedTaken =>
      'یہ بستر ابھی کسی اور کو دے دیا گیا۔ بورڈ تازہ کر دیا گیا ہے۔';

  @override
  String waitlistTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتظار کی فہرست ($count)',
      zero: 'انتظار کی فہرست',
    );
    return '$_temp0';
  }

  @override
  String get addToWaitlist => 'انتظار کی فہرست میں شامل کریں';

  @override
  String get waitlistEmpty => 'کوئی بستر کا منتظر نہیں۔';

  @override
  String offeredBed(String bed) {
    return 'بستر $bed مخصوص';
  }

  @override
  String addedAtTime(String time) {
    return '$time پر شامل';
  }

  @override
  String get reserveForPatient => 'مریض کے لیے مخصوص کریں';

  @override
  String reservedFor(String name) {
    return '$name کے لیے مخصوص';
  }

  @override
  String admitPatient(String name) {
    return '$name کو داخل کریں';
  }

  @override
  String get cancelReservation => 'مخصوص ختم کریں';

  @override
  String get cancelReservationConfirm =>
      'یہ بستر آزاد کریں؟ انتظار کرنے والا مریض فہرست سے نکل جائے گا اور بستر اگلے مریض کو ملے گا۔';

  @override
  String get bedsSection => 'بستر';

  @override
  String get kpiOccupancy => 'بستروں کا استعمال';

  @override
  String get kpiAdmissions => 'داخلے';

  @override
  String get kpiAvgStay => 'اوسط قیام';

  @override
  String get kpiOccupiedNow => 'اس وقت زیرِ استعمال';

  @override
  String occupiedNowValue(int occupied, int total) {
    return '$occupied/$total';
  }

  @override
  String hoursValue(String hours) {
    return '$hours گھنٹے';
  }
}
