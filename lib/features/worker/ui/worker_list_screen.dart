import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/constants/constants.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/core/widgets/glow_widgets.dart';
import 'package:smart_construction_worker_management_system/core/widgets/empty_state.dart';
import 'package:smart_construction_worker_management_system/features/worker/ui/add_edit_worker_screen.dart';
import 'package:smart_construction_worker_management_system/features/worker/ui/worker_profile_screen.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class WorkerListScreen extends StatefulWidget {
  const WorkerListScreen({super.key});

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  String _search = '';
  String? _filterJob;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final wp = context.read<WorkerProvider>();
    final sp = context.read<SiteProvider>();
    await wp.loadWorkers();
    await sp.loadSites();
  }

  @override
  Widget build(BuildContext context) {
    final workers = context.watch<WorkerProvider>().workers;

    List<Worker> filtered = workers.where((w) {
      final matchSearch =
          w.name.toLowerCase().contains(_search.toLowerCase()) ||
          w.phone.contains(_search);
      final matchJob = _filterJob == null || w.jobType == _filterJob;
      return matchSearch && matchJob;
    }).toList();

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.workers.toUpperCase(),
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
              onPressed: () => context.read<WorkerProvider>().loadWorkers(),
            ),
          ],
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.searchHint,
                    hintStyle: GoogleFonts.outfit(
                      color: Colors.white24,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Colors.white24,
                              size: 18,
                            ),
                            onPressed: () => setState(() => _search = ''),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            // Job type filter chips
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _FilterChip(
                    label: AppLocalizations.of(context)!.all.toUpperCase(),
                    selected: _filterJob == null,
                    onTap: () => setState(() => _filterJob = null),
                  ),
                  ...AppConstants.jobTypes.map(
                    (job) => _FilterChip(
                      label: job.toUpperCase(),
                      selected: _filterJob == job,
                      onTap: () => setState(
                        () => _filterJob = _filterJob == job ? null : job,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Workers list
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: workers.isEmpty
                          ? AppLocalizations.of(context)!.noWorkersYet
                          : AppLocalizations.of(context)!.noResultsFound,
                      subtitle: workers.isEmpty
                          ? AppLocalizations.of(context)!.addFirstWorker
                          : AppLocalizations.of(context)!.tryAdjustingSearch,
                      actionLabel: workers.isEmpty ? AppLocalizations.of(context)!.addWorker : null,
                      onAction: workers.isEmpty
                          ? () async {
                              final provider = context.read<WorkerProvider>();
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditWorkerScreen(),
                                ),
                              );
                              provider.loadWorkers();
                            }
                          : null,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final w = filtered[i];
                        return FadeInSlide(
                          delay: (i * 50).clamp(0, 400),
                          child: Slidable(
                            key: ValueKey(w.id),
                          endActionPane: ActionPane(
                            motion: const BehindMotion(),
                            extentRatio: 0.45,
                            children: [
                              SlidableAction(
                                onPressed: (_) async {
                                  final provider = context.read<WorkerProvider>();
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddEditWorkerScreen(worker: w),
                                    ),
                                  );
                                  provider.loadWorkers();
                                },
                                backgroundColor: AppTheme.info.withValues(
                                  alpha: 0.8,
                                ),
                                foregroundColor: Colors.white,
                                icon: Icons.edit_rounded,
                                label: AppLocalizations.of(context)!.edit,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                              ),
                              SlidableAction(
                                onPressed: (_) => _confirmDelete(context, w),
                                backgroundColor: AppTheme.danger.withValues(
                                  alpha: 0.8,
                                ),
                                foregroundColor: Colors.white,
                                icon: Icons.delete_rounded,
                                label: AppLocalizations.of(context)!.delete,
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                              ),
                            ],
                          ),
                          child: PremiumWorkerTile(
                            worker: w,
                            heroTag: 'list_worker_${w.id}',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkerProfileScreen(
                                  worker: w,
                                  heroTag: 'list_worker_${w.id}',
                                ),
                              ),
                            ),
                          ),
                        ));
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: Container(
          height: 56,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            onPressed: () =>
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditWorkerScreen()),
                ).then((_) {
                  if (context.mounted) {
                    context.read<WorkerProvider>().loadWorkers();
                  }
                }),
            icon: const Icon(Icons.person_add_rounded, color: Colors.white),
            label: Text(
              AppLocalizations.of(context)!.addWorker.toUpperCase(),
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            heroTag: 'worker_list_fab',
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Worker w) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppTheme.darkCardBorder),
        ),
        title: Text(
          AppLocalizations.of(context)!.removeWorker,
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.confirmDeleteWorker(w.name),
          style: GoogleFonts.outfit(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.outfit(
                color: Colors.white38,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<WorkerProvider>();
              Navigator.pop(context);
              provider.deleteWorker(w.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: selected ? AppTheme.primaryGradient : null,
          color: selected ? null : AppTheme.darkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.transparent : AppTheme.darkCardBorder,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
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
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
