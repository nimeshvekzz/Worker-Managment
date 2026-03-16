import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/constants/constants.dart';
import 'package:smart_construction_worker_management_system/features/worker/ui/add_edit_worker_screen.dart';
import 'package:smart_construction_worker_management_system/features/salary/ui/add_advance_screen.dart';
import 'package:smart_construction_worker_management_system/features/worker/ui/worker_profile_screen.dart';

import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/core/widgets/glow_widgets.dart';
import 'package:smart_construction_worker_management_system/core/logic/locale_provider.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? goToPage;
  const DashboardScreen({super.key, this.goToPage});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final _service = FirestoreService();
  int _presentCount = 0;
  int _absentCount = 0;
  double _monthlySalary = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }


  Future<void> _loadStats() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final now = DateTime.now();
      final today = DateFormat('yyyy-MM-dd').format(now);
      final present = await _service.getTodayPresentCount(today);
      if (!mounted) return;
      
      final providers = context.read<WorkerProvider>();
      final salary = await _service.getMonthlyTotalSalary(now.month, now.year);
      
      if (!mounted) return;
      setState(() {
        _presentCount = present;
        _absentCount = (providers.workers.length - present).clamp(0, 9999);
        _monthlySalary = salary;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error loading dashboard stats: $e');
      if (mounted) setState(() => _loading = false);
    }
  }


  // ── build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final workers = context.watch<WorkerProvider>().workers;
    final sites = context.watch<SiteProvider>().sites;
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final monthName = DateFormat.MMMM(l10n.localeName).format(now);

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: RefreshIndicator(
            color: AppTheme.primary,
            backgroundColor: AppTheme.darkCard,
            onRefresh: () async {
              await context.read<WorkerProvider>().loadWorkers();
              await _loadStats();
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    final hPad = isWide
                        ? (constraints.maxWidth - 600) / 2 + 20
                        : 20.0;

                    return CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ── Header ────────────────
                                const FadeInSlide(
                                  delay: 0,
                                  child: _Header(),
                                ),
                                const SizedBox(height: 36),

                                // ── Overview label ────────
                                FadeInSlide(
                                  delay: 100,
                                  child: SectionLabel(
                                    label: AppLocalizations.of(context)!.dashboard.toUpperCase(),
                                    trailing: Text(
                                      monthName,
                                      style: GoogleFonts.outfit(
                                        color: Colors.white30,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // ── Big stat cards ────────
                                FadeInSlide(
                                  delay: 200,
                                  child: SizedBox(
                                    height: 160,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: PremiumStatCard(
                                            title: AppLocalizations.of(context)!.totalWorkers,
                                            value: workers.length.toString(),
                                            icon: Icons.people_rounded,
                                            accentColor: AppTheme.info,
                                            badge: AppLocalizations.of(context)!.trendPositive,
                                            badgePositive: true,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: PremiumStatCard(
                                            title: AppLocalizations.of(context)!.salaryReport,
                                            value: '₹$_monthlySalary',
                                            icon: Icons
                                                .account_balance_wallet_rounded,
                                            accentColor: AppTheme.warning,
                                            badge: AppLocalizations.of(context)!.trendNegative,
                                            badgePositive: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // ── Mini cards ────────────
                                FadeInSlide(
                                  delay: 300,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: PremiumMiniCard(
                                          label: AppLocalizations.of(context)!.present.toUpperCase(),
                                          count: _presentCount.toString(),
                                          color: AppTheme.presentColor,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: PremiumMiniCard(
                                          label: AppLocalizations.of(context)!.absent.toUpperCase(),
                                          count: _absentCount.toString(),
                                          color: AppTheme.absentColor,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: PremiumMiniCard(
                                          label: AppLocalizations.of(context)!.sites.toUpperCase(),
                                          count: sites.length.toString(),
                                          color: AppTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // ── Attendance bar ─────────
                                if (!_loading)
                                  _AttendanceBar(
                                    present: _presentCount,
                                    total: workers.length,
                                  ),
                                if (!_loading) const SizedBox(height: 28),

                                // ── Quick actions ──────────
                                FadeInSlide(
                                  delay: 400,
                                  child: SectionLabel(label: AppLocalizations.of(context)!.quickActions.toUpperCase()),
                                ),
                                const SizedBox(height: 14),
                                FadeInSlide(
                                  delay: 500,
                                  child: GridView.count(
                                    crossAxisCount: isWide ? 4 : 2,
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: isWide ? 2.5 : 2.0,
                                    children: [
                                      PremiumButton(
                                        icon: Icons.person_add_rounded,
                                        label: AppLocalizations.of(context)!.addWorker,
                                        color: AppTheme.info,
                                        onTap: () {
                                          final provider = context.read<WorkerProvider>();
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const AddEditWorkerScreen(),
                                            ),
                                          ).then((_) {
                                            if (!mounted) return;
                                            provider.loadWorkers();
                                            _loadStats();
                                          });
                                        },
                                      ),
                                      PremiumButton(
                                        icon: Icons.checklist_rtl_rounded,
                                        label: AppLocalizations.of(context)!.attendance,
                                        color: AppTheme.success,
                                        onTap: () => widget.goToPage?.call(3),
                                      ),
                                      PremiumButton(
                                        icon: Icons.payments_rounded,
                                        label: AppLocalizations.of(context)!.recordAdvance,
                                        color: AppTheme.warning,
                                        onTap: () =>
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const AddAdvanceScreen(),
                                              ),
                                            ).then((_) {
                                              if (!mounted) return;
                                              _loadStats();
                                            }),
                                      ),
                                      PremiumButton(
                                        icon: Icons.analytics_rounded,
                                        label: AppLocalizations.of(context)!.salaryReport,
                                        color: AppTheme.primary,
                                        onTap: () => widget.goToPage?.call(4),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 32),

                                // ── Recent workers ─────────
                                if (workers.isNotEmpty) ...[
                                  FadeInSlide(
                                    delay: 600,
                                    child: SectionLabel(
                                      label: AppLocalizations.of(context)!.workers.toUpperCase(),
                                      trailing: TextButton(
                                        onPressed: () => widget.goToPage?.call(1),
                                        child: Text(
                                          AppLocalizations.of(context)!.seeAll,
                                          style: GoogleFonts.outfit(
                                            color: AppTheme.primary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ...workers
                                      .take(5)
                                      .map(
                                        (worker) => FadeInSlide(
                                          delay: 700,
                                          child: PremiumWorkerTile(
                                            worker: worker,
                                            heroTag: 'dash_worker_${worker.id}',
                                            onTap: () => Navigator.push(
                                              context,
                                              PageRouteBuilder(
                                                pageBuilder: (_, a, b) =>
                                                    WorkerProfileScreen(
                                                      worker: worker,
                                                      heroTag:
                                                          'dash_worker_${worker.id}',
                                                    ),
                                                transitionsBuilder:
                                                    (_, a, b, child) =>
                                                        FadeTransition(
                                                          opacity: a,
                                                          child: child,
                                                        ),
                                                transitionDuration:
                                                    const Duration(
                                                      milliseconds: 300,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                ],
                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SUB-WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMM yyyy', l10n.localeName).format(now).toUpperCase();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Logo
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.45),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName.toUpperCase(),
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  dateStr,
                  style: GoogleFonts.outfit(
                    color: Colors.white24,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Actions row
        Row(
          children: [
            // Language selector
            _GlassButton(
              child: const Icon(Icons.language_rounded, color: Colors.white54, size: 22),
              onTap: () => _showLanguageDialog(context),
            ),
            const SizedBox(width: 10),
            // Notification button
            _GlassButton(
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white54,
                    size: 22,
                  ),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.selectLanguage,
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            _langTile(context, 'English', 'en', '🇺🇸'),
            _langTile(context, 'हिन्दी', 'hi', '🇮🇳'),
            _langTile(context, 'ગુજરાતી', 'gu', '🇮🇳'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _langTile(BuildContext context, String name, String code, String flag) {
    final provider = context.read<LocaleProvider>();
    final isSelected = provider.locale.languageCode == code;

    return ListTile(
      onTap: () {
        provider.setLocale(Locale(code));
        Navigator.pop(context);
      },
      contentPadding: EdgeInsets.zero,
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        name,
        style: GoogleFonts.outfit(
          color: isSelected ? AppTheme.primary : Colors.white70,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppTheme.primary)
          : null,
    );
  }
}

class _GlassButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _GlassButton({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.darkCard.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.darkCardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _AttendanceBar extends StatelessWidget {
  final int present;
  final int total;
  const _AttendanceBar({required this.present, required this.total});

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : present / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.attendance.toUpperCase(),
              style: GoogleFonts.outfit(
                color: Colors.white30,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            Text(
              '${(ratio * 100).round()}%',
              style: GoogleFonts.outfit(
                color: AppTheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 10,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
