import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/features/attendance/logic/attendance_provider.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';
import 'package:smart_construction_worker_management_system/features/attendance/models/attendance.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/widgets/empty_state.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedSiteId;
  Map<String, AttendanceStatus> _statusMap = {};
  bool _saving = false;
  bool _loading = false;

  String get _dateKey => DateFormat('yyyy-MM-dd').format(_selectedDate);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAttendance());
  }

  Future<void> _loadAttendance() async {
    setState(() => _loading = true);
    final provider = context.read<AttendanceProvider>();
    await provider.loadAttendanceForDate(_dateKey);
    setState(() {
      _statusMap = Map.from(provider.todayAttendance);
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.primary,
            surface: AppTheme.darkCard,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      await _loadAttendance();
    }
  }

  Future<void> _saveAll(List<Worker> workers) async {
    setState(() => _saving = true);
    try {
      await context.read<AttendanceProvider>().saveAttendanceBatch(
        workers,
        _statusMap,
        _dateKey,
      );
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.attendanceSaved, style: GoogleFonts.outfit()),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)!.error}: ${e.toString()}',
              style: GoogleFonts.outfit(),
            ),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allWorkers = context.watch<WorkerProvider>().workers;
    final sites = context.watch<SiteProvider>().sites;

    final workers = _selectedSiteId == null
        ? allWorkers
        : allWorkers.where((w) => w.siteId == _selectedSiteId).toList();

    int present = 0, absent = 0, half = 0;
    for (var w in workers) {
      final s = _statusMap[w.id] ?? AttendanceStatus.absent;
      if (s == AttendanceStatus.present) {
        present++;
      } else if (s == AttendanceStatus.absent) {
        absent++;
      } else {
        half++;
      }
    }

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.attendance.toUpperCase(),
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
              onPressed: () {}, // Add help or bulk action later
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white54),
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            final horizontalPadding = isWide
                ? (constraints.maxWidth - 600) / 2 + 20
                : 20.0;

            return Column(
              children: [
                // Date + Site filter header
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    8,
                    horizontalPadding,
                    20,
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.darkCardBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.calendar_today_rounded,
                                  color: AppTheme.primary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    DateFormat(
                                      'EEEE, d MMMM',
                                    ).format(_selectedDate),
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('yyyy').format(_selectedDate),
                                    style: GoogleFonts.outfit(
                                      color: Colors.white24,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.unfold_more_rounded,
                                color: Colors.white24,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Site filter
                      if (sites.isNotEmpty)
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            children: [
                              _chip(
                                'ALL SITES',
                                _selectedSiteId == null,
                                () => setState(() => _selectedSiteId = null),
                              ),
                              ...sites.map(
                                (s) => _chip(
                                  s.name.toUpperCase(),
                                  _selectedSiteId == s.id,
                                  () => setState(() => _selectedSiteId = s.id),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                // Stats row
                if (workers.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      0,
                      horizontalPadding,
                      24,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.darkCardBorder),
                      ),
                      child: Row(
                        children: [
                          _StatPill(
                            AppLocalizations.of(context)!.present.toUpperCase(),
                            present.toString(),
                            AppTheme.presentColor,
                          ),
                          _divider(),
                          _StatPill(
                            AppLocalizations.of(context)!.halfDay.toUpperCase(),
                            half.toString(),
                            AppTheme.halfDayColor,
                          ),
                          _divider(),
                          _StatPill(
                            AppLocalizations.of(context)!.absent.toUpperCase(),
                            absent.toString(),
                            AppTheme.absentColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                // Worker list
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primary,
                          ),
                        )
                      : workers.isEmpty
                      ? EmptyState(
                          icon: Icons.fact_check_outlined,
                          title: AppLocalizations.of(context)!.noWorkersFound,
                          subtitle: _selectedSiteId != null
                              ? AppLocalizations.of(context)!.noWorkersAssigned
                              : AppLocalizations.of(context)!.addWorkersToStart,
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            0,
                            horizontalPadding,
                            120,
                          ),
                          itemCount: workers.length,
                          clipBehavior: Clip.none,
                          itemBuilder: (_, i) {
                            final w = workers[i];
                            final status =
                                _statusMap[w.id] ?? AttendanceStatus.absent;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.darkCard,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppTheme.darkCardBorder,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withValues(
                                      alpha: 0.05,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Hero(
                                    tag: 'worker_avatar_${w.id}',
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: AppTheme.fadedGradient(0.05),
                                        border: Border.all(
                                          color: AppTheme.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          w.name[0].toUpperCase(),
                                          style: GoogleFonts.outfit(
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 20,
                                          ),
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
                                          w.name,
                                          style: GoogleFonts.outfit(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          w.jobType.toUpperCase(),
                                          style: GoogleFonts.outfit(
                                            color: Colors.white24,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Attendance toggle
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.03,
                                      ),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _AttBtn(
                                          label: 'P',
                                          color: AppTheme.presentColor,
                                          selected:
                                              status ==
                                              AttendanceStatus.present,
                                          onTap: () => setState(
                                            () => _statusMap[w.id] =
                                                AttendanceStatus.present,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        _AttBtn(
                                          label: 'H',
                                          color: AppTheme.halfDayColor,
                                          selected:
                                              status ==
                                              AttendanceStatus.halfDay,
                                          onTap: () => setState(
                                            () => _statusMap[w.id] =
                                                AttendanceStatus.halfDay,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        _AttBtn(
                                          label: 'A',
                                          color: AppTheme.absentColor,
                                          selected:
                                              status == AttendanceStatus.absent,
                                          onTap: () => setState(
                                            () => _statusMap[w.id] =
                                                AttendanceStatus.absent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: _saving || workers.isEmpty
            ? null
            : Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () => _saveAll(workers),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.saveAttendance.toUpperCase(),
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? AppTheme.primaryGradient : null,
            color: selected ? null : AppTheme.darkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? Colors.transparent : AppTheme.darkCardBorder,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.outfit(
              color: selected ? Colors.white : Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      );

  Widget _divider() => Container(
    height: 30,
    width: 1,
    color: Colors.white.withValues(alpha: 0.05),
  );
}

class _StatPill extends StatelessWidget {
  final String label;
  final String count;
  final Color color;
  const _StatPill(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            count,
            style: GoogleFonts.outfit(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: Colors.white24,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttBtn extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _AttBtn({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          shape: BoxShape.circle,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              color: selected ? Colors.white : color.withValues(alpha: 0.4),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
