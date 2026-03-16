import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/core/models/salary_report.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/utils/whatsapp_helper.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class SalaryDetailScreen extends StatelessWidget {
  final SalaryReport report;
  final int month;
  final int year;

  const SalaryDetailScreen({
    super.key,
    required this.report,
    required this.month,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fmt = NumberFormat('#,##0.00', 'en_IN');
    final monthName = DateFormat.MMMM(l10n.localeName).format(DateTime(year, month));

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.salarySlip,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.darkBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white),
            onPressed: () => WhatsAppHelper.sendSalarySlip(report, month, year, l10n),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          children: [
            // Slip header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.salaryStatement.toUpperCase(),
                    style: GoogleFonts.outfit(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$monthName $year',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Worker info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.darkCardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: 'salary_avatar_${report.workerId}',
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.fadedGradient(0.1),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              report.workerName[0].toUpperCase(),
                              style: GoogleFonts.outfit(
                                color: AppTheme.primary,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              report.workerName,
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              report.jobType.toUpperCase(),
                              style: GoogleFonts.outfit(
                                color: Colors.white24,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        // Attendance breakdown
                        _SlipRow(
                          AppLocalizations.of(context)!.presentDaysLabel,
                          '${report.presentDays} ${AppLocalizations.of(context)!.perDay}',
                          AppTheme.presentColor,
                        ),
                        const SizedBox(height: 12),
                        _SlipRow(
                          AppLocalizations.of(context)!.halfDaysLabel,
                          '${report.halfDays} ${AppLocalizations.of(context)!.perDay}',
                          AppTheme.halfDayColor,
                        ),
                        const SizedBox(height: 12),
                        _SlipRow(
                          AppLocalizations.of(context)!.absentDaysLabel,
                          '${report.absentDays} ${AppLocalizations.of(context)!.perDay}',
                          AppTheme.absentColor,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Colors.white10),
                        ),
                        _SlipRow(
                          AppLocalizations.of(context)!.dailyWageRate,
                          '₹${fmt.format(report.dailyWage)}',
                          Colors.white.withValues(alpha: 0.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Earnings breakdown
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.darkCardBorder),
              ),
              child: Column(
                children: [
                  _SlipRow(
                    AppLocalizations.of(context)!.grossEarnings,
                    '₹${fmt.format(report.totalEarnings)}',
                    Colors.white,
                    isBold: true,
                  ),
                  const SizedBox(height: 12),
                  _SlipRow(
                    AppLocalizations.of(context)!.deductionsAdvances,
                    '- ₹${fmt.format(report.totalAdvances)}',
                    AppTheme.danger,
                    isBold: report.totalAdvances > 0,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Final salary
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: report.finalSalary >= 0
                    ? LinearGradient(
                        colors: [
                          const Color(0xFF1B5E20).withValues(alpha: 0.8),
                          const Color(0xFF2E7D32).withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [
                          const Color(0xFFB71C1C).withValues(alpha: 0.8),
                          const Color(0xFFC62828).withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (report.finalSalary >= 0 ? Colors.green : Colors.red)
                        .withValues(alpha: 0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.netPayable.toUpperCase(),
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          report.finalSalary >= 0
                              ? AppLocalizations.of(context)!.readyForPayout
                              : AppLocalizations.of(context)!.amountOwed,
                          style: GoogleFonts.outfit(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${fmt.format(report.finalSalary)}',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // WhatsApp button
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF25D366),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF25D366).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () =>
                    WhatsAppHelper.sendSalarySlip(report, month, year, l10n),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.share_rounded, color: Colors.white),
                label: Text(
                  AppLocalizations.of(context)!.shareWhatsAppSimple,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SlipRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _SlipRow(
    this.label,
    this.value,
    this.valueColor, {
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(color: Colors.white60, fontSize: 14),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            color: valueColor,
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
