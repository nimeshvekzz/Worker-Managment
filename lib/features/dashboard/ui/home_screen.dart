import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/features/attendance/logic/attendance_provider.dart';
import 'package:smart_construction_worker_management_system/features/salary/logic/advance_provider.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/features/dashboard/ui/dashboard_screen.dart';
import 'package:smart_construction_worker_management_system/features/worker/ui/worker_list_screen.dart';
import 'package:smart_construction_worker_management_system/features/site/ui/site_list_screen.dart';
import 'package:smart_construction_worker_management_system/features/attendance/ui/attendance_screen.dart';
import 'package:smart_construction_worker_management_system/features/salary/ui/salary_report_screen.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      DashboardScreen(
        goToPage: (index) => setState(() => _currentIndex = index),
      ),
      const WorkerListScreen(),
      const SiteListScreen(),
      const AttendanceScreen(),
      const SalaryReportScreen(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkerProvider>().loadWorkers();
      context.read<SiteProvider>().loadSites();
      context.read<AttendanceProvider>().loadTodayAttendance();
      context.read<AdvanceProvider>().loadAllAdvances();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.darkSurface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
          border: const Border(
            top: BorderSide(color: AppTheme.darkCardBorder, width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.dashboard_rounded,
                  label: AppLocalizations.of(context)!.dashboard,
                  index: 0,
                  current: _currentIndex,
                  onTap: _onTap,
                ),
                _NavItem(
                  icon: Icons.people_rounded,
                  label: AppLocalizations.of(context)!.workers,
                  index: 1,
                  current: _currentIndex,
                  onTap: _onTap,
                ),
                _NavItem(
                  icon: Icons.location_city_rounded,
                  label: AppLocalizations.of(context)!.sites,
                  index: 2,
                  current: _currentIndex,
                  onTap: _onTap,
                ),
                _NavItem(
                  icon: Icons.fact_check_rounded,
                  label: AppLocalizations.of(context)!.attendance,
                  index: 3,
                  current: _currentIndex,
                  onTap: _onTap,
                ),
                _NavItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: AppLocalizations.of(context)!.salary,
                  index: 4,
                  current: _currentIndex,
                  onTap: _onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onTap(int index) => setState(() => _currentIndex = index);
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int current;
  final void Function(int) onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                icon,
                color: isSelected ? AppTheme.primary : Colors.white24,
                size: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.outfit(
                color: isSelected ? AppTheme.primary : Colors.white24,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
