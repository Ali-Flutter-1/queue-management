import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'03XXXXXXXXX'**
  String get phoneHint;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @changePhone.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changePhone;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @findPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a place'**
  String get findPlaceTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @categoryBarber.
  ///
  /// In en, this message translates to:
  /// **'Barber'**
  String get categoryBarber;

  /// No description provided for @categorySalon.
  ///
  /// In en, this message translates to:
  /// **'Salon'**
  String get categorySalon;

  /// No description provided for @categoryClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get categoryClinic;

  /// No description provided for @categoryHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get categoryHospital;

  /// No description provided for @categoryBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get categoryBank;

  /// No description provided for @categoryLab.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get categoryLab;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noResults;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one waiting} =1{1 waiting} other{{count} waiting}}'**
  String waitingCount(int count);

  /// No description provided for @yourTicketBanner.
  ///
  /// In en, this message translates to:
  /// **'Your ticket {token}'**
  String yourTicketBanner(String token);

  /// No description provided for @servicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get servicesTitle;

  /// No description provided for @joinQueue.
  ///
  /// In en, this message translates to:
  /// **'Join queue'**
  String get joinQueue;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Rs {price}'**
  String priceLabel(String price);

  /// No description provided for @estimateRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} min'**
  String estimateRange(int min, int max);

  /// No description provided for @estimateNoWait.
  ///
  /// In en, this message translates to:
  /// **'No wait'**
  String get estimateNoWait;

  /// No description provided for @noCounterOpen.
  ///
  /// In en, this message translates to:
  /// **'No counter open right now'**
  String get noCounterOpen;

  /// No description provided for @viewMyTicket.
  ///
  /// In en, this message translates to:
  /// **'View my ticket'**
  String get viewMyTicket;

  /// No description provided for @notEmergencyNotice.
  ///
  /// In en, this message translates to:
  /// **'This app is not an emergency service. In an emergency, call 1122.'**
  String get notEmergencyNotice;

  /// No description provided for @urgentFirstNotice.
  ///
  /// In en, this message translates to:
  /// **'Urgent cases may be seen first.'**
  String get urgentFirstNotice;

  /// No description provided for @ticketTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ticket'**
  String get ticketTitle;

  /// No description provided for @tokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get tokenLabel;

  /// No description provided for @peopleAhead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{You\'re next} =1{1 person ahead of you} other{{count} people ahead of you}}'**
  String peopleAhead(int count);

  /// No description provided for @estimatedWait.
  ///
  /// In en, this message translates to:
  /// **'Estimated wait'**
  String get estimatedWait;

  /// No description provided for @statusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get statusBooked;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @statusCalled.
  ///
  /// In en, this message translates to:
  /// **'It\'s your turn'**
  String get statusCalled;

  /// No description provided for @statusInService.
  ///
  /// In en, this message translates to:
  /// **'Being served'**
  String get statusInService;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusNoShow;

  /// No description provided for @goToCounter.
  ///
  /// In en, this message translates to:
  /// **'Please go to {counter}'**
  String goToCounter(String counter);

  /// No description provided for @updatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get updatedJustNow;

  /// No description provided for @updatedMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Updated 1 min ago} other{Updated {minutes} min ago}}'**
  String updatedMinutesAgo(int minutes);

  /// No description provided for @leaveQueue.
  ///
  /// In en, this message translates to:
  /// **'Leave queue'**
  String get leaveQueue;

  /// No description provided for @leaveQueueConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave the queue? You will lose your place.'**
  String get leaveQueueConfirm;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @staffConsoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff console'**
  String get staffConsoleTitle;

  /// No description provided for @noBranches.
  ///
  /// In en, this message translates to:
  /// **'You are not assigned to a branch yet.'**
  String get noBranches;

  /// No description provided for @counterLabel.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counterLabel;

  /// No description provided for @counterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get counterOpen;

  /// No description provided for @counterPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get counterPaused;

  /// No description provided for @counterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get counterClosed;

  /// No description provided for @openCounterToCall.
  ///
  /// In en, this message translates to:
  /// **'Open the counter to call customers.'**
  String get openCounterToCall;

  /// No description provided for @callNext.
  ///
  /// In en, this message translates to:
  /// **'Call next'**
  String get callNext;

  /// No description provided for @nowServing.
  ///
  /// In en, this message translates to:
  /// **'Now serving'**
  String get nowServing;

  /// No description provided for @actionCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get actionCheckIn;

  /// No description provided for @actionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionRecall.
  ///
  /// In en, this message translates to:
  /// **'Recall'**
  String get actionRecall;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get actionNoShow;

  /// No description provided for @actionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get actionComplete;

  /// No description provided for @actionTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get actionTransfer;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel ticket'**
  String get actionCancel;

  /// No description provided for @waitingListTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Waiting} other{Waiting ({count})}}'**
  String waitingListTitle(int count);

  /// No description provided for @atCounter.
  ///
  /// In en, this message translates to:
  /// **'At {counter}'**
  String atCounter(String counter);

  /// No description provided for @addWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Add walk-in'**
  String get addWalkIn;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptionalLabel;

  /// No description provided for @serviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceLabel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @walkInAdded.
  ///
  /// In en, this message translates to:
  /// **'Token {token} added'**
  String walkInAdded(String token);

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to'**
  String get transferTo;

  /// No description provided for @queueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting'**
  String get queueEmptyMessage;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform admin'**
  String get adminTitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct.'**
  String get errorInvalidOtp;

  /// No description provided for @errorAlreadyHasTicket.
  ///
  /// In en, this message translates to:
  /// **'You already have an active ticket here.'**
  String get errorAlreadyHasTicket;

  /// No description provided for @errorQueueFull.
  ///
  /// In en, this message translates to:
  /// **'This queue is full right now.'**
  String get errorQueueFull;

  /// No description provided for @errorCounterBusy.
  ///
  /// In en, this message translates to:
  /// **'Finish the current customer first.'**
  String get errorCounterBusy;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorBusinessNotApproved.
  ///
  /// In en, this message translates to:
  /// **'This business is not open for bookings yet.'**
  String get errorBusinessNotApproved;

  /// No description provided for @errorBranchClosed.
  ///
  /// In en, this message translates to:
  /// **'This place is closed right now.'**
  String get errorBranchClosed;

  /// No description provided for @errorInvalidTransition.
  ///
  /// In en, this message translates to:
  /// **'That action is not possible any more. The list has been refreshed.'**
  String get errorInvalidTransition;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @businessSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Business setup'**
  String get businessSetupTitle;

  /// No description provided for @businessPendingNotice.
  ///
  /// In en, this message translates to:
  /// **'Your business is waiting for approval. Customers can\'t see it yet, but you can finish setting it up.'**
  String get businessPendingNotice;

  /// No description provided for @businessSuspendedNotice.
  ///
  /// In en, this message translates to:
  /// **'This business is suspended. Customers can\'t join its queues.'**
  String get businessSuspendedNotice;

  /// No description provided for @noCountersYet.
  ///
  /// In en, this message translates to:
  /// **'No counters yet. Add one in Business setup.'**
  String get noCountersYet;

  /// No description provided for @registerBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Register your business'**
  String get registerBusinessTitle;

  /// No description provided for @registerBusinessIntro.
  ///
  /// In en, this message translates to:
  /// **'Free to start. We review every business before customers can see it.'**
  String get registerBusinessIntro;

  /// No description provided for @businessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessNameLabel;

  /// No description provided for @businessTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get businessTypeLabel;

  /// No description provided for @branchNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Branch / area'**
  String get branchNameLabel;

  /// No description provided for @branchNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gulberg'**
  String get branchNameHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @tabServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get tabServices;

  /// No description provided for @tabCounters.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get tabCounters;

  /// No description provided for @tabHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get tabHours;

  /// No description provided for @tabStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get tabStaff;

  /// No description provided for @addService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addService;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editService;

  /// No description provided for @avgMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Average minutes per customer'**
  String get avgMinutesLabel;

  /// No description provided for @priceOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get priceOptionalLabel;

  /// No description provided for @maxQueueOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Max people waiting (optional)'**
  String get maxQueueOptionalLabel;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeLabel;

  /// No description provided for @inactiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(int minutes);

  /// No description provided for @noServicesYet.
  ///
  /// In en, this message translates to:
  /// **'No services yet.'**
  String get noServicesYet;

  /// No description provided for @addCounter.
  ///
  /// In en, this message translates to:
  /// **'Add counter'**
  String get addCounter;

  /// No description provided for @editCounter.
  ///
  /// In en, this message translates to:
  /// **'Edit counter'**
  String get editCounter;

  /// No description provided for @counterKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get counterKindLabel;

  /// No description provided for @counterKindDesk.
  ///
  /// In en, this message translates to:
  /// **'Desk'**
  String get counterKindDesk;

  /// No description provided for @counterKindChair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get counterKindChair;

  /// No description provided for @counterKindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get counterKindDoctor;

  /// No description provided for @counterKindRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get counterKindRoom;

  /// No description provided for @servicesServedLabel.
  ///
  /// In en, this message translates to:
  /// **'Services served here'**
  String get servicesServedLabel;

  /// No description provided for @addServiceFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a service first.'**
  String get addServiceFirst;

  /// No description provided for @dayClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get dayClosed;

  /// No description provided for @addBreak.
  ///
  /// In en, this message translates to:
  /// **'Add break'**
  String get addBreak;

  /// No description provided for @breakLabel.
  ///
  /// In en, this message translates to:
  /// **'Break {from}–{to}'**
  String breakLabel(String from, String to);

  /// No description provided for @holidaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get holidaysTitle;

  /// No description provided for @addHoliday.
  ///
  /// In en, this message translates to:
  /// **'Add holiday'**
  String get addHoliday;

  /// No description provided for @holidayReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get holidayReasonLabel;

  /// No description provided for @noHolidays.
  ///
  /// In en, this message translates to:
  /// **'No holidays'**
  String get noHolidays;

  /// No description provided for @scheduleOpenAfterClose.
  ///
  /// In en, this message translates to:
  /// **'Closing time must be after opening time.'**
  String get scheduleOpenAfterClose;

  /// No description provided for @scheduleBreakOutside.
  ///
  /// In en, this message translates to:
  /// **'Breaks must be inside opening hours.'**
  String get scheduleBreakOutside;

  /// No description provided for @scheduleBreaksOverlap.
  ///
  /// In en, this message translates to:
  /// **'Breaks overlap.'**
  String get scheduleBreaksOverlap;

  /// No description provided for @inviteStaff.
  ///
  /// In en, this message translates to:
  /// **'Invite staff'**
  String get inviteStaff;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @roleBusinessAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleBusinessAdmin;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// No description provided for @invitePending.
  ///
  /// In en, this message translates to:
  /// **'Invited · not signed up yet'**
  String get invitePending;

  /// No description provided for @inviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invited {phone}. They get access when they sign in.'**
  String inviteSent(String phone);

  /// No description provided for @closedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get closedNow;

  /// No description provided for @openToday.
  ///
  /// In en, this message translates to:
  /// **'Open today {from}–{to}'**
  String openToday(String from, String to);

  /// No description provided for @closedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get closedToday;

  /// No description provided for @holidayToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today (holiday)'**
  String get holidayToday;

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get pendingTitle;

  /// No description provided for @allBusinessesTitle.
  ///
  /// In en, this message translates to:
  /// **'All businesses'**
  String get allBusinessesTitle;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @suspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspend;

  /// No description provided for @reapprove.
  ///
  /// In en, this message translates to:
  /// **'Re-approve'**
  String get reapprove;

  /// No description provided for @statusPendingBusiness.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPendingBusiness;

  /// No description provided for @statusApprovedBusiness.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApprovedBusiness;

  /// No description provided for @statusSuspendedBusiness.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusSuspendedBusiness;

  /// No description provided for @noPending.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get noPending;

  /// No description provided for @ownerLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner {phone}'**
  String ownerLabel(String phone);

  /// No description provided for @errorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Please check the details and try again.'**
  String get errorInvalidInput;

  /// No description provided for @errorLastAdmin.
  ///
  /// In en, this message translates to:
  /// **'A business needs at least one admin.'**
  String get errorLastAdmin;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @requireCheckInLabel.
  ///
  /// In en, this message translates to:
  /// **'Require check-in'**
  String get requireCheckInLabel;

  /// No description provided for @requireCheckInHelp.
  ///
  /// In en, this message translates to:
  /// **'Customers keep their place in line but can only be called after they check in (scan the QR on the waiting-room screen, or staff check them in).'**
  String get requireCheckInHelp;

  /// No description provided for @noShowMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark as no-show if not at the counter within'**
  String get noShowMinutesLabel;

  /// No description provided for @waitingRoomScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting-room screen'**
  String get waitingRoomScreenTitle;

  /// No description provided for @waitingRoomScreenHelp.
  ///
  /// In en, this message translates to:
  /// **'Open this on a TV or tablet at the branch. It shows token numbers only, never names.'**
  String get waitingRoomScreenHelp;

  /// No description provided for @openScreen.
  ///
  /// In en, this message translates to:
  /// **'Open screen'**
  String get openScreen;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @resetLink.
  ///
  /// In en, this message translates to:
  /// **'Reset link'**
  String get resetLink;

  /// No description provided for @resetLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Old screens stop working until you open the new link on them.'**
  String get resetLinkHelp;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @scanToCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Scan to check in'**
  String get scanToCheckIn;

  /// No description provided for @checkInCodeValue.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String checkInCodeValue(String code);

  /// No description provided for @displayInvalidLink.
  ///
  /// In en, this message translates to:
  /// **'This screen link is no longer valid. Open it again from Business setup.'**
  String get displayInvalidLink;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in when you arrive'**
  String get checkInTitle;

  /// No description provided for @checkInHelp.
  ///
  /// In en, this message translates to:
  /// **'You keep your place in line, but you can only be called after you check in.'**
  String get checkInHelp;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQr;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @checkInCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code shown on the screen'**
  String get checkInCodeLabel;

  /// No description provided for @checkedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get checkedIn;

  /// No description provided for @notCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in'**
  String get notCheckedIn;

  /// No description provided for @arriveWithin.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{Please go to the counter now} =1{Please arrive within 1 minute} other{Please arrive within {minutes} minutes}}'**
  String arriveWithin(int minutes);

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan the check-in QR'**
  String get scanTitle;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera not available. Enter the code instead.'**
  String get cameraUnavailable;

  /// No description provided for @errorTooManyNoShows.
  ///
  /// In en, this message translates to:
  /// **'You missed several turns here recently, so you can\'t join remotely for now. Please ask at the counter.'**
  String get errorTooManyNoShows;

  /// No description provided for @errorInvalidCheckInCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid. Check the screen at the counter.'**
  String get errorInvalidCheckInCode;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get bookAppointment;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book an appointment'**
  String get bookTitle;

  /// No description provided for @rescheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a new time'**
  String get rescheduleTitle;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @noSlots.
  ///
  /// In en, this message translates to:
  /// **'No free times on this day.'**
  String get noSlots;

  /// No description provided for @slotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Full} =1{1 left} other{{count} left}}'**
  String slotsLeft(int count);

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Book {day} at {time}'**
  String confirmBooking(String day, String time);

  /// No description provided for @confirmReschedule.
  ///
  /// In en, this message translates to:
  /// **'Move to {day} at {time}'**
  String confirmReschedule(String day, String time);

  /// No description provided for @appointmentOn.
  ///
  /// In en, this message translates to:
  /// **'Appointment {day} at {time}'**
  String appointmentOn(String day, String time);

  /// No description provided for @appointmentHelp.
  ///
  /// In en, this message translates to:
  /// **'Arrive a few minutes early. You\'ll be called at your time.'**
  String get appointmentHelp;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @cancelAppointment.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get cancelAppointment;

  /// No description provided for @cancelAppointmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this appointment?'**
  String get cancelAppointmentConfirm;

  /// No description provided for @keepAppointment.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepAppointment;

  /// No description provided for @bookedAt.
  ///
  /// In en, this message translates to:
  /// **'Booked {time}'**
  String bookedAt(String time);

  /// No description provided for @allowAppointmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow appointments'**
  String get allowAppointmentsLabel;

  /// No description provided for @slotMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment length (minutes)'**
  String get slotMinutesLabel;

  /// No description provided for @slotCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Bookings per time slot'**
  String get slotCapacityLabel;

  /// No description provided for @errorSlotUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That time is no longer available. Please pick another.'**
  String get errorSlotUnavailable;

  /// No description provided for @errorTooEarly.
  ///
  /// In en, this message translates to:
  /// **'You can check in on the day of your appointment.'**
  String get errorTooEarly;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @range7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get range7Days;

  /// No description provided for @range30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get range30Days;

  /// No description provided for @kpiServed.
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get kpiServed;

  /// No description provided for @kpiAvgWait.
  ///
  /// In en, this message translates to:
  /// **'Average wait'**
  String get kpiAvgWait;

  /// No description provided for @kpiNoShowRate.
  ///
  /// In en, this message translates to:
  /// **'No-show rate'**
  String get kpiNoShowRate;

  /// No description provided for @kpiAvgService.
  ///
  /// In en, this message translates to:
  /// **'Average service time'**
  String get kpiAvgService;

  /// No description provided for @noValue.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get noValue;

  /// No description provided for @noDataForRange.
  ///
  /// In en, this message translates to:
  /// **'No tickets in this period.'**
  String get noDataForRange;

  /// No description provided for @arrivalsByHourTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrivals by hour'**
  String get arrivalsByHourTitle;

  /// No description provided for @busiestHour.
  ///
  /// In en, this message translates to:
  /// **'Busiest around {hour}'**
  String busiestHour(String hour);

  /// No description provided for @arrivalsTooltip.
  ///
  /// In en, this message translates to:
  /// **'{hour}: {count, plural, =1{1 arrival} other{{count} arrivals}}'**
  String arrivalsTooltip(String hour, int count);

  /// No description provided for @dailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Served and no-shows per day'**
  String get dailyTitle;

  /// No description provided for @legendServed.
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get legendServed;

  /// No description provided for @legendNoShows.
  ///
  /// In en, this message translates to:
  /// **'No-shows'**
  String get legendNoShows;

  /// No description provided for @dayTooltip.
  ///
  /// In en, this message translates to:
  /// **'{day}: {served} served, {noShows} no-shows'**
  String dayTooltip(String day, int served, int noShows);

  /// No description provided for @byServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'By service'**
  String get byServiceTitle;

  /// No description provided for @colDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get colDay;

  /// No description provided for @colService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get colService;

  /// No description provided for @colServed.
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get colServed;

  /// No description provided for @colNoShows.
  ///
  /// In en, this message translates to:
  /// **'No-shows'**
  String get colNoShows;

  /// No description provided for @colAvgWait.
  ///
  /// In en, this message translates to:
  /// **'Avg wait'**
  String get colAvgWait;

  /// No description provided for @colAvgService.
  ///
  /// In en, this message translates to:
  /// **'Avg service'**
  String get colAvgService;

  /// No description provided for @ticketMix.
  ///
  /// In en, this message translates to:
  /// **'{walkIns} walk-ins · {remote} joined online · {appointments} appointments · {cancelled} cancelled'**
  String ticketMix(int walkIns, int remote, int appointments, int cancelled);

  /// No description provided for @showTable.
  ///
  /// In en, this message translates to:
  /// **'Show as table'**
  String get showTable;

  /// No description provided for @showChart.
  ///
  /// In en, this message translates to:
  /// **'Show as chart'**
  String get showChart;

  /// No description provided for @setTriage.
  ///
  /// In en, this message translates to:
  /// **'Set triage level'**
  String get setTriage;

  /// No description provided for @triage1.
  ///
  /// In en, this message translates to:
  /// **'1 · Resuscitation'**
  String get triage1;

  /// No description provided for @triage2.
  ///
  /// In en, this message translates to:
  /// **'2 · Emergent'**
  String get triage2;

  /// No description provided for @triage3.
  ///
  /// In en, this message translates to:
  /// **'3 · Urgent'**
  String get triage3;

  /// No description provided for @triage4.
  ///
  /// In en, this message translates to:
  /// **'4 · Less urgent'**
  String get triage4;

  /// No description provided for @triage5.
  ///
  /// In en, this message translates to:
  /// **'5 · Non-urgent'**
  String get triage5;

  /// No description provided for @triageChip.
  ///
  /// In en, this message translates to:
  /// **'T{level}'**
  String triageChip(int level);

  /// No description provided for @urgentFlagged.
  ///
  /// In en, this message translates to:
  /// **'Patient flagged urgent'**
  String get urgentFlagged;

  /// No description provided for @flagUrgent.
  ///
  /// In en, this message translates to:
  /// **'I need urgent attention'**
  String get flagUrgent;

  /// No description provided for @flagUrgentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Alert staff that you need urgent attention? Staff decide the order based on medical need.'**
  String get flagUrgentConfirm;

  /// No description provided for @alertStaff.
  ///
  /// In en, this message translates to:
  /// **'Alert staff'**
  String get alertStaff;

  /// No description provided for @urgentFlagSent.
  ///
  /// In en, this message translates to:
  /// **'Staff have been alerted.'**
  String get urgentFlagSent;

  /// No description provided for @bedBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get bedBoardTitle;

  /// No description provided for @bedAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get bedAvailable;

  /// No description provided for @bedReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get bedReserved;

  /// No description provided for @bedOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get bedOccupied;

  /// No description provided for @bedCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get bedCleaning;

  /// No description provided for @bedMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Out of service'**
  String get bedMaintenance;

  /// No description provided for @wardOccupancy.
  ///
  /// In en, this message translates to:
  /// **'{occupied}/{total} occupied'**
  String wardOccupancy(int occupied, int total);

  /// No description provided for @bedsSummary.
  ///
  /// In en, this message translates to:
  /// **'{available} available · {occupied} occupied · {cleaning} cleaning'**
  String bedsSummary(int available, int occupied, int cleaning);

  /// No description provided for @assignPatient.
  ///
  /// In en, this message translates to:
  /// **'Assign patient'**
  String get assignPatient;

  /// No description provided for @noCandidates.
  ///
  /// In en, this message translates to:
  /// **'No patients today without a bed.'**
  String get noCandidates;

  /// No description provided for @transferPatient.
  ///
  /// In en, this message translates to:
  /// **'Move to another bed'**
  String get transferPatient;

  /// No description provided for @chooseBed.
  ///
  /// In en, this message translates to:
  /// **'Choose a bed'**
  String get chooseBed;

  /// No description provided for @noFreeBeds.
  ///
  /// In en, this message translates to:
  /// **'No free beds.'**
  String get noFreeBeds;

  /// No description provided for @discharge.
  ///
  /// In en, this message translates to:
  /// **'Discharge'**
  String get discharge;

  /// No description provided for @dischargeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discharge {name} from {bed}? The bed will go to cleaning.'**
  String dischargeConfirm(String name, String bed);

  /// No description provided for @markCleaned.
  ///
  /// In en, this message translates to:
  /// **'Mark cleaned'**
  String get markCleaned;

  /// No description provided for @startMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Take out of service'**
  String get startMaintenance;

  /// No description provided for @endMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Back in service'**
  String get endMaintenance;

  /// No description provided for @sinceTime.
  ///
  /// In en, this message translates to:
  /// **'since {time}'**
  String sinceTime(String time);

  /// No description provided for @viewOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view beds. Ask an admin for bed access to make changes.'**
  String get viewOnly;

  /// No description provided for @wardTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get wardTypeGeneral;

  /// No description provided for @wardTypeIcu.
  ///
  /// In en, this message translates to:
  /// **'ICU'**
  String get wardTypeIcu;

  /// No description provided for @wardTypeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get wardTypeEmergency;

  /// No description provided for @wardTypeMaternity.
  ///
  /// In en, this message translates to:
  /// **'Maternity'**
  String get wardTypeMaternity;

  /// No description provided for @wardTypePediatric.
  ///
  /// In en, this message translates to:
  /// **'Pediatric'**
  String get wardTypePediatric;

  /// No description provided for @wardTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get wardTypeOther;

  /// No description provided for @tabWards.
  ///
  /// In en, this message translates to:
  /// **'Wards'**
  String get tabWards;

  /// No description provided for @addWard.
  ///
  /// In en, this message translates to:
  /// **'Add ward'**
  String get addWard;

  /// No description provided for @wardNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Ward name'**
  String get wardNameLabel;

  /// No description provided for @bedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of beds'**
  String get bedCountLabel;

  /// No description provided for @bedPrefixLabel.
  ///
  /// In en, this message translates to:
  /// **'Bed label prefix'**
  String get bedPrefixLabel;

  /// No description provided for @addBed.
  ///
  /// In en, this message translates to:
  /// **'Add bed'**
  String get addBed;

  /// No description provided for @bedLabel.
  ///
  /// In en, this message translates to:
  /// **'Bed label'**
  String get bedLabel;

  /// No description provided for @noWardsYet.
  ///
  /// In en, this message translates to:
  /// **'No wards yet.'**
  String get noWardsYet;

  /// No description provided for @bedsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bed} other{{count} beds}}'**
  String bedsCount(int count);

  /// No description provided for @canManageBedsLabel.
  ///
  /// In en, this message translates to:
  /// **'Can manage beds'**
  String get canManageBedsLabel;

  /// No description provided for @errorBedTaken.
  ///
  /// In en, this message translates to:
  /// **'That bed was just taken. The board has been refreshed.'**
  String get errorBedTaken;

  /// No description provided for @waitlistTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Waitlist} other{Waitlist ({count})}}'**
  String waitlistTitle(int count);

  /// No description provided for @addToWaitlist.
  ///
  /// In en, this message translates to:
  /// **'Add to waitlist'**
  String get addToWaitlist;

  /// No description provided for @waitlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one waiting for a bed.'**
  String get waitlistEmpty;

  /// No description provided for @offeredBed.
  ///
  /// In en, this message translates to:
  /// **'Bed {bed} held'**
  String offeredBed(String bed);

  /// No description provided for @addedAtTime.
  ///
  /// In en, this message translates to:
  /// **'added {time}'**
  String addedAtTime(String time);

  /// No description provided for @reserveForPatient.
  ///
  /// In en, this message translates to:
  /// **'Hold for a patient'**
  String get reserveForPatient;

  /// No description provided for @reservedFor.
  ///
  /// In en, this message translates to:
  /// **'Held for {name}'**
  String reservedFor(String name);

  /// No description provided for @admitPatient.
  ///
  /// In en, this message translates to:
  /// **'Admit {name}'**
  String admitPatient(String name);

  /// No description provided for @cancelReservation.
  ///
  /// In en, this message translates to:
  /// **'Release hold'**
  String get cancelReservation;

  /// No description provided for @cancelReservationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Release this bed? A waitlisted patient is taken off the waitlist and the bed goes to the next patient.'**
  String get cancelReservationConfirm;

  /// No description provided for @bedsSection.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get bedsSection;

  /// No description provided for @kpiOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Bed occupancy'**
  String get kpiOccupancy;

  /// No description provided for @kpiAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Admissions'**
  String get kpiAdmissions;

  /// No description provided for @kpiAvgStay.
  ///
  /// In en, this message translates to:
  /// **'Average stay'**
  String get kpiAvgStay;

  /// No description provided for @kpiOccupiedNow.
  ///
  /// In en, this message translates to:
  /// **'Occupied now'**
  String get kpiOccupiedNow;

  /// No description provided for @occupiedNowValue.
  ///
  /// In en, this message translates to:
  /// **'{occupied}/{total}'**
  String occupiedNowValue(int occupied, int total);

  /// No description provided for @hoursValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursValue(String hours);

  /// No description provided for @guestJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join the queue'**
  String get guestJoinTitle;

  /// No description provided for @guestJoinIntro.
  ///
  /// In en, this message translates to:
  /// **'No app needed. You\'ll get a live ticket page you can keep open.'**
  String get guestJoinIntro;

  /// No description provided for @yourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourNameLabel;

  /// No description provided for @phoneForUpdatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional, for updates)'**
  String get phoneForUpdatesLabel;

  /// No description provided for @guestTicketHint.
  ///
  /// In en, this message translates to:
  /// **'Keep this page open or save the link. It shows your live place in line.'**
  String get guestTicketHint;

  /// No description provided for @copyTicketLink.
  ///
  /// In en, this message translates to:
  /// **'Copy ticket link'**
  String get copyTicketLink;

  /// No description provided for @signInToBook.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book'**
  String get signInToBook;

  /// No description provided for @signInForHistory.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in'**
  String get signInForHistory;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or isn\'t open yet.'**
  String get pageNotFound;

  /// No description provided for @ticketLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This ticket link is not valid.'**
  String get ticketLinkInvalid;

  /// No description provided for @publicPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Public page'**
  String get publicPageTitle;

  /// No description provided for @publicPageHelp.
  ///
  /// In en, this message translates to:
  /// **'Share this link or print the QR. Customers can join from any phone browser, no app needed.'**
  String get publicPageHelp;

  /// No description provided for @slugLabel.
  ///
  /// In en, this message translates to:
  /// **'Link name'**
  String get slugLabel;

  /// No description provided for @slugHelp.
  ///
  /// In en, this message translates to:
  /// **'Lowercase letters, numbers and dashes.'**
  String get slugHelp;

  /// No description provided for @listedInSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Show in search'**
  String get listedInSearchLabel;

  /// No description provided for @listedInSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'When off, only people with your link or QR can find you.'**
  String get listedInSearchHelp;

  /// No description provided for @scanToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan to join the queue'**
  String get scanToJoin;

  /// No description provided for @openPublicPage.
  ///
  /// In en, this message translates to:
  /// **'Open page'**
  String get openPublicPage;

  /// No description provided for @webBadge.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get webBadge;

  /// No description provided for @errorSlugTaken.
  ///
  /// In en, this message translates to:
  /// **'That link name is already taken.'**
  String get errorSlugTaken;

  /// No description provided for @chooseStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Who would you like?'**
  String get chooseStaffTitle;

  /// No description provided for @anyoneAvailable.
  ///
  /// In en, this message translates to:
  /// **'Anyone available'**
  String get anyoneAvailable;

  /// No description provided for @anyoneAvailableHelp.
  ///
  /// In en, this message translates to:
  /// **'Usually the shortest wait'**
  String get anyoneAvailableHelp;

  /// No description provided for @withStaff.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String withStaff(String name);

  /// No description provided for @forStaff.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String forStaff(String name);

  /// No description provided for @callToMyCounter.
  ///
  /// In en, this message translates to:
  /// **'Call to my counter'**
  String get callToMyCounter;

  /// No description provided for @customerChoosesStaffLabel.
  ///
  /// In en, this message translates to:
  /// **'Customers can choose who serves them'**
  String get customerChoosesStaffLabel;

  /// No description provided for @customerChoosesStaffHelp.
  ///
  /// In en, this message translates to:
  /// **'They see each person\'s wait and can ask for someone specific.'**
  String get customerChoosesStaffHelp;

  /// No description provided for @assignmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign the next customer'**
  String get assignmentLabel;

  /// No description provided for @assignmentManual.
  ///
  /// In en, this message translates to:
  /// **'Manually'**
  String get assignmentManual;

  /// No description provided for @assignmentAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatically'**
  String get assignmentAuto;

  /// No description provided for @assignmentHelp.
  ///
  /// In en, this message translates to:
  /// **'Automatically: as soon as a counter is free, the next customer is called to it.'**
  String get assignmentHelp;

  /// No description provided for @autoAssignOn.
  ///
  /// In en, this message translates to:
  /// **'Automatic assignment is on: the next customer is called as soon as you\'re free.'**
  String get autoAssignOn;

  /// No description provided for @staffClosed.
  ///
  /// In en, this message translates to:
  /// **'Not working now'**
  String get staffClosed;

  /// No description provided for @anyoneOption.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get anyoneOption;

  /// No description provided for @errorWrongCounter.
  ///
  /// In en, this message translates to:
  /// **'This customer is waiting for someone else.'**
  String get errorWrongCounter;

  /// No description provided for @errorNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'This customer hasn\'t checked in yet.'**
  String get errorNotCheckedIn;

  /// No description provided for @staffMemberLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff member'**
  String get staffMemberLabel;

  /// No description provided for @etaSection.
  ///
  /// In en, this message translates to:
  /// **'Wait estimates'**
  String get etaSection;

  /// No description provided for @kpiEtaOnTarget.
  ///
  /// In en, this message translates to:
  /// **'Within the range we showed'**
  String get kpiEtaOnTarget;

  /// No description provided for @kpiEtaError.
  ///
  /// In en, this message translates to:
  /// **'Average estimate error'**
  String get kpiEtaError;

  /// No description provided for @etaSamples.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Based on 1 customer} other{Based on {count} customers}}'**
  String etaSamples(int count);

  /// No description provided for @sortShortestWait.
  ///
  /// In en, this message translates to:
  /// **'Shortest wait first'**
  String get sortShortestWait;

  /// No description provided for @closedShort.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedShort;

  /// No description provided for @kpiRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get kpiRevenue;

  /// No description provided for @kpiLeftWithoutService.
  ///
  /// In en, this message translates to:
  /// **'Left without service'**
  String get kpiLeftWithoutService;

  /// No description provided for @leftAfterWaiting.
  ///
  /// In en, this message translates to:
  /// **'People who left had waited {minutes} min on average'**
  String leftAfterWaiting(int minutes);

  /// No description provided for @staffSection.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get staffSection;

  /// No description provided for @colStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get colStaff;

  /// No description provided for @colRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get colRevenue;

  /// No description provided for @colSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get colSpeed;

  /// No description provided for @speedFaster.
  ///
  /// In en, this message translates to:
  /// **'{pct} faster'**
  String speedFaster(String pct);

  /// No description provided for @speedSlower.
  ///
  /// In en, this message translates to:
  /// **'{pct} slower'**
  String speedSlower(String pct);

  /// No description provided for @speedAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get speedAverage;

  /// No description provided for @skipTheLine.
  ///
  /// In en, this message translates to:
  /// **'Skip the line.'**
  String get skipTheLine;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Join queues and book from your phone.'**
  String get loginTagline;

  /// No description provided for @liveQueuing.
  ///
  /// In en, this message translates to:
  /// **'Live virtual queuing'**
  String get liveQueuing;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumberLabel;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @authenticationLabel.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get authenticationLabel;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get enterCodeTitle;

  /// No description provided for @sentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {phone}'**
  String sentTo(String phone);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & continue'**
  String get verifyContinue;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {time}'**
  String resendIn(String time);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @otpSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Secured with a one-time SMS code'**
  String get otpSecureNote;

  /// No description provided for @otpSecureDetail.
  ///
  /// In en, this message translates to:
  /// **'We never share your number with businesses.'**
  String get otpSecureDetail;

  /// No description provided for @hiName.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String hiName(String name);

  /// No description provided for @hiThere.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get hiThere;

  /// No description provided for @searchPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'Search barbers, clinics, banks…'**
  String get searchPlacesHint;

  /// No description provided for @placesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String placesCount(int count);

  /// No description provided for @activeInQueue.
  ///
  /// In en, this message translates to:
  /// **'Active in queue'**
  String get activeInQueue;

  /// No description provided for @estShort.
  ///
  /// In en, this message translates to:
  /// **'Est. {estimate}'**
  String estShort(String estimate);

  /// No description provided for @yourTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Your token'**
  String get yourTokenLabel;

  /// No description provided for @stepJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get stepJoined;

  /// No description provided for @stepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get stepWaiting;

  /// No description provided for @stepTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get stepTurn;

  /// No description provided for @stepInService.
  ///
  /// In en, this message translates to:
  /// **'In service'**
  String get stepInService;

  /// No description provided for @viewLiveTicket.
  ///
  /// In en, this message translates to:
  /// **'View live ticket'**
  String get viewLiveTicket;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore & join queues'**
  String get exploreTitle;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @availableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNow;

  /// No description provided for @waitInline.
  ///
  /// In en, this message translates to:
  /// **'{estimate} wait'**
  String waitInline(String estimate);

  /// No description provided for @selectedService.
  ///
  /// In en, this message translates to:
  /// **'Selected service'**
  String get selectedService;

  /// No description provided for @chooseServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a service'**
  String get chooseServiceTitle;

  /// No description provided for @selectWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose who serves you'**
  String get selectWhoTitle;

  /// No description provided for @liveStatus.
  ///
  /// In en, this message translates to:
  /// **'Live status'**
  String get liveStatus;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @faster.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get faster;

  /// No description provided for @away.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get away;

  /// No description provided for @shortestWaitTime.
  ///
  /// In en, this message translates to:
  /// **'Shortest wait time'**
  String get shortestWaitTime;

  /// No description provided for @joinFree.
  ///
  /// In en, this message translates to:
  /// **'Join queue · Free'**
  String get joinFree;

  /// No description provided for @freeCancelNote.
  ///
  /// In en, this message translates to:
  /// **'Instant digital token · Free cancellation anytime'**
  String get freeCancelNote;

  /// No description provided for @aheadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ahead'**
  String aheadCount(int count);

  /// No description provided for @qrCheckInAvailable.
  ///
  /// In en, this message translates to:
  /// **'Digital QR check-in'**
  String get qrCheckInAvailable;

  /// No description provided for @businessTag.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get businessTag;

  /// No description provided for @locationBranch.
  ///
  /// In en, this message translates to:
  /// **'Location & branch'**
  String get locationBranch;

  /// No description provided for @tabConsole.
  ///
  /// In en, this message translates to:
  /// **'Console'**
  String get tabConsole;

  /// No description provided for @tabTriageBeds.
  ///
  /// In en, this message translates to:
  /// **'Triage / Beds'**
  String get tabTriageBeds;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @tabSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get tabSetup;

  /// No description provided for @activeWorkstation.
  ///
  /// In en, this message translates to:
  /// **'Active workstation'**
  String get activeWorkstation;

  /// No description provided for @staffName.
  ///
  /// In en, this message translates to:
  /// **'Staff: {name}'**
  String staffName(String name);

  /// No description provided for @nowServingAt.
  ///
  /// In en, this message translates to:
  /// **'Now serving · {counter}'**
  String nowServingAt(String counter);

  /// No description provided for @elapsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get elapsedLabel;

  /// No description provided for @estDurationProgress.
  ///
  /// In en, this message translates to:
  /// **'Est. duration {minutes} min · {pct}% done'**
  String estDurationProgress(int minutes, int pct);

  /// No description provided for @calledAgo.
  ///
  /// In en, this message translates to:
  /// **'Called {time} ago'**
  String calledAgo(String time);

  /// No description provided for @startService.
  ///
  /// In en, this message translates to:
  /// **'Start service'**
  String get startService;

  /// No description provided for @completeAndNext.
  ///
  /// In en, this message translates to:
  /// **'Complete & call next'**
  String get completeAndNext;

  /// No description provided for @readyForNext.
  ///
  /// In en, this message translates to:
  /// **'Ready for the next customer'**
  String get readyForNext;

  /// No description provided for @servedToday.
  ///
  /// In en, this message translates to:
  /// **'Served today'**
  String get servedToday;

  /// No description provided for @revenueToday.
  ///
  /// In en, this message translates to:
  /// **'Revenue today'**
  String get revenueToday;

  /// No description provided for @waitingListHeader.
  ///
  /// In en, this message translates to:
  /// **'Waiting list'**
  String get waitingListHeader;

  /// No description provided for @addShort.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addShort;

  /// No description provided for @onlineJoin.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineJoin;

  /// No description provided for @waitedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Waited {minutes}m'**
  String waitedMinutes(int minutes);

  /// No description provided for @quickWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Quick walk-in'**
  String get quickWalkIn;

  /// No description provided for @customerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerNameHint;

  /// No description provided for @performanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Performance overview'**
  String get performanceOverview;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get customRange;

  /// No description provided for @walkOutInsight.
  ///
  /// In en, this message translates to:
  /// **'People who left had waited {minutes} min on average. Most walk-outs happen around {hour}.'**
  String walkOutInsight(int minutes, String hour);

  /// No description provided for @walkOutInsightTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue drop-off'**
  String get walkOutInsightTitle;

  /// No description provided for @outcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Outcomes'**
  String get outcomeTitle;

  /// No description provided for @outcomeServed.
  ///
  /// In en, this message translates to:
  /// **'Completed & served'**
  String get outcomeServed;

  /// No description provided for @outcomeLeft.
  ///
  /// In en, this message translates to:
  /// **'Left without service'**
  String get outcomeLeft;

  /// No description provided for @outcomeNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-shows'**
  String get outcomeNoShow;

  /// No description provided for @outcomeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {count}'**
  String outcomeTotal(int count);

  /// No description provided for @peakAt.
  ///
  /// In en, this message translates to:
  /// **'Peak: {hour} ({count})'**
  String peakAt(String hour, int count);

  /// No description provided for @queueFlowRules.
  ///
  /// In en, this message translates to:
  /// **'Queue flow rules'**
  String get queueFlowRules;

  /// No description provided for @queueFlowRulesHelp.
  ///
  /// In en, this message translates to:
  /// **'Check-in, who serves whom, and no-shows.'**
  String get queueFlowRulesHelp;

  /// No description provided for @publicBookingPage.
  ///
  /// In en, this message translates to:
  /// **'Public booking page'**
  String get publicBookingPage;

  /// No description provided for @publicBookingPageHelp.
  ///
  /// In en, this message translates to:
  /// **'Customers join or book from any phone, no app needed.'**
  String get publicBookingPageHelp;

  /// No description provided for @tvDisplayHelp.
  ///
  /// In en, this message translates to:
  /// **'Live token board for a TV or tablet in the waiting area.'**
  String get tvDisplayHelp;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedChanges;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChanges;

  /// No description provided for @saveApply.
  ///
  /// In en, this message translates to:
  /// **'Save & apply'**
  String get saveApply;

  /// No description provided for @bedsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get bedsReady;

  /// No description provided for @bedsInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get bedsInUse;

  /// No description provided for @bedsCleaningShort.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get bedsCleaningShort;

  /// No description provided for @bedsHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get bedsHeld;

  /// No description provided for @bedsOutOfService.
  ///
  /// In en, this message translates to:
  /// **'Out of service'**
  String get bedsOutOfService;

  /// No description provided for @triageQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Triage queue'**
  String get triageQueueTitle;

  /// No description provided for @selectedPatient.
  ///
  /// In en, this message translates to:
  /// **'Selected patient'**
  String get selectedPatient;

  /// No description provided for @assignBed.
  ///
  /// In en, this message translates to:
  /// **'Assign bed'**
  String get assignBed;

  /// No description provided for @reTriage.
  ///
  /// In en, this message translates to:
  /// **'Re-triage'**
  String get reTriage;

  /// No description provided for @tapToAssign.
  ///
  /// In en, this message translates to:
  /// **'Tap to assign'**
  String get tapToAssign;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Pos #{n}'**
  String position(int n);

  /// No description provided for @noPatientsWaiting.
  ///
  /// In en, this message translates to:
  /// **'No patients waiting.'**
  String get noPatientsWaiting;

  /// No description provided for @selectPatientHint.
  ///
  /// In en, this message translates to:
  /// **'Select a patient to assign a bed or re-triage.'**
  String get selectPatientHint;

  /// No description provided for @webTicketActive.
  ///
  /// In en, this message translates to:
  /// **'Web ticket active · keep this page open'**
  String get webTicketActive;

  /// No description provided for @saveLink.
  ///
  /// In en, this message translates to:
  /// **'Save link'**
  String get saveLink;

  /// No description provided for @yourTokenNumber.
  ///
  /// In en, this message translates to:
  /// **'Your token number'**
  String get yourTokenNumber;

  /// No description provided for @estWaitShort.
  ///
  /// In en, this message translates to:
  /// **'Est. wait'**
  String get estWaitShort;

  /// No description provided for @serviceShort.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceShort;

  /// No description provided for @anyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Any available'**
  String get anyAvailable;

  /// No description provided for @webWalkInPass.
  ///
  /// In en, this message translates to:
  /// **'Web walk-in pass'**
  String get webWalkInPass;

  /// No description provided for @joinNoApp.
  ///
  /// In en, this message translates to:
  /// **'Join the queue — no app needed'**
  String get joinNoApp;

  /// No description provided for @getWebTicket.
  ///
  /// In en, this message translates to:
  /// **'Get live web ticket'**
  String get getWebTicket;

  /// No description provided for @noPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'No password or app needed · bookmark this page'**
  String get noPasswordNote;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Names are never shown on this screen.'**
  String get privacyNote;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// No description provided for @liveWaiting.
  ///
  /// In en, this message translates to:
  /// **'Live · {count} waiting'**
  String liveWaiting(int count);

  /// No description provided for @customerMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer messages'**
  String get customerMessagesTitle;

  /// No description provided for @customerMessagesHelp.
  ///
  /// In en, this message translates to:
  /// **'App users get free notifications. Walk-ins and web guests who give a phone number get WhatsApp or SMS (charged per message).'**
  String get customerMessagesHelp;

  /// No description provided for @notifyChannelLabel.
  ///
  /// In en, this message translates to:
  /// **'Message customers without the app by'**
  String get notifyChannelLabel;

  /// No description provided for @notifyOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notifyOff;

  /// No description provided for @notifyWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get notifyWhatsapp;

  /// No description provided for @notifySms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get notifySms;

  /// No description provided for @notifyPush.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get notifyPush;

  /// No description provided for @nearTurnLabel.
  ///
  /// In en, this message translates to:
  /// **'Send “almost your turn” when this many people are ahead'**
  String get nearTurnLabel;

  /// No description provided for @messagesTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages today'**
  String get messagesTodayTitle;

  /// No description provided for @messagesTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages sent today.'**
  String get messagesTodayEmpty;

  /// No description provided for @messagesSentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sent'**
  String messagesSentCount(int count);

  /// No description provided for @msgConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get msgConfirmed;

  /// No description provided for @msgNearTurn.
  ///
  /// In en, this message translates to:
  /// **'Almost your turn'**
  String get msgNearTurn;

  /// No description provided for @msgYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get msgYourTurn;

  /// No description provided for @msgAhead.
  ///
  /// In en, this message translates to:
  /// **'{count} ahead'**
  String msgAhead(int count);

  /// No description provided for @msgDelayed.
  ///
  /// In en, this message translates to:
  /// **'Running late'**
  String get msgDelayed;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearest;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to sort by distance.'**
  String get locationUnavailable;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get dateAndTime;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @payAtVenue.
  ///
  /// In en, this message translates to:
  /// **'{price} · Pay at venue'**
  String payAtVenue(String price);

  /// No description provided for @bookingNotifyNote.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you when your turn is near. Cancel or reschedule any time from your ticket.'**
  String get bookingNotifyNote;

  /// No description provided for @noPinYet.
  ///
  /// In en, this message translates to:
  /// **'No map pin yet'**
  String get noPinYet;

  /// No description provided for @pinnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned on the map'**
  String get pinnedLabel;

  /// No description provided for @pinHelp.
  ///
  /// In en, this message translates to:
  /// **'Stand at the venue and use your location, so customers can find you with “Nearest”.'**
  String get pinHelp;

  /// No description provided for @clearPin.
  ///
  /// In en, this message translates to:
  /// **'Remove pin'**
  String get clearPin;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @locationUnavailablePin.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Turn on location and try again.'**
  String get locationUnavailablePin;

  /// No description provided for @stepInfo.
  ///
  /// In en, this message translates to:
  /// **'Business info'**
  String get stepInfo;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location & hours'**
  String get stepLocation;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @businessIdentity.
  ///
  /// In en, this message translates to:
  /// **'Business identity'**
  String get businessIdentity;

  /// No description provided for @venueLocation.
  ///
  /// In en, this message translates to:
  /// **'Venue location'**
  String get venueLocation;

  /// No description provided for @operatingHours.
  ///
  /// In en, this message translates to:
  /// **'Operating hours'**
  String get operatingHours;

  /// No description provided for @defaultHoursNote.
  ///
  /// In en, this message translates to:
  /// **'You start with Mon–Sat, 9:00 AM – 9:00 PM. Change hours, breaks (e.g. Jummah) and holidays in Setup → Hours.'**
  String get defaultHoursNote;

  /// No description provided for @readyToSubmit.
  ///
  /// In en, this message translates to:
  /// **'Ready to submit'**
  String get readyToSubmit;

  /// No description provided for @afterSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get afterSubmitTitle;

  /// No description provided for @afterSubmitNote.
  ///
  /// In en, this message translates to:
  /// **'While we review, add your services, counters and staff in Setup. Customers see you once you\'re approved.'**
  String get afterSubmitNote;

  /// No description provided for @businessSetupLabel.
  ///
  /// In en, this message translates to:
  /// **'Business setup'**
  String get businessSetupLabel;

  /// No description provided for @continueTo.
  ///
  /// In en, this message translates to:
  /// **'Continue to {name}'**
  String continueTo(String name);

  /// No description provided for @submitForApproval.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get submitForApproval;

  /// No description provided for @venueLocationHelp.
  ///
  /// In en, this message translates to:
  /// **'Customers use it for directions and “Nearest”.'**
  String get venueLocationHelp;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @overviewHelp.
  ///
  /// In en, this message translates to:
  /// **'Live counts across every business. No customer details.'**
  String get overviewHelp;

  /// No description provided for @pendingHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the business is real before customers can find it.'**
  String get pendingHelp;

  /// No description provided for @activeBusinesses.
  ///
  /// In en, this message translates to:
  /// **'Active businesses'**
  String get activeBusinesses;

  /// No description provided for @waitingNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting now'**
  String get waitingNowLabel;

  /// No description provided for @servedTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Served today'**
  String get servedTodayLabel;

  /// No description provided for @messagesNotSentYet.
  ///
  /// In en, this message translates to:
  /// **'Counted from the outbox; real sending starts once a provider is chosen.'**
  String get messagesNotSentYet;

  /// No description provided for @businessTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Business types'**
  String get businessTypesTitle;

  /// No description provided for @liveVenuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Live venues'**
  String get liveVenuesTitle;

  /// No description provided for @liveVenuesHelp.
  ///
  /// In en, this message translates to:
  /// **'Counters, waiting and today\'s average wait per branch, busiest first.'**
  String get liveVenuesHelp;

  /// No description provided for @venueColumn.
  ///
  /// In en, this message translates to:
  /// **'Venue & branch'**
  String get venueColumn;

  /// No description provided for @countersOpenColumn.
  ///
  /// In en, this message translates to:
  /// **'Counters open'**
  String get countersOpenColumn;

  /// No description provided for @avgWaitTodayColumn.
  ///
  /// In en, this message translates to:
  /// **'Avg wait today'**
  String get avgWaitTodayColumn;

  /// No description provided for @statusColumn.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusColumn;

  /// No description provided for @busyLabel.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get busyLabel;

  /// No description provided for @liveLabel.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveLabel;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navLiveTicket.
  ///
  /// In en, this message translates to:
  /// **'Live ticket'**
  String get navLiveTicket;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @noActiveTicket.
  ///
  /// In en, this message translates to:
  /// **'You\'re not in any line right now.'**
  String get noActiveTicket;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & history'**
  String get profileTitle;

  /// No description provided for @phoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get phoneVerified;

  /// No description provided for @visitsTotal.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visitsTotal;

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'In line now'**
  String get activeNow;

  /// No description provided for @avgWaitLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg wait'**
  String get avgWaitLabel;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsHelp.
  ///
  /// In en, this message translates to:
  /// **'Sent to this app for every visit. Turn them off in your phone\'s settings.'**
  String get notificationsHelp;

  /// No description provided for @recentVisitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent visits'**
  String get recentVisitsTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @noVisitsYet.
  ///
  /// In en, this message translates to:
  /// **'No visits yet.'**
  String get noVisitsYet;

  /// No description provided for @bookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get bookAgain;

  /// No description provided for @savedPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlacesTitle;

  /// No description provided for @savedPlacesRow.
  ///
  /// In en, this message translates to:
  /// **'Saved places ({count})'**
  String savedPlacesRow(int count);

  /// No description provided for @searchSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Search saved places…'**
  String get searchSavedHint;

  /// No description provided for @noSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet.'**
  String get noSavedPlaces;

  /// No description provided for @savedPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on any place to keep it here.'**
  String get savedPlacesHint;

  /// No description provided for @savePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savePlace;

  /// No description provided for @unsavePlace.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsavePlace;

  /// No description provided for @placeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get placeSaved;

  /// No description provided for @placeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get placeRemoved;

  /// Today's hours when the branch never closes.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get openAllDay;

  /// No description provided for @openClosesAt.
  ///
  /// In en, this message translates to:
  /// **'Open · closes {time}'**
  String openClosesAt(String time);

  /// No description provided for @onBreak.
  ///
  /// In en, this message translates to:
  /// **'On break'**
  String get onBreak;

  /// No description provided for @onBreakBackAt.
  ///
  /// In en, this message translates to:
  /// **'On break · back at {time}'**
  String onBreakBackAt(String time);

  /// No description provided for @closedOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Closed · opens {when}'**
  String closedOpensAt(String when);

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @openBreakAt.
  ///
  /// In en, this message translates to:
  /// **'Open · break at {time}'**
  String openBreakAt(String time);

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpSupport;

  /// No description provided for @searchHelpHint.
  ///
  /// In en, this message translates to:
  /// **'Search questions…'**
  String get searchHelpHint;

  /// No description provided for @reportCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem with a visit?'**
  String get reportCardTitle;

  /// No description provided for @reportCardBody.
  ///
  /// In en, this message translates to:
  /// **'Tell the business if the wait time was wrong or your turn was missed. They see your token number and what you write.'**
  String get reportCardBody;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report a queue issue'**
  String get reportIssue;

  /// No description provided for @reportIssueHint.
  ///
  /// In en, this message translates to:
  /// **'For wrong wait times or missed turns'**
  String get reportIssueHint;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqTitle;

  /// No description provided for @noHelpResults.
  ///
  /// In en, this message translates to:
  /// **'No questions match your search.'**
  String get noHelpResults;

  /// No description provided for @faqTurnQ.
  ///
  /// In en, this message translates to:
  /// **'How do I know when it\'s my turn?'**
  String get faqTurnQ;

  /// No description provided for @faqTurnA.
  ///
  /// In en, this message translates to:
  /// **'Your ticket shows your place in line and the estimated wait, live. The app also sends a message when only a few people are ahead of you and again when you are called.'**
  String get faqTurnA;

  /// No description provided for @faqMissedQ.
  ///
  /// In en, this message translates to:
  /// **'What happens if I miss my call?'**
  String get faqMissedQ;

  /// No description provided for @faqMissedA.
  ///
  /// In en, this message translates to:
  /// **'Staff can call you again for a short while. If you still don\'t come, your ticket is marked as missed and you need to join again.'**
  String get faqMissedA;

  /// No description provided for @faqCancelQ.
  ///
  /// In en, this message translates to:
  /// **'Can I cancel or reschedule an appointment?'**
  String get faqCancelQ;

  /// No description provided for @faqCancelA.
  ///
  /// In en, this message translates to:
  /// **'Yes. Open your ticket and tap Reschedule or Cancel. In a walk-in line, tap Leave queue so the people behind you move up.'**
  String get faqCancelA;

  /// No description provided for @faqWaitQ.
  ///
  /// In en, this message translates to:
  /// **'How is my wait time worked out?'**
  String get faqWaitQ;

  /// No description provided for @faqWaitA.
  ///
  /// In en, this message translates to:
  /// **'From the people ahead of you, the counters that are open and how long each service usually takes. It updates as the line moves. It is an estimate, not a promise.'**
  String get faqWaitA;

  /// No description provided for @faqNoAppQ.
  ///
  /// In en, this message translates to:
  /// **'Do I need the app?'**
  String get faqNoAppQ;

  /// No description provided for @faqNoAppA.
  ///
  /// In en, this message translates to:
  /// **'No. Scan the business\'s QR code or open its link to join in your browser, and keep the ticket link. Some businesses also send WhatsApp or SMS updates.'**
  String get faqNoAppA;

  /// No description provided for @faqEmergencyQ.
  ///
  /// In en, this message translates to:
  /// **'Can I use this in an emergency?'**
  String get faqEmergencyQ;

  /// No description provided for @faqEmergencyA.
  ///
  /// In en, this message translates to:
  /// **'No. This app is not an emergency service. In an emergency, call 1122 or go straight to the hospital\'s emergency department.'**
  String get faqEmergencyA;

  /// No description provided for @reportWhichVisit.
  ///
  /// In en, this message translates to:
  /// **'Which visit?'**
  String get reportWhichVisit;

  /// No description provided for @reportWhatWrong.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get reportWhatWrong;

  /// No description provided for @issueWrongWait.
  ///
  /// In en, this message translates to:
  /// **'Wait time was wrong'**
  String get issueWrongWait;

  /// No description provided for @issueMissedTurn.
  ///
  /// In en, this message translates to:
  /// **'My turn was missed'**
  String get issueMissedTurn;

  /// No description provided for @issueOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get issueOther;

  /// No description provided for @issueNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get issueNoteLabel;

  /// No description provided for @issueNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Please don\'t include medical details.'**
  String get issueNoteHint;

  /// No description provided for @sendReport.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get sendReport;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent to the business'**
  String get reportSent;

  /// No description provided for @noRecentVisits.
  ///
  /// In en, this message translates to:
  /// **'You have no visits from the last 7 days to report.'**
  String get noRecentVisits;

  /// No description provided for @errorAlreadyReported.
  ///
  /// In en, this message translates to:
  /// **'You already reported this visit.'**
  String get errorAlreadyReported;

  /// No description provided for @customerReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer reports'**
  String get customerReportsTitle;

  /// No description provided for @noCustomerReports.
  ///
  /// In en, this message translates to:
  /// **'No reports in this period.'**
  String get noCustomerReports;

  /// No description provided for @needMoreTime.
  ///
  /// In en, this message translates to:
  /// **'Need {minutes} more minutes'**
  String needMoreTime(int minutes);

  /// No description provided for @needMoreTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Running late? You keep your place and won\'t be called for {minutes} minutes. You can do this once.'**
  String needMoreTimeHelp(int minutes);

  /// No description provided for @pushedBackUntil.
  ///
  /// In en, this message translates to:
  /// **'Got it. You keep your place and won\'t be called before {time}.'**
  String pushedBackUntil(String time);

  /// No description provided for @heldUntilPill.
  ///
  /// In en, this message translates to:
  /// **'Back at {time}'**
  String heldUntilPill(String time);

  /// No description provided for @faqPushBackQ.
  ///
  /// In en, this message translates to:
  /// **'Can I push my turn back a few minutes?'**
  String get faqPushBackQ;

  /// No description provided for @faqPushBackA.
  ///
  /// In en, this message translates to:
  /// **'Yes, once per ticket, before you are called. Tap \"Need 5 more minutes\" on your ticket. You keep your place, and the counter calls the next person until your 5 minutes are up.'**
  String get faqPushBackA;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @legalDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Draft: not yet reviewed by a lawyer. Bracketed parts are still to be decided.'**
  String get legalDraftNotice;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'{name} v{version}'**
  String appVersion(String name, String version);

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the'**
  String get agreeToTerms;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a few minutes and try again.'**
  String get errorRateLimited;

  /// Screen-reader name of the bookmark button on a place card.
  ///
  /// In en, this message translates to:
  /// **'Save {name}'**
  String savePlaceNamed(String name);

  /// No description provided for @unsavePlaceNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from saved places'**
  String unsavePlaceNamed(String name);

  /// Screen-reader name of a Join queue button on a place card.
  ///
  /// In en, this message translates to:
  /// **'Join the queue at {name}'**
  String joinQueueAt(String name);

  /// No description provided for @bookAgainAt.
  ///
  /// In en, this message translates to:
  /// **'Book again at {name}'**
  String bookAgainAt(String name);

  /// No description provided for @callTokenToMyCounter.
  ///
  /// In en, this message translates to:
  /// **'Call token {token} to my counter'**
  String callTokenToMyCounter(String token);

  /// No description provided for @moreActionsForToken.
  ///
  /// In en, this message translates to:
  /// **'More actions for token {token}'**
  String moreActionsForToken(String token);

  /// Screen-reader text while a screen's data loads.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection, then try again.'**
  String get offlineBody;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. We\'ll reconnect automatically.'**
  String get offlineBanner;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @exportReport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportReport;

  /// No description provided for @serviceFormHint.
  ///
  /// In en, this message translates to:
  /// **'Something customers queue for, and how long it usually takes.'**
  String get serviceFormHint;

  /// No description provided for @counterFormHint.
  ///
  /// In en, this message translates to:
  /// **'A desk, chair, doctor or room where staff call customers.'**
  String get counterFormHint;

  /// No description provided for @inviteFormHint.
  ///
  /// In en, this message translates to:
  /// **'They sign in with this number and see your console.'**
  String get inviteFormHint;

  /// No description provided for @wardFormHint.
  ///
  /// In en, this message translates to:
  /// **'Beds are created and numbered for you.'**
  String get wardFormHint;

  /// No description provided for @bedFormHint.
  ///
  /// In en, this message translates to:
  /// **'Add one more bed to {ward}.'**
  String bedFormHint(String ward);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesShort;

  /// No description provided for @currencyShort.
  ///
  /// In en, this message translates to:
  /// **'Rs'**
  String get currencyShort;

  /// No description provided for @serviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Haircut, OPD consultation'**
  String get serviceNameHint;

  /// No description provided for @counterNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chair 1, Room 4, Dr. Ayesha'**
  String get counterNameHint;

  /// No description provided for @wardNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Maternity'**
  String get wardNameHint;

  /// No description provided for @avgMinutesHelp.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate how long people wait.'**
  String get avgMinutesHelp;

  /// No description provided for @maxQueueHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave empty for no limit.'**
  String get maxQueueHelp;

  /// No description provided for @maxQueueShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Max people waiting'**
  String get maxQueueShortLabel;

  /// No description provided for @pricingSection.
  ///
  /// In en, this message translates to:
  /// **'Price and limits'**
  String get pricingSection;

  /// No description provided for @appointmentsSection.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsSection;

  /// No description provided for @activeHelp.
  ///
  /// In en, this message translates to:
  /// **'Customers can join this service.'**
  String get activeHelp;

  /// No description provided for @appointmentsHelp.
  ///
  /// In en, this message translates to:
  /// **'Customers can also book a time.'**
  String get appointmentsHelp;

  /// No description provided for @counterServicesHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one. Customers for these services are called here.'**
  String get counterServicesHelp;

  /// No description provided for @wardTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get wardTypeLabel;

  /// No description provided for @bedPrefixHelp.
  ///
  /// In en, this message translates to:
  /// **'Beds will be named {prefix}-1, {prefix}-2 …'**
  String bedPrefixHelp(String prefix);

  /// No description provided for @roleStaffHelp.
  ///
  /// In en, this message translates to:
  /// **'Runs the console: calls and serves customers.'**
  String get roleStaffHelp;

  /// No description provided for @roleAdminHelp.
  ///
  /// In en, this message translates to:
  /// **'Everything staff can do, plus setup, staff and reports.'**
  String get roleAdminHelp;

  /// No description provided for @canManageBedsHelp.
  ///
  /// In en, this message translates to:
  /// **'Admit, move and discharge patients.'**
  String get canManageBedsHelp;

  /// No description provided for @removeStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeStaffTitle(String name);

  /// No description provided for @removeStaffBody.
  ///
  /// In en, this message translates to:
  /// **'They lose access to this business straight away. You can invite them again later.'**
  String get removeStaffBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @noVenuesYet.
  ///
  /// In en, this message translates to:
  /// **'No live businesses yet.'**
  String get noVenuesYet;

  /// No description provided for @suspendTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspend {name}?'**
  String suspendTitle(String name);

  /// No description provided for @suspendBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from search and can\'t take customers. Everyone waiting or booked is told their ticket is cancelled. You can restore it later.'**
  String get suspendBody;

  /// No description provided for @declineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline {name}?'**
  String declineTitle(String name);

  /// No description provided for @declineBody.
  ///
  /// In en, this message translates to:
  /// **'The application is not approved. You can still approve it later.'**
  String get declineBody;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet (CSV)'**
  String get exportCsv;

  /// No description provided for @exportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Opens in Excel or Google Sheets'**
  String get exportCsvHint;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF report'**
  String get exportPdf;

  /// No description provided for @exportPdfHint.
  ///
  /// In en, this message translates to:
  /// **'To print or share'**
  String get exportPdfHint;

  /// No description provided for @exportSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get exportSummary;

  /// No description provided for @exportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get exportPeriod;

  /// No description provided for @exportBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get exportBranch;

  /// No description provided for @exportGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated {date}'**
  String exportGenerated(String date);

  /// No description provided for @exportTotalTickets.
  ///
  /// In en, this message translates to:
  /// **'Total tickets'**
  String get exportTotalTickets;

  /// No description provided for @exportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get exportCancelled;

  /// No description provided for @exportWalkIns.
  ///
  /// In en, this message translates to:
  /// **'Walk-ins'**
  String get exportWalkIns;

  /// No description provided for @exportJoinedOnline.
  ///
  /// In en, this message translates to:
  /// **'Joined online'**
  String get exportJoinedOnline;

  /// No description provided for @exportAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get exportAppointments;

  /// No description provided for @exportWalkAwayRate.
  ///
  /// In en, this message translates to:
  /// **'Walk-away rate'**
  String get exportWalkAwayRate;

  /// No description provided for @exportPeakHour.
  ///
  /// In en, this message translates to:
  /// **'Busiest hour'**
  String get exportPeakHour;

  /// No description provided for @exportMinutes.
  ///
  /// In en, this message translates to:
  /// **'{label} (min)'**
  String exportMinutes(String label);

  /// No description provided for @exportPercent.
  ///
  /// In en, this message translates to:
  /// **'{label} (%)'**
  String exportPercent(String label);

  /// No description provided for @exportRevenueRs.
  ///
  /// In en, this message translates to:
  /// **'{label} (Rs)'**
  String exportRevenueRs(String label);

  /// No description provided for @exportHours.
  ///
  /// In en, this message translates to:
  /// **'{label} (h)'**
  String exportHours(String label);

  /// No description provided for @exportHour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get exportHour;

  /// No description provided for @exportArrivals.
  ///
  /// In en, this message translates to:
  /// **'Arrivals'**
  String get exportArrivals;

  /// No description provided for @exportBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get exportBeds;

  /// No description provided for @exportEtaSamples.
  ///
  /// In en, this message translates to:
  /// **'Estimates checked'**
  String get exportEtaSamples;

  /// No description provided for @exportSpeedRatio.
  ///
  /// In en, this message translates to:
  /// **'Speed (1.00 = average)'**
  String get exportSpeedRatio;

  /// No description provided for @exportNoPersonalData.
  ///
  /// In en, this message translates to:
  /// **'No customer names or phone numbers are included.'**
  String get exportNoPersonalData;

  /// Shown under the code boxes in demo builds
  ///
  /// In en, this message translates to:
  /// **'Demo: the code is always 123456.'**
  String get demoCodeHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
