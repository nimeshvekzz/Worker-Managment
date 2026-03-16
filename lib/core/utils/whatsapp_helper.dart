import 'package:url_launcher/url_launcher.dart';
import 'package:smart_construction_worker_management_system/core/models/salary_report.dart';
import 'package:smart_construction_worker_management_system/core/constants/constants.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class WhatsAppHelper {
  static String generateSalarySlipMessage(
    SalaryReport report,
    int month,
    int year,
    AppLocalizations l10n,
  ) {
    final date = DateTime(year, month);
    final monthName = DateFormat.MMMM(l10n.localeName).format(date);
    final fmt = NumberFormat('#,##0.00', 'en_IN');
    
    return '''
*${l10n.salarySlip} – $monthName $year*
━━━━━━━━━━━━━━━━━━━━
👷 ${l10n.workers}: ${report.workerName}
🔨 ${l10n.designation}: ${report.jobType}
━━━━━━━━━━━━━━━━━━━━
📅 ${l10n.presentDaysLabel}: ${report.presentDays}
📅 ${l10n.halfDaysLabel}: ${report.halfDays}
📅 ${l10n.absentDaysLabel}: ${report.absentDays}
💰 ${l10n.dailyWageLabel}: ${AppConstants.currencySymbol}${fmt.format(report.dailyWage)}
━━━━━━━━━━━━━━━━━━━━
💵 ${l10n.grossEarnings}: ${AppConstants.currencySymbol}${fmt.format(report.totalEarnings)}
➖ ${l10n.deductionsAdvances}: ${AppConstants.currencySymbol}${fmt.format(report.totalAdvances)}
━━━━━━━━━━━━━━━━━━━━
✅ *${l10n.netPayable}: ${AppConstants.currencySymbol}${fmt.format(report.finalSalary)}*''';
  }

  static Future<void> sendSalarySlip(
    SalaryReport report,
    int month,
    int year,
    AppLocalizations l10n,
  ) async {
    final message = generateSalarySlipMessage(report, month, year, l10n);
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse('https://wa.me/?text=$encoded');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
