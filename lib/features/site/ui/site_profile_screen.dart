import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/features/site/models/site.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/features/site/ui/add_edit_site_screen.dart';
import 'package:smart_construction_worker_management_system/features/worker/ui/worker_profile_screen.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class SiteProfileScreen extends StatefulWidget {
  final Site site;
  const SiteProfileScreen({super.key, required this.site});

  @override
  State<SiteProfileScreen> createState() => _SiteProfileScreenState();
}

class _SiteProfileScreenState extends State<SiteProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _service = FirestoreService();
  List<Worker> _siteWorkers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final workers = await _service.getWorkersBySite(widget.site.id);
      if (mounted) {
        setState(() {
          _siteWorkers = workers;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final site = widget.site;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.darkBg,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white),
                onPressed: () =>
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditSiteScreen(site: site),
                      ),
                    ).then((_) {
                      // Re-fetching the site data might be needed if Site model changes
                      // For now, simple pop/refresh logic
                    }),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF1E2235), AppTheme.darkBg],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Hero(
                      tag: 'site_icon_${site.id}',
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_city_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      site.name,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppTheme.primary,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          site.address.toUpperCase(),
                          style: GoogleFonts.outfit(
                            color: Colors.white30,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppTheme.primary,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.outfit(),
              labelColor: AppTheme.primary,
              unselectedLabelColor: Colors.white38,
              tabs: [
                Tab(text: AppLocalizations.of(context)!.overview),
                Tab(text: AppLocalizations.of(context)!.workers),
              ],
            ),
          ),
        ],
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : TabBarView(
                controller: _tabController,
                children: [
                  _OverviewTab(site: site, workerCount: _siteWorkers.length),
                  _WorkersTab(workers: _siteWorkers),
                ],
              ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final Site site;
  final int workerCount;
  const _OverviewTab({required this.site, required this.workerCount});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.siteDetails.toUpperCase(),
            style: GoogleFonts.outfit(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          _detailCard(
            icon: Icons.person_outline_rounded,
            label: AppLocalizations.of(context)!.projectManagerLabel.toUpperCase(),
            value: site.manager,
            color: AppTheme.info,
          ),
          const SizedBox(height: 12),
          _detailCard(
            icon: Icons.calendar_today_rounded,
            label: AppLocalizations.of(context)!.startDate.toUpperCase(),
            value: DateFormat(
              'd MMMM yyyy',
            ).format(DateTime.tryParse(site.startDate) ?? DateTime.now()),
            color: AppTheme.success,
          ),
          const SizedBox(height: 12),
          _detailCard(
            icon: Icons.groups_rounded,
            label: AppLocalizations.of(context)!.totalWorkersAssigned.toUpperCase(),
            value: '$workerCount ${AppLocalizations.of(context)!.workers}',
            color: AppTheme.warning,
          ),
          const SizedBox(height: 32),
          Text(
            AppLocalizations.of(context)!.siteAddress.toUpperCase(),
            style: GoogleFonts.outfit(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.darkCardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.map_rounded, color: Colors.white24, size: 20),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    site.address,
                    style: GoogleFonts.outfit(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.darkCardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.outfit(
                  color: Colors.white24,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WorkersTab extends StatelessWidget {
  final List<Worker> workers;
  const _WorkersTab({required this.workers});

  @override
  Widget build(BuildContext context) {
    if (workers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 64,
              color: Colors.white.withValues(alpha: 0.05),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noWorkersInSite,
              style: GoogleFonts.outfit(
                color: Colors.white24,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      itemCount: workers.length,
      clipBehavior: Clip.none,
      itemBuilder: (_, i) {
        final w = workers[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WorkerProfileScreen(worker: w)),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(18),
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
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  child: Text(
                    w.name[0].toUpperCase(),
                    style: GoogleFonts.outfit(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.name,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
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
                const Icon(Icons.chevron_right_rounded, color: Colors.white12),
              ],
            ),
          ),
        );
      },
    );
  }
}
