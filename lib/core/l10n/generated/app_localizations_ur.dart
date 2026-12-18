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

  @override
  String get guestJoinTitle => 'قطار میں شامل ہوں';

  @override
  String get guestJoinIntro =>
      'ایپ کی ضرورت نہیں۔ آپ کو ایک لائیو ٹکٹ پیج ملے گا جسے آپ کھلا رکھ سکتے ہیں۔';

  @override
  String get yourNameLabel => 'آپ کا نام';

  @override
  String get phoneForUpdatesLabel => 'فون (اختیاری، اپ ڈیٹس کے لیے)';

  @override
  String get guestTicketHint =>
      'یہ پیج کھلا رکھیں یا لنک محفوظ کر لیں۔ اس پر قطار میں آپ کی لائیو جگہ نظر آتی ہے۔';

  @override
  String get copyTicketLink => 'ٹکٹ لنک کاپی کریں';

  @override
  String get signInToBook => 'بکنگ کے لیے سائن اِن کریں';

  @override
  String get signInForHistory => 'اکاؤنٹ ہے؟ سائن اِن کریں';

  @override
  String get pageNotFound => 'یہ پیج موجود نہیں یا ابھی کھلا نہیں۔';

  @override
  String get ticketLinkInvalid => 'یہ ٹکٹ لنک درست نہیں۔';

  @override
  String get publicPageTitle => 'پبلک پیج';

  @override
  String get publicPageHelp =>
      'یہ لنک شیئر کریں یا QR پرنٹ کریں۔ گاہک کسی بھی فون براؤزر سے شامل ہو سکتے ہیں، ایپ کی ضرورت نہیں۔';

  @override
  String get slugLabel => 'لنک کا نام';

  @override
  String get slugHelp => 'چھوٹے انگریزی حروف، نمبر اور ڈیش۔';

  @override
  String get listedInSearchLabel => 'تلاش میں دکھائیں';

  @override
  String get listedInSearchHelp =>
      'بند ہونے پر صرف لنک یا QR والے ہی آپ کو ڈھونڈ سکیں گے۔';

  @override
  String get scanToJoin => 'قطار میں شامل ہونے کے لیے اسکین کریں';

  @override
  String get openPublicPage => 'پیج کھولیں';

  @override
  String get webBadge => 'ویب';

  @override
  String get errorSlugTaken => 'یہ لنک نام پہلے سے لیا جا چکا ہے۔';

  @override
  String get chooseStaffTitle => 'آپ کس سے سروس لینا چاہیں گے؟';

  @override
  String get anyoneAvailable => 'جو بھی دستیاب ہو';

  @override
  String get anyoneAvailableHelp => 'عموماً سب سے کم انتظار';

  @override
  String withStaff(String name) {
    return '$name کے ساتھ';
  }

  @override
  String forStaff(String name) {
    return '$name کے لیے';
  }

  @override
  String get callToMyCounter => 'میرے کاؤنٹر پر بلائیں';

  @override
  String get customerChoosesStaffLabel =>
      'گاہک خود منتخب کر سکیں کہ کون سروس دے';

  @override
  String get customerChoosesStaffHelp =>
      'وہ ہر شخص کا انتظار دیکھ کر کسی خاص کو منتخب کر سکتے ہیں۔';

  @override
  String get assignmentLabel => 'اگلا گاہک کیسے دیا جائے';

  @override
  String get assignmentManual => 'دستی';

  @override
  String get assignmentAuto => 'خودکار';

  @override
  String get assignmentHelp =>
      'خودکار: جیسے ہی کوئی کاؤنٹر فارغ ہو، اگلے گاہک کو وہاں بلا لیا جاتا ہے۔';

  @override
  String get autoAssignOn =>
      'خودکار تقسیم آن ہے: آپ کے فارغ ہوتے ہی اگلے گاہک کو بلا لیا جاتا ہے۔';

  @override
  String get staffClosed => 'ابھی کام پر نہیں';

  @override
  String get anyoneOption => 'کوئی بھی';

  @override
  String get errorWrongCounter => 'یہ گاہک کسی اور کا انتظار کر رہا ہے۔';

  @override
  String get errorNotCheckedIn => 'اس گاہک نے ابھی چیک اِن نہیں کیا۔';

  @override
  String get staffMemberLabel => 'عملے کا رکن';

  @override
  String get etaSection => 'انتظار کے اندازے';

  @override
  String get kpiEtaOnTarget => 'دکھائی گئی حد کے اندر';

  @override
  String get kpiEtaError => 'اندازے میں اوسط فرق';

  @override
  String etaSamples(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گاہکوں کی بنیاد پر',
      one: '1 گاہک کی بنیاد پر',
    );
    return '$_temp0';
  }

  @override
  String get sortShortestWait => 'کم انتظار پہلے';

  @override
  String get closedShort => 'بند';

  @override
  String get kpiRevenue => 'آمدنی';

  @override
  String get kpiLeftWithoutService => 'سروس کے بغیر چلے گئے';

  @override
  String leftAfterWaiting(int minutes) {
    return 'جانے والوں نے اوسطاً $minutes منٹ انتظار کیا تھا';
  }

  @override
  String get staffSection => 'اسٹاف';

  @override
  String get colStaff => 'اسٹاف';

  @override
  String get colRevenue => 'آمدنی';

  @override
  String get colSpeed => 'رفتار';

  @override
  String speedFaster(String pct) {
    return '$pct تیز';
  }

  @override
  String speedSlower(String pct) {
    return '$pct سست';
  }

  @override
  String get speedAverage => 'اوسط';

  @override
  String get skipTheLine => 'قطار سے بچیں۔';

  @override
  String get loginTagline => 'اپنے فون سے قطار میں شامل ہوں اور بکنگ کریں۔';

  @override
  String get liveQueuing => 'لائیو ورچوئل قطار';

  @override
  String get mobileNumberLabel => 'موبائل نمبر';

  @override
  String stepOf(int step, int total) {
    return 'مرحلہ $step از $total';
  }

  @override
  String get authenticationLabel => 'تصدیق';

  @override
  String get enterCodeTitle => '6 ہندسوں کا کوڈ درج کریں';

  @override
  String sentTo(String phone) {
    return '$phone پر بھیجا گیا';
  }

  @override
  String get edit => 'ترمیم';

  @override
  String get verifyContinue => 'تصدیق کریں اور جاری رکھیں';

  @override
  String resendIn(String time) {
    return '$time میں دوبارہ بھیجیں';
  }

  @override
  String get resendCode => 'کوڈ دوبارہ بھیجیں';

  @override
  String get otpSecureNote => 'ایک بار استعمال ہونے والے SMS کوڈ سے محفوظ';

  @override
  String get otpSecureDetail => 'ہم آپ کا نمبر کاروباروں کو نہیں دیتے۔';

  @override
  String hiName(String name) {
    return 'سلام $name';
  }

  @override
  String get hiThere => 'سلام';

  @override
  String get searchPlacesHint => 'حجام، کلینک، بینک تلاش کریں…';

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جگہیں',
      one: '1 جگہ',
    );
    return '$_temp0';
  }

  @override
  String get activeInQueue => 'قطار میں فعال';

  @override
  String estShort(String estimate) {
    return 'تقریباً $estimate';
  }

  @override
  String get yourTokenLabel => 'آپ کا ٹوکن';

  @override
  String get stepJoined => 'شامل';

  @override
  String get stepWaiting => 'انتظار';

  @override
  String get stepTurn => 'باری';

  @override
  String get stepInService => 'سروس جاری';

  @override
  String get viewLiveTicket => 'لائیو ٹکٹ دیکھیں';

  @override
  String get exploreTitle => 'دریافت کریں اور قطار میں شامل ہوں';

  @override
  String get statusOpen => 'کھلا';

  @override
  String get availableNow => 'ابھی دستیاب';

  @override
  String waitInline(String estimate) {
    return '$estimate انتظار';
  }

  @override
  String get selectedService => 'منتخب سروس';

  @override
  String get chooseServiceTitle => 'سروس منتخب کریں';

  @override
  String get selectWhoTitle => 'منتخب کریں کہ کون سروس دے';

  @override
  String get liveStatus => 'لائیو صورتحال';

  @override
  String get recommended => 'تجویز کردہ';

  @override
  String get faster => 'تیز';

  @override
  String get away => 'موجود نہیں';

  @override
  String get shortestWaitTime => 'سب سے کم انتظار';

  @override
  String get joinFree => 'قطار میں شامل ہوں · مفت';

  @override
  String get freeCancelNote => 'فوری ڈیجیٹل ٹوکن · کسی بھی وقت مفت منسوخی';

  @override
  String aheadCount(int count) {
    return '$count آگے';
  }

  @override
  String get qrCheckInAvailable => 'ڈیجیٹل QR چیک اِن';

  @override
  String get businessTag => 'بزنس';

  @override
  String get locationBranch => 'مقام اور برانچ';

  @override
  String get tabConsole => 'کنسول';

  @override
  String get tabTriageBeds => 'ٹرائیج / بستر';

  @override
  String get tabReports => 'رپورٹس';

  @override
  String get tabSetup => 'ترتیب';

  @override
  String get activeWorkstation => 'فعال ورک اسٹیشن';

  @override
  String staffName(String name) {
    return 'اسٹاف: $name';
  }

  @override
  String nowServingAt(String counter) {
    return 'اب باری · $counter';
  }

  @override
  String get elapsedLabel => 'گزرا وقت';

  @override
  String estDurationProgress(int minutes, int pct) {
    return 'متوقع دورانیہ $minutes منٹ · $pct% مکمل';
  }

  @override
  String calledAgo(String time) {
    return '$time پہلے بلایا';
  }

  @override
  String get startService => 'سروس شروع کریں';

  @override
  String get completeAndNext => 'مکمل کریں اور اگلے کو بلائیں';

  @override
  String get readyForNext => 'اگلے گاہک کے لیے تیار';

  @override
  String get servedToday => 'آج خدمت';

  @override
  String get revenueToday => 'آج کی آمدنی';

  @override
  String get waitingListHeader => 'انتظار کی فہرست';

  @override
  String get addShort => 'شامل کریں';

  @override
  String get onlineJoin => 'آن لائن';

  @override
  String waitedMinutes(int minutes) {
    return '$minutes منٹ انتظار';
  }

  @override
  String get quickWalkIn => 'فوری واک اِن';

  @override
  String get customerNameHint => 'گاہک کا نام';

  @override
  String get performanceOverview => 'کارکردگی کا جائزہ';

  @override
  String get customRange => 'اپنی مدت';

  @override
  String walkOutInsight(int minutes, String hour) {
    return 'جانے والوں نے اوسطاً $minutes منٹ انتظار کیا تھا۔ زیادہ تر لوگ تقریباً $hour کے قریب چلے جاتے ہیں۔';
  }

  @override
  String get walkOutInsightTitle => 'قطار چھوڑنے والے';

  @override
  String get outcomeTitle => 'نتائج';

  @override
  String get outcomeServed => 'مکمل اور خدمت';

  @override
  String get outcomeLeft => 'سروس کے بغیر چلے گئے';

  @override
  String get outcomeNoShow => 'غیر حاضر';

  @override
  String outcomeTotal(int count) {
    return 'کل: $count';
  }

  @override
  String peakAt(String hour, int count) {
    return 'سب سے زیادہ: $hour ($count)';
  }

  @override
  String get queueFlowRules => 'قطار کے اصول';

  @override
  String get queueFlowRulesHelp => 'چیک اِن، کون کسے سروس دے، اور غیر حاضری۔';

  @override
  String get publicBookingPage => 'پبلک بکنگ پیج';

  @override
  String get publicBookingPageHelp =>
      'گاہک کسی بھی فون سے شامل ہوں یا بک کریں، ایپ کی ضرورت نہیں۔';

  @override
  String get tvDisplayHelp =>
      'ویٹنگ ایریا میں ٹی وی یا ٹیبلٹ کے لیے لائیو ٹوکن بورڈ۔';

  @override
  String get unsavedChanges => 'غیر محفوظ تبدیلیاں';

  @override
  String get discardChanges => 'رد کریں';

  @override
  String get saveApply => 'محفوظ کریں اور لاگو کریں';

  @override
  String get bedsReady => 'تیار';

  @override
  String get bedsInUse => 'زیرِ استعمال';

  @override
  String get bedsCleaningShort => 'صفائی';

  @override
  String get bedsHeld => 'مخصوص';

  @override
  String get bedsOutOfService => 'ناقابلِ استعمال';

  @override
  String get triageQueueTitle => 'ٹرائیج قطار';

  @override
  String get selectedPatient => 'منتخب مریض';

  @override
  String get assignBed => 'بستر دیں';

  @override
  String get reTriage => 'دوبارہ ٹرائیج';

  @override
  String get tapToAssign => 'دینے کے لیے ٹیپ کریں';

  @override
  String position(int n) {
    return 'نمبر #$n';
  }

  @override
  String get noPatientsWaiting => 'کوئی مریض انتظار میں نہیں۔';

  @override
  String get selectPatientHint =>
      'بستر دینے یا دوبارہ ٹرائیج کے لیے مریض منتخب کریں۔';

  @override
  String get webTicketActive => 'ویب ٹکٹ فعال · یہ پیج کھلا رکھیں';

  @override
  String get saveLink => 'لنک محفوظ کریں';

  @override
  String get yourTokenNumber => 'آپ کا ٹوکن نمبر';

  @override
  String get estWaitShort => 'متوقع انتظار';

  @override
  String get serviceShort => 'سروس';

  @override
  String get anyAvailable => 'جو بھی دستیاب';

  @override
  String get webWalkInPass => 'ویب واک اِن پاس';

  @override
  String get joinNoApp => 'قطار میں شامل ہوں — ایپ کی ضرورت نہیں';

  @override
  String get getWebTicket => 'لائیو ویب ٹکٹ حاصل کریں';

  @override
  String get noPasswordNote =>
      'پاس ورڈ یا ایپ کی ضرورت نہیں · یہ پیج محفوظ کر لیں';

  @override
  String get privacyNote => 'اس اسکرین پر نام کبھی نہیں دکھائے جاتے۔';

  @override
  String get nextLabel => 'اگلا';

  @override
  String liveWaiting(int count) {
    return 'لائیو · $count انتظار میں';
  }

  @override
  String get customerMessagesTitle => 'کسٹمر پیغامات';

  @override
  String get customerMessagesHelp =>
      'ایپ والے صارفین کو مفت اطلاعات ملتی ہیں۔ واک اِن اور ویب مہمان جو فون نمبر دیں انہیں واٹس ایپ یا ایس ایم ایس ملتا ہے (فی پیغام چارج)۔';

  @override
  String get notifyChannelLabel => 'ایپ کے بغیر صارفین کو پیغام بھیجیں بذریعہ';

  @override
  String get notifyOff => 'بند';

  @override
  String get notifyWhatsapp => 'واٹس ایپ';

  @override
  String get notifySms => 'ایس ایم ایس';

  @override
  String get notifyPush => 'ایپ';

  @override
  String get nearTurnLabel => 'جب اتنے لوگ آگے ہوں تو “باری قریب ہے” بھیجیں';

  @override
  String get messagesTodayTitle => 'آج کے پیغامات';

  @override
  String get messagesTodayEmpty => 'آج کوئی پیغام نہیں بھیجا گیا۔';

  @override
  String messagesSentCount(int count) {
    return '$count بھیجے گئے';
  }

  @override
  String get msgConfirmed => 'تصدیق';

  @override
  String get msgNearTurn => 'باری قریب ہے';

  @override
  String get msgYourTurn => 'آپ کی باری';

  @override
  String msgAhead(int count) {
    return '$count آگے';
  }

  @override
  String get msgDelayed => 'تاخیر ہو رہی ہے';

  @override
  String get sortNearest => 'قریب ترین';

  @override
  String get locationUnavailable =>
      'فاصلے کے لحاظ سے ترتیب کے لیے لوکیشن آن کریں۔';

  @override
  String distanceKm(String km) {
    return '$km کلومیٹر';
  }

  @override
  String get changeLabel => 'تبدیل کریں';

  @override
  String get selectDate => 'تاریخ منتخب کریں';

  @override
  String get morning => 'صبح';

  @override
  String get afternoon => 'دوپہر';

  @override
  String get evening => 'شام';

  @override
  String get summaryTitle => 'خلاصہ';

  @override
  String get dateAndTime => 'تاریخ اور وقت';

  @override
  String get totalLabel => 'کل';

  @override
  String payAtVenue(String price) {
    return '$price · ادائیگی موقع پر';
  }

  @override
  String get bookingNotifyNote =>
      'باری قریب آنے پر ہم آپ کو اطلاع دیں گے۔ اپنے ٹکٹ سے کسی بھی وقت منسوخ یا وقت تبدیل کریں۔';

  @override
  String get noPinYet => 'ابھی نقشے پر پن نہیں';

  @override
  String get pinnedLabel => 'نقشے پر پن لگا دیا گیا';

  @override
  String get pinHelp =>
      'اپنی جگہ پر کھڑے ہو کر لوکیشن استعمال کریں تاکہ صارفین “قریب ترین” سے آپ کو ڈھونڈ سکیں۔';

  @override
  String get clearPin => 'پن ہٹائیں';

  @override
  String get useCurrentLocation => 'میری موجودہ لوکیشن استعمال کریں';

  @override
  String get locationUnavailablePin =>
      'لوکیشن نہیں مل سکی۔ لوکیشن آن کر کے دوبارہ کوشش کریں۔';

  @override
  String get stepInfo => 'کاروبار کی معلومات';

  @override
  String get stepLocation => 'لوکیشن اور اوقات';

  @override
  String get stepReview => 'جائزہ';

  @override
  String get businessIdentity => 'کاروبار کی شناخت';

  @override
  String get venueLocation => 'جگہ کی لوکیشن';

  @override
  String get operatingHours => 'اوقاتِ کار';

  @override
  String get defaultHoursNote =>
      'شروع میں پیر تا ہفتہ، صبح 9 سے رات 9 بجے تک۔ اوقات، وقفے (مثلاً جمعہ) اور چھٹیاں سیٹ اپ → اوقات میں تبدیل کریں۔';

  @override
  String get readyToSubmit => 'جمع کرانے کے لیے تیار';

  @override
  String get afterSubmitTitle => 'آگے کیا ہوگا';

  @override
  String get afterSubmitNote =>
      'جائزے کے دوران سیٹ اپ میں اپنی سروسز، کاؤنٹرز اور عملہ شامل کریں۔ منظوری کے بعد صارفین آپ کو دیکھ سکیں گے۔';

  @override
  String get businessSetupLabel => 'کاروبار سیٹ اپ';

  @override
  String continueTo(String name) {
    return '$name پر جائیں';
  }

  @override
  String get submitForApproval => 'منظوری کے لیے جمع کرائیں';

  @override
  String get venueLocationHelp =>
      'صارفین اسے راستے اور “قریب ترین” کے لیے استعمال کرتے ہیں۔';

  @override
  String get overviewTitle => 'جائزہ';

  @override
  String get overviewHelp =>
      'تمام کاروباروں کی لائیو گنتی۔ کسی صارف کی تفصیل نہیں۔';

  @override
  String get pendingHelp =>
      'صارفین کو دکھانے سے پہلے تصدیق کریں کہ کاروبار اصلی ہے۔';

  @override
  String get activeBusinesses => 'فعال کاروبار';

  @override
  String get waitingNowLabel => 'ابھی انتظار میں';

  @override
  String get servedTodayLabel => 'آج خدمت ہوئی';

  @override
  String get messagesNotSentYet =>
      'آؤٹ باکس سے گنتی؛ اصل ترسیل فراہم کنندہ منتخب ہونے کے بعد شروع ہوگی۔';

  @override
  String get businessTypesTitle => 'کاروبار کی اقسام';

  @override
  String get liveVenuesTitle => 'لائیو مقامات';

  @override
  String get liveVenuesHelp =>
      'ہر برانچ کے کاؤنٹر، انتظار اور آج کا اوسط انتظار، سب سے مصروف پہلے۔';

  @override
  String get venueColumn => 'مقام اور برانچ';

  @override
  String get countersOpenColumn => 'کھلے کاؤنٹر';

  @override
  String get avgWaitTodayColumn => 'آج اوسط انتظار';

  @override
  String get statusColumn => 'حالت';

  @override
  String get busyLabel => 'مصروف';

  @override
  String get liveLabel => 'لائیو';

  @override
  String get refresh => 'تازہ کریں';

  @override
  String get navExplore => 'تلاش';

  @override
  String get navLiveTicket => 'لائیو ٹکٹ';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get noActiveTicket => 'آپ ابھی کسی قطار میں نہیں ہیں۔';

  @override
  String get profileTitle => 'پروفائل اور تاریخچہ';

  @override
  String get phoneVerified => 'تصدیق شدہ';

  @override
  String get visitsTotal => 'وزٹس';

  @override
  String get activeNow => 'ابھی قطار میں';

  @override
  String get avgWaitLabel => 'اوسط انتظار';

  @override
  String get notificationsTitle => 'اطلاعات';

  @override
  String get notificationsHelp =>
      'ہر وزٹ کے لیے اس ایپ پر بھیجی جاتی ہیں۔ فون کی سیٹنگز سے بند کریں۔';

  @override
  String get recentVisitsTitle => 'حالیہ وزٹس';

  @override
  String get filterAll => 'سب';

  @override
  String get noVisitsYet => 'ابھی کوئی وزٹ نہیں۔';

  @override
  String get bookAgain => 'دوبارہ بک کریں';

  @override
  String get savedPlacesTitle => 'محفوظ مقامات';

  @override
  String savedPlacesRow(int count) {
    return 'محفوظ مقامات ($count)';
  }

  @override
  String get searchSavedHint => 'محفوظ مقامات تلاش کریں…';

  @override
  String get noSavedPlaces => 'ابھی کوئی محفوظ مقام نہیں۔';

  @override
  String get savedPlacesHint =>
      'کسی بھی مقام پر بک مارک دبائیں تاکہ وہ یہاں محفوظ ہو جائے۔';

  @override
  String get savePlace => 'مقام محفوظ کریں';

  @override
  String get unsavePlace => 'محفوظ سے ہٹائیں';

  @override
  String get placeSaved => 'محفوظ ہو گیا';

  @override
  String get placeRemoved => 'محفوظ سے ہٹا دیا';

  @override
  String get openAllDay => '24 گھنٹے کھلا';

  @override
  String openClosesAt(String time) {
    return 'کھلا · $time بجے بند';
  }

  @override
  String get onBreak => 'وقفہ';

  @override
  String onBreakBackAt(String time) {
    return 'وقفہ · $time بجے واپس';
  }

  @override
  String closedOpensAt(String when) {
    return 'بند · $when کھلے گا';
  }

  @override
  String get viewDetails => 'تفصیل دیکھیں';

  @override
  String openBreakAt(String time) {
    return 'کھلا · $time بجے وقفہ';
  }

  @override
  String get helpSupport => 'مدد اور سپورٹ';

  @override
  String get searchHelpHint => 'سوالات تلاش کریں…';

  @override
  String get reportCardTitle => 'وزٹ میں کوئی مسئلہ؟';

  @override
  String get reportCardBody =>
      'اگر انتظار کا وقت غلط تھا یا آپ کی باری چھوٹ گئی تو کاروبار کو بتائیں۔ وہ آپ کا ٹوکن نمبر اور آپ کا لکھا ہوا دیکھیں گے۔';

  @override
  String get reportIssue => 'قطار کا مسئلہ رپورٹ کریں';

  @override
  String get reportIssueHint => 'غلط انتظار کے وقت یا چھوٹی ہوئی باری کے لیے';

  @override
  String get reportProblem => 'مسئلہ رپورٹ کریں';

  @override
  String get faqTitle => 'اکثر پوچھے جانے والے سوالات';

  @override
  String get noHelpResults => 'آپ کی تلاش سے کوئی سوال نہیں ملا۔';

  @override
  String get faqTurnQ => 'مجھے کیسے پتا چلے گا کہ میری باری آ گئی؟';

  @override
  String get faqTurnA =>
      'آپ کا ٹکٹ قطار میں آپ کی جگہ اور اندازاً انتظار براہِ راست دکھاتا ہے۔ جب آپ سے آگے چند لوگ رہ جائیں اور جب آپ کو بلایا جائے تو ایپ پیغام بھی بھیجتی ہے۔';

  @override
  String get faqMissedQ => 'اگر میں اپنی باری پر نہ پہنچوں تو کیا ہوگا؟';

  @override
  String get faqMissedA =>
      'عملہ تھوڑی دیر تک آپ کو دوبارہ بلا سکتا ہے۔ اگر پھر بھی آپ نہ آئیں تو ٹکٹ چھوٹا ہوا مان لیا جاتا ہے اور آپ کو دوبارہ شامل ہونا ہوگا۔';

  @override
  String get faqCancelQ => 'کیا میں اپوائنٹمنٹ منسوخ یا تبدیل کر سکتا ہوں؟';

  @override
  String get faqCancelA =>
      'جی ہاں۔ اپنا ٹکٹ کھولیں اور وقت بدلیں یا منسوخ کریں دبائیں۔ واک اِن قطار میں قطار چھوڑیں دبائیں تاکہ پیچھے والے آگے آ سکیں۔';

  @override
  String get faqWaitQ => 'میرا انتظار کا وقت کیسے نکالا جاتا ہے؟';

  @override
  String get faqWaitA =>
      'آپ سے آگے لوگوں، کھلے کاؤنٹرز اور ہر سروس میں عموماً لگنے والے وقت سے۔ قطار چلنے کے ساتھ یہ بدلتا رہتا ہے۔ یہ اندازہ ہے، وعدہ نہیں۔';

  @override
  String get faqNoAppQ => 'کیا مجھے ایپ کی ضرورت ہے؟';

  @override
  String get faqNoAppA =>
      'نہیں۔ کاروبار کا QR کوڈ اسکین کریں یا اس کا لنک کھول کر براؤزر میں شامل ہوں، اور ٹکٹ کا لنک سنبھال کر رکھیں۔ کچھ کاروبار واٹس ایپ یا SMS پر بھی اطلاع دیتے ہیں۔';

  @override
  String get faqEmergencyQ => 'کیا میں اسے ایمرجنسی میں استعمال کر سکتا ہوں؟';

  @override
  String get faqEmergencyA =>
      'نہیں۔ یہ ایپ ایمرجنسی سروس نہیں ہے۔ ایمرجنسی میں 1122 پر کال کریں یا سیدھا ہسپتال کی ایمرجنسی جائیں۔';

  @override
  String get reportWhichVisit => 'کون سا وزٹ؟';

  @override
  String get reportWhatWrong => 'کیا غلط ہوا؟';

  @override
  String get issueWrongWait => 'انتظار کا وقت غلط تھا';

  @override
  String get issueMissedTurn => 'میری باری چھوٹ گئی';

  @override
  String get issueOther => 'کچھ اور';

  @override
  String get issueNoteLabel => 'کیا ہوا؟ (اختیاری)';

  @override
  String get issueNoteHint => 'براہِ کرم طبی تفصیلات نہ لکھیں۔';

  @override
  String get sendReport => 'رپورٹ بھیجیں';

  @override
  String get reportSent => 'رپورٹ کاروبار کو بھیج دی گئی';

  @override
  String get noRecentVisits =>
      'پچھلے 7 دنوں میں آپ کا کوئی وزٹ نہیں جسے رپورٹ کیا جا سکے۔';

  @override
  String get errorAlreadyReported => 'آپ یہ وزٹ پہلے ہی رپورٹ کر چکے ہیں۔';

  @override
  String get customerReportsTitle => 'صارفین کی رپورٹس';

  @override
  String get noCustomerReports => 'اس مدت میں کوئی رپورٹ نہیں۔';

  @override
  String needMoreTime(int minutes) {
    return 'مزید $minutes منٹ چاہییں';
  }

  @override
  String needMoreTimeHelp(int minutes) {
    return 'دیر ہو رہی ہے؟ آپ کی جگہ برقرار رہے گی اور $minutes منٹ تک آپ کو نہیں بلایا جائے گا۔ یہ ایک بار کیا جا سکتا ہے۔';
  }

  @override
  String pushedBackUntil(String time) {
    return 'ٹھیک ہے۔ آپ کی جگہ برقرار ہے اور $time سے پہلے آپ کو نہیں بلایا جائے گا۔';
  }

  @override
  String heldUntilPill(String time) {
    return '$time پر واپس';
  }

  @override
  String get faqPushBackQ => 'کیا میں اپنی باری چند منٹ آگے کر سکتا ہوں؟';

  @override
  String get faqPushBackA =>
      'جی ہاں، ہر ٹکٹ پر ایک بار، بلائے جانے سے پہلے۔ اپنے ٹکٹ پر \"مزید 5 منٹ چاہییں\" دبائیں۔ آپ کی جگہ برقرار رہتی ہے اور 5 منٹ پورے ہونے تک کاؤنٹر اگلے شخص کو بلاتا ہے۔';

  @override
  String get termsOfService => 'شرائطِ استعمال';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get legalDraftNotice =>
      'مسودہ: ابھی وکیل نے جائزہ نہیں لیا۔ بریکٹ والے حصے ابھی طے ہونا باقی ہیں۔';

  @override
  String appVersion(String name, String version) {
    return '$name v$version';
  }

  @override
  String get agreeToTerms => 'جاری رکھ کر آپ ان سے متفق ہیں:';

  @override
  String get errorRateLimited =>
      'بہت زیادہ کوششیں۔ چند منٹ انتظار کر کے دوبارہ کوشش کریں۔';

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
  String get remove => 'ہٹائیں';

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
