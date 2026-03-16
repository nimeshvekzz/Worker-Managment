import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('gu'),
    Locale('hi'),
  ];

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @workers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get workers;

  /// No description provided for @sites.
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get sites;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @advances.
  ///
  /// In en, this message translates to:
  /// **'Advances'**
  String get advances;

  /// No description provided for @addWorker.
  ///
  /// In en, this message translates to:
  /// **'Add Worker'**
  String get addWorker;

  /// No description provided for @addSite.
  ///
  /// In en, this message translates to:
  /// **'Add Site'**
  String get addSite;

  /// No description provided for @markAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance'**
  String get markAttendance;

  /// No description provided for @recordAdvance.
  ///
  /// In en, this message translates to:
  /// **'Record Advance'**
  String get recordAdvance;

  /// No description provided for @salaryReport.
  ///
  /// In en, this message translates to:
  /// **'Salary Report'**
  String get salaryReport;

  /// No description provided for @totalWorkers.
  ///
  /// In en, this message translates to:
  /// **'Total Workers'**
  String get totalWorkers;

  /// No description provided for @activeSites.
  ///
  /// In en, this message translates to:
  /// **'Active Sites'**
  String get activeSites;

  /// No description provided for @todayPresent.
  ///
  /// In en, this message translates to:
  /// **'Today Present'**
  String get todayPresent;

  /// No description provided for @monthlyExpenses.
  ///
  /// In en, this message translates to:
  /// **'Monthly Expenses'**
  String get monthlyExpenses;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @dailyStats.
  ///
  /// In en, this message translates to:
  /// **'Daily Stats'**
  String get dailyStats;

  /// No description provided for @noAttendance.
  ///
  /// In en, this message translates to:
  /// **'No attendance records found'**
  String get noAttendance;

  /// No description provided for @noAdvances.
  ///
  /// In en, this message translates to:
  /// **'No advance history'**
  String get noAdvances;

  /// No description provided for @noSalary.
  ///
  /// In en, this message translates to:
  /// **'No salary data for this period'**
  String get noSalary;

  /// No description provided for @shareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Share Slip via WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @halfDay.
  ///
  /// In en, this message translates to:
  /// **'Half Day'**
  String get halfDay;

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save Attendance'**
  String get saveAttendance;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or mobile...'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noWorkersYet.
  ///
  /// In en, this message translates to:
  /// **'No Workers Yet'**
  String get noWorkersYet;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No Results Found'**
  String get noResultsFound;

  /// No description provided for @addFirstWorker.
  ///
  /// In en, this message translates to:
  /// **'Add your first worker to get started'**
  String get addFirstWorker;

  /// No description provided for @tryAdjustingSearch.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or filter'**
  String get tryAdjustingSearch;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @removeWorker.
  ///
  /// In en, this message translates to:
  /// **'Remove Worker'**
  String get removeWorker;

  /// No description provided for @confirmDeleteWorker.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {name}? This will delete all their records permanently.'**
  String confirmDeleteWorker(Object name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @searchSiteHint.
  ///
  /// In en, this message translates to:
  /// **'Search by site name...'**
  String get searchSiteHint;

  /// No description provided for @noSitesYet.
  ///
  /// In en, this message translates to:
  /// **'No Sites Yet'**
  String get noSitesYet;

  /// No description provided for @addFirstSite.
  ///
  /// In en, this message translates to:
  /// **'Add your first construction site'**
  String get addFirstSite;

  /// No description provided for @deleteSite.
  ///
  /// In en, this message translates to:
  /// **'Delete Site'**
  String get deleteSite;

  /// No description provided for @confirmDeleteSite.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This action cannot be undone and will remove all associated records.'**
  String confirmDeleteSite(Object name);

  /// No description provided for @manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get manager;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @allSites.
  ///
  /// In en, this message translates to:
  /// **'All Sites'**
  String get allSites;

  /// No description provided for @attendanceSaved.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved!'**
  String get attendanceSaved;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @noWorkersFound.
  ///
  /// In en, this message translates to:
  /// **'No Workers Found'**
  String get noWorkersFound;

  /// No description provided for @noWorkersAssigned.
  ///
  /// In en, this message translates to:
  /// **'No workers assigned to this site'**
  String get noWorkersAssigned;

  /// No description provided for @addWorkersToStart.
  ///
  /// In en, this message translates to:
  /// **'Add workers to start marking attendance'**
  String get addWorkersToStart;

  /// No description provided for @selectPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select Period'**
  String get selectPeriod;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated Total'**
  String get estimatedTotal;

  /// No description provided for @registerWorkersToSee.
  ///
  /// In en, this message translates to:
  /// **'Register workers to see salary calculations'**
  String get registerWorkersToSee;

  /// No description provided for @noDataForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No Data for Period'**
  String get noDataForPeriod;

  /// No description provided for @attendanceNeedsToBeMarked.
  ///
  /// In en, this message translates to:
  /// **'Attendance needs to be marked for this month'**
  String get attendanceNeedsToBeMarked;

  /// No description provided for @editWorker.
  ///
  /// In en, this message translates to:
  /// **'Edit Worker'**
  String get editWorker;

  /// No description provided for @newRegistration.
  ///
  /// In en, this message translates to:
  /// **'New Registration'**
  String get newRegistration;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @workerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Worker updated!'**
  String get workerUpdated;

  /// No description provided for @workerAdded.
  ///
  /// In en, this message translates to:
  /// **'Worker added!'**
  String get workerAdded;

  /// No description provided for @tapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload photo'**
  String get tapToUpload;

  /// No description provided for @tapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change photo'**
  String get tapToChange;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberHint;

  /// No description provided for @designation.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get designation;

  /// No description provided for @dailyWageLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Wage'**
  String get dailyWageLabel;

  /// No description provided for @joiningDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Joining Date'**
  String get joiningDateLabel;

  /// No description provided for @assignedSite.
  ///
  /// In en, this message translates to:
  /// **'Assigned Site'**
  String get assignedSite;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter valid amount'**
  String get enterValidAmount;

  /// No description provided for @selectDesignation.
  ///
  /// In en, this message translates to:
  /// **'Select designation'**
  String get selectDesignation;

  /// No description provided for @chooseSiteOptional.
  ///
  /// In en, this message translates to:
  /// **'Choose site (optional)'**
  String get chooseSiteOptional;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not Assigned'**
  String get notAssigned;

  /// No description provided for @updateDetails.
  ///
  /// In en, this message translates to:
  /// **'Update Details'**
  String get updateDetails;

  /// No description provided for @registerWorker.
  ///
  /// In en, this message translates to:
  /// **'Register Worker'**
  String get registerWorker;

  /// No description provided for @editSite.
  ///
  /// In en, this message translates to:
  /// **'Edit Site'**
  String get editSite;

  /// No description provided for @newProject.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get newProject;

  /// No description provided for @siteUpdated.
  ///
  /// In en, this message translates to:
  /// **'Site updated!'**
  String get siteUpdated;

  /// No description provided for @siteAdded.
  ///
  /// In en, this message translates to:
  /// **'Site added!'**
  String get siteAdded;

  /// No description provided for @updateSiteInfo.
  ///
  /// In en, this message translates to:
  /// **'Update Site Information'**
  String get updateSiteInfo;

  /// No description provided for @enterProjectDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter project details below'**
  String get enterProjectDetails;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project Name'**
  String get projectName;

  /// No description provided for @siteAddress.
  ///
  /// In en, this message translates to:
  /// **'Site Address'**
  String get siteAddress;

  /// No description provided for @projectManagerLabel.
  ///
  /// In en, this message translates to:
  /// **'Project Manager'**
  String get projectManagerLabel;

  /// No description provided for @commencementDate.
  ///
  /// In en, this message translates to:
  /// **'Commencement Date'**
  String get commencementDate;

  /// No description provided for @updateProject.
  ///
  /// In en, this message translates to:
  /// **'Update Project'**
  String get updateProject;

  /// No description provided for @createProject.
  ///
  /// In en, this message translates to:
  /// **'Create Project'**
  String get createProject;

  /// No description provided for @fullSiteLocation.
  ///
  /// In en, this message translates to:
  /// **'Full site location'**
  String get fullSiteLocation;

  /// No description provided for @managerName.
  ///
  /// In en, this message translates to:
  /// **'Manager name'**
  String get managerName;

  /// No description provided for @projectExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Green Valley Apartments'**
  String get projectExample;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'DAY'**
  String get perDay;

  /// No description provided for @noAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'No attendance records found'**
  String get noAttendanceRecords;

  /// No description provided for @totalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total Outstanding'**
  String get totalOutstanding;

  /// No description provided for @noAdvanceHistory.
  ///
  /// In en, this message translates to:
  /// **'No advance history'**
  String get noAdvanceHistory;

  /// No description provided for @recordNewAdvance.
  ///
  /// In en, this message translates to:
  /// **'Record New Advance'**
  String get recordNewAdvance;

  /// No description provided for @noSalaryData.
  ///
  /// In en, this message translates to:
  /// **'No salary data for this period'**
  String get noSalaryData;

  /// No description provided for @monthlyStatement.
  ///
  /// In en, this message translates to:
  /// **'Monthly Statement'**
  String get monthlyStatement;

  /// No description provided for @presentDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Present Days'**
  String get presentDaysLabel;

  /// No description provided for @halfDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Half Days'**
  String get halfDaysLabel;

  /// No description provided for @absentDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Absent Days'**
  String get absentDaysLabel;

  /// No description provided for @grossEarnings.
  ///
  /// In en, this message translates to:
  /// **'Gross Earnings'**
  String get grossEarnings;

  /// No description provided for @advanceDeductions.
  ///
  /// In en, this message translates to:
  /// **'Advance Deductions'**
  String get advanceDeductions;

  /// No description provided for @finalPayable.
  ///
  /// In en, this message translates to:
  /// **'Final Payable'**
  String get finalPayable;

  /// No description provided for @activeWorkers.
  ///
  /// In en, this message translates to:
  /// **'Active Workers'**
  String get activeWorkers;

  /// No description provided for @noWorkersInSite.
  ///
  /// In en, this message translates to:
  /// **'No workers assigned to this site'**
  String get noWorkersInSite;

  /// No description provided for @addWorkerToSite.
  ///
  /// In en, this message translates to:
  /// **'Add workers to this site from the worker registration screen'**
  String get addWorkerToSite;

  /// No description provided for @managedBy.
  ///
  /// In en, this message translates to:
  /// **'Managed by'**
  String get managedBy;

  /// No description provided for @commencedOn.
  ///
  /// In en, this message translates to:
  /// **'Commenced on'**
  String get commencedOn;

  /// No description provided for @recordAdvanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Record Advance'**
  String get recordAdvanceLabel;

  /// No description provided for @selectWorkerLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Worker'**
  String get selectWorkerLabel;

  /// No description provided for @selectAWorker.
  ///
  /// In en, this message translates to:
  /// **'Select a worker'**
  String get selectAWorker;

  /// No description provided for @advanceAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance Amount (₹)'**
  String get advanceAmountLabel;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (Optional)'**
  String get reasonOptional;

  /// No description provided for @amountExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., 500'**
  String get amountExample;

  /// No description provided for @reasonExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Medical expense'**
  String get reasonExample;

  /// No description provided for @pleaseSelectWorker.
  ///
  /// In en, this message translates to:
  /// **'Please select a worker'**
  String get pleaseSelectWorker;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get invalidAmount;

  /// No description provided for @salarySlip.
  ///
  /// In en, this message translates to:
  /// **'Salary Slip'**
  String get salarySlip;

  /// No description provided for @salaryStatement.
  ///
  /// In en, this message translates to:
  /// **'Salary Statement'**
  String get salaryStatement;

  /// No description provided for @dailyWageRate.
  ///
  /// In en, this message translates to:
  /// **'Daily Wage Rate'**
  String get dailyWageRate;

  /// No description provided for @netPayable.
  ///
  /// In en, this message translates to:
  /// **'Net Payable'**
  String get netPayable;

  /// No description provided for @readyForPayout.
  ///
  /// In en, this message translates to:
  /// **'Ready for payout'**
  String get readyForPayout;

  /// No description provided for @amountOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount Owed'**
  String get amountOwed;

  /// No description provided for @shareWhatsAppSimple.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get shareWhatsAppSimple;

  /// No description provided for @deductionsAdvances.
  ///
  /// In en, this message translates to:
  /// **'Deductions (Advances)'**
  String get deductionsAdvances;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @trendPositive.
  ///
  /// In en, this message translates to:
  /// **'↑ 3 this month'**
  String get trendPositive;

  /// No description provided for @trendNegative.
  ///
  /// In en, this message translates to:
  /// **'↓ ₹12K advances'**
  String get trendNegative;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @siteDetails.
  ///
  /// In en, this message translates to:
  /// **'Site Details'**
  String get siteDetails;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @totalWorkersAssigned.
  ///
  /// In en, this message translates to:
  /// **'Total Workers Assigned'**
  String get totalWorkersAssigned;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;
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
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
