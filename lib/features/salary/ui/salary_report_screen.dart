import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/core/widgets/empty_state.dart';
import 'package:smart_construction_worker_management_system/features/salary/ui/salary_detail_screen.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/core/models/salary_report.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class SalaryReportScreen extends StatefulWidget {
  const SalaryReportScreen({super.key});

  @override
  State<SalaryReportScreen> createState() => _SalaryReportScreenState();
}

class _SalaryReportScreenState extends State<SalaryReportScreen> {
  final _service = FirestoreService();
  final now = DateTime.now();
  late int _month;
  late int _year;
  String? _selectedSiteId;
  List<SalaryReport> _reports = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _month = now.month;
    _year = now.year;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final workers = context.read<WorkerProvider>().workers;
    if (workers.isEmpty) {
      setState(() {
        _reports = [];
        _loading = false;
      });
      return;
    }
    final reports = await _service.getBulkSalaryReports(
      _month,
      _year,
      siteId: _selectedSiteId,
    );

    if (mounted) {
      setState(() {
        _reports = reports;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sites = context.watch<SiteProvider>().sites;
    final workers = context.watch<WorkerProvider>().workers;
    final fmt = NumberFormat('#,##0', 'en_IN');
    final totalPayable = _reports.fold(0.0, (s, r) => s + r.finalSalary);

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.salaryReport.toUpperCase(),
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontSize: 16,
              letterSpacing: 1.5,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
              onPressed: _load,
            ),
          ],
        ),
        body: Column(
          children: [
            // Month/Year selector + site filter
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.selectPeriod.toUpperCase(),
                    style: GoogleFonts.outfit(
                      color: AppTheme.primary.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.darkCardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _month,
                              dropdownColor: AppTheme.darkCard,
                              icon: const Icon(
                                Icons.expand_more_rounded,
                                color: Colors.white24,
                                size: 20,
                              ),
                              isExpanded: true,
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              items: List.generate(
                                12,
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_month_rounded,
                                        color: Colors.white24,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        DateFormat.MMMM(AppLocalizations.of(context)!.localeName)
                                            .format(DateTime(2000, i + 1))
                                            .toUpperCase(),
                                        style: GoogleFonts.outfit(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              onChanged: (v) {
                                setState(() => _month = v!);
                                _load();
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.darkCardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _year,
                              dropdownColor: AppTheme.darkCard,
                              icon: const Icon(
                                Icons.expand_more_rounded,
                                color: Colors.white24,
                                size: 20,
                              ),
                              isExpanded: true,
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              items: List.generate(
                                6,
                                (i) => DropdownMenuItem(
                                  value: now.year - i,
                                  child: Text(
                                    '${now.year - i}',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              onChanged: (v) {
                                setState(() => _year = v!);
                                _load();
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (sites.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        children: [
                          _chipFilter(
                            AppLocalizations.of(context)!.allSites.toUpperCase(),
                            _selectedSiteId == null,
                            () => setState(() {
                              _selectedSiteId = null;
                              _load();
                            }),
                          ),
                          ...sites.map(
                            (s) => _chipFilter(
                              s.name.toUpperCase(),
                              _selectedSiteId == s.id,
                              () {
                                setState(() => _selectedSiteId = s.id);
                                _load();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Total payable banner
            if (_reports.isNotEmpty && !_loading)
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.estimatedTotal.toUpperCase(),
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${fmt.format(totalPayable)}',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.trending_up_rounded,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ],
                ),
              ),
            Expanded(
              child: workers.isEmpty
                  ? EmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: AppLocalizations.of(context)!.noWorkersFound,
                      subtitle: AppLocalizations.of(context)!.registerWorkersToSee,
                    )
                  : _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppTheme.primary),
                    )
                  : _reports.isEmpty
                  ? EmptyState(
                      icon: Icons.inbox_outlined,
                      title: AppLocalizations.of(context)!.noDataForPeriod,
                      subtitle: AppLocalizations.of(context)!.attendanceNeedsToBeMarked,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: _reports.length,
                      clipBehavior: Clip.none,
                      itemBuilder: (_, i) {
                        final r = _reports[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SalaryDetailScreen(
                                report: r,
                                month: _month,
                                year: _year,
                              ),
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.darkCard,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.darkCardBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withValues(
                                    alpha: 0.04,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'salary_avatar_${r.workerId}',
                                  child: CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppTheme.primary
                                        .withValues(alpha: 0.1),
                                    child: Text(
                                      r.workerName[0].toUpperCase(),
                                      style: GoogleFonts.outfit(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.workerName,
                                        style: GoogleFonts.outfit(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        r.jobType.toUpperCase(),
                                        style: GoogleFonts.outfit(
                                          color: Colors.white24,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.5,
                                          fontSize: 10,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          _dayBadge(
                                            '${r.presentDays}P',
                                            AppTheme.presentColor,
                                          ),
                                          const SizedBox(width: 6),
                                          _dayBadge(
                                            '${r.halfDays}H',
                                            AppTheme.halfDayColor,
                                          ),
                                          const SizedBox(width: 6),
                                          _dayBadge(
                                            '${r.absentDays}A',
                                            AppTheme.absentColor,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '₹${fmt.format(r.finalSalary)}',
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.05,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Colors.white24,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayBadge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.15)),
    ),
    child: Text(
      label,
      style: GoogleFonts.outfit(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    ),
  );

  Widget _chipFilter(String label, bool selected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primary
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppTheme.primary : AppTheme.darkCardBorder,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.outfit(
                color: selected ? Colors.white : Colors.white38,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      );
}
