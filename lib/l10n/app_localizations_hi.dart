// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get attendance => 'उपस्थिति';

  @override
  String get workers => 'श्रमिक';

  @override
  String get sites => 'साइटें';

  @override
  String get salary => 'वेतन';

  @override
  String get advances => 'अग्रिम';

  @override
  String get addWorker => 'श्रमिक जोड़ें';

  @override
  String get addSite => 'साइट जोड़ें';

  @override
  String get markAttendance => 'उपस्थिति दर्ज करें';

  @override
  String get recordAdvance => 'अग्रिम दर्ज करें';

  @override
  String get salaryReport => 'वेतन रिपोर्ट';

  @override
  String get totalWorkers => 'कुल श्रमिक';

  @override
  String get activeSites => 'सक्रीय साइटें';

  @override
  String get todayPresent => 'आज उपस्थित';

  @override
  String get monthlyExpenses => 'मासिक खर्च';

  @override
  String get quickActions => 'त्वरित क्रियाएं';

  @override
  String get dailyStats => 'दैनिक आंकड़े';

  @override
  String get noAttendance => 'कोई उपस्थिति रिकॉर्ड नहीं मिला';

  @override
  String get noAdvances => 'कोई अग्रिम इतिहास नहीं';

  @override
  String get noSalary => 'इस अवधि के लिए कोई वेतन डेटा नहीं';

  @override
  String get shareWhatsApp => 'व्हाट्सएप के माध्यम से साझा करें';

  @override
  String get present => 'उपस्थित';

  @override
  String get absent => 'अनुपस्थित';

  @override
  String get halfDay => 'आधा दिन';

  @override
  String get saveAttendance => 'उपस्थिति सहेजें';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get searchHint => 'नाम या मोबाइल से खोजें...';

  @override
  String get all => 'सभी';

  @override
  String get noWorkersYet => 'अभी तक कोई श्रमिक नहीं है';

  @override
  String get noResultsFound => 'कोई परिणाम नहीं मिला';

  @override
  String get addFirstWorker => 'शुरू करने के लिए अपना पहला श्रमिक जोड़ें';

  @override
  String get tryAdjustingSearch =>
      'अपनी खोज या फ़िल्टर को समायोजित करने का प्रयास करें';

  @override
  String get edit => 'संपादित करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get removeWorker => 'श्रमिक को हटाएं';

  @override
  String confirmDeleteWorker(Object name) {
    return 'क्या आप वाकई $name को हटाना चाहते हैं? यह उनके सभी रिकॉर्ड स्थायी रूप से हटा देगा।';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get searchSiteHint => 'साइट के नाम से खोजें...';

  @override
  String get noSitesYet => 'अभी तक कोई साइट नहीं है';

  @override
  String get addFirstSite => 'अपनी पहली निर्माण साइट जोड़ें';

  @override
  String get deleteSite => 'साइट हटाएं';

  @override
  String confirmDeleteSite(Object name) {
    return 'क्या आप वाकई \"$name\" को हटाना चाहते हैं? यह क्रिया पूर्ववत नहीं की जा सकती और सभी संबंधित रिकॉर्ड हटा देगी।';
  }

  @override
  String get manager => 'प्रबंधक';

  @override
  String get started => 'शुरू हुआ';

  @override
  String get allSites => 'सभी साइटें';

  @override
  String get attendanceSaved => 'उपस्थिति सहेजी गई!';

  @override
  String get error => 'त्रुटि';

  @override
  String get noWorkersFound => 'कोई श्रमिक नहीं मिला';

  @override
  String get noWorkersAssigned => 'इस साइट पर कोई श्रमिक नियुक्त नहीं है';

  @override
  String get addWorkersToStart =>
      'उपस्थिति दर्ज करना शुरू करने के लिए श्रमिक जोड़ें';

  @override
  String get selectPeriod => 'अवधि चुनें';

  @override
  String get estimatedTotal => 'अनुमानित कुल';

  @override
  String get registerWorkersToSee =>
      'वेतन गणना देखने के लिए श्रमिकों को पंजीकृत करें';

  @override
  String get noDataForPeriod => 'अवधि के लिए कोई डेटा नहीं';

  @override
  String get attendanceNeedsToBeMarked =>
      'इस महीने के लिए उपस्थिति दर्ज करने की आवश्यकता है';

  @override
  String get editWorker => 'श्रमिक संपादित करें';

  @override
  String get newRegistration => 'नया पंजीकरण';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get workerUpdated => 'श्रमिक का विवरण अपडेट किया गया!';

  @override
  String get workerAdded => 'श्रमिक जोड़ा गया!';

  @override
  String get tapToUpload => 'फोटो अपलोड करने के लिए टैप करें';

  @override
  String get tapToChange => 'फोटो बदलने के लिए टैप करें';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get phoneNumberHint => 'फ़ोन नंबर';

  @override
  String get designation => 'पद';

  @override
  String get dailyWageLabel => 'दैनिक वेतन';

  @override
  String get joiningDateLabel => 'शामिल होने की तिथि';

  @override
  String get assignedSite => 'सौंपी गई साइट';

  @override
  String get required => 'आवश्यक';

  @override
  String get enterValidAmount => 'मान्य राशि दर्ज करें';

  @override
  String get selectDesignation => 'पद चुनें';

  @override
  String get chooseSiteOptional => 'साइट चुनें (वैकल्पिक)';

  @override
  String get notAssigned => 'सौंपा नहीं गया';

  @override
  String get updateDetails => 'विवरण अपडेट करें';

  @override
  String get registerWorker => 'श्रमिक पंजीकृत करें';

  @override
  String get editSite => 'साइट संपादित करें';

  @override
  String get newProject => 'नई परियोजना';

  @override
  String get siteUpdated => 'साइट अपडेट की गई!';

  @override
  String get siteAdded => 'साइट जोड़ी गई!';

  @override
  String get updateSiteInfo => 'साइट की जानकारी अपडेट करें';

  @override
  String get enterProjectDetails => 'नीचे परियोजना विवरण दर्ज करें';

  @override
  String get projectName => 'परियोजना का नाम';

  @override
  String get siteAddress => 'साइट का पता';

  @override
  String get projectManagerLabel => 'परियोजना प्रबंधक';

  @override
  String get commencementDate => 'प्रारंभ तिथि';

  @override
  String get updateProject => 'परियोजना अपडेट करें';

  @override
  String get createProject => 'परियोजना बनाएं';

  @override
  String get fullSiteLocation => 'साइट का पूरा स्थान';

  @override
  String get managerName => 'प्रबंधक का नाम';

  @override
  String get projectExample => 'उदाहरण: ग्रीन वैली अपार्टमेंट';

  @override
  String get perDay => 'दिन';

  @override
  String get noAttendanceRecords => 'कोई उपस्थिति रिकॉर्ड नहीं मिला';

  @override
  String get totalOutstanding => 'कुल बकाया';

  @override
  String get noAdvanceHistory => 'कोई अग्रिम इतिहास नहीं';

  @override
  String get recordNewAdvance => 'नया अग्रिम दर्ज करें';

  @override
  String get noSalaryData => 'इस अवधि के लिए कोई वेतन डेटा नहीं';

  @override
  String get monthlyStatement => 'मासिक विवरण';

  @override
  String get presentDaysLabel => 'उपस्थित दिन';

  @override
  String get halfDaysLabel => 'हाफ डे';

  @override
  String get absentDaysLabel => 'अनुपस्थित दिन';

  @override
  String get grossEarnings => 'कुल कमाई';

  @override
  String get advanceDeductions => 'अग्रिम कटौती';

  @override
  String get finalPayable => 'अंतिम देय';

  @override
  String get activeWorkers => 'सक्रिय श्रमिक';

  @override
  String get noWorkersInSite => 'इस साइट पर कोई श्रमिक नियुक्त नहीं है';

  @override
  String get addWorkerToSite =>
      'श्रमिक पंजीकरण स्क्रीन से इस साइट पर श्रमिक जोड़ें';

  @override
  String get managedBy => 'प्रबंधक';

  @override
  String get commencedOn => 'प्रारंभ हुआ';

  @override
  String get recordAdvanceLabel => 'अग्रिम दर्ज करें';

  @override
  String get selectWorkerLabel => 'श्रमिक चुनें';

  @override
  String get selectAWorker => 'एक श्रमिक चुनें';

  @override
  String get advanceAmountLabel => 'अग्रिम राशि (₹)';

  @override
  String get reasonOptional => 'कारण (वैकल्पिक)';

  @override
  String get amountExample => 'उदाहरण: 500';

  @override
  String get reasonExample => 'उदाहरण: चिकित्सा व्यय';

  @override
  String get pleaseSelectWorker => 'कृपया एक श्रमिक चुनें';

  @override
  String get invalidAmount => 'अमान्य राशि';

  @override
  String get salarySlip => 'वेतन पर्ची';

  @override
  String get salaryStatement => 'वेतन विवरण';

  @override
  String get dailyWageRate => 'दैनिक वेतन दर';

  @override
  String get netPayable => 'शुद्ध देय';

  @override
  String get readyForPayout => 'भुगतान के लिए तैयार';

  @override
  String get amountOwed => 'बकाया राशि';

  @override
  String get shareWhatsAppSimple => 'व्हाट्सएप के माध्यम से साझा करें';

  @override
  String get deductionsAdvances => 'कटौती (अग्रिम)';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get trendPositive => '↑ इस महीने 3';

  @override
  String get trendNegative => '↓ ₹12K अग्रिम';

  @override
  String get overview => 'विवरण';

  @override
  String get siteDetails => 'साइट विवरण';

  @override
  String get startDate => 'प्रारंभ तिथि';

  @override
  String get totalWorkersAssigned => 'कुल नियुक्त श्रमिक';

  @override
  String get date => 'दिनांक';
}
