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
  /// **'No connection. Showing the last known information.'**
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

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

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
