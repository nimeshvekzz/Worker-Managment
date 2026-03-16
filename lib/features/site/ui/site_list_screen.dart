import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/models/site.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/core/widgets/glow_widgets.dart';
import 'package:smart_construction_worker_management_system/core/widgets/empty_state.dart';
import 'package:smart_construction_worker_management_system/features/site/ui/add_edit_site_screen.dart';
import 'package:smart_construction_worker_management_system/features/site/ui/site_profile_screen.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class SiteListScreen extends StatefulWidget {
  const SiteListScreen({super.key});

  @override
  State<SiteListScreen> createState() => _SiteListScreenState();
}

class _SiteListScreenState extends State<SiteListScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final sites = context.watch<SiteProvider>().sites;
    final workers = context.watch<WorkerProvider>().workers;

    final filtered = sites
        .where((s) => s.name.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.sites.toUpperCase(),
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontSize: 16,
              letterSpacing: 1.5,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Column(
          children: [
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
                    hintText: AppLocalizations.of(context)!.searchSiteHint,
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
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.location_city_rounded,
                      title: sites.isEmpty
                          ? AppLocalizations.of(context)!.noSitesYet
                          : AppLocalizations.of(context)!.noResultsFound,
                      subtitle: sites.isEmpty
                          ? AppLocalizations.of(context)!.addFirstSite
                          : AppLocalizations.of(context)!.tryAdjustingSearch,
                      actionLabel: sites.isEmpty ? AppLocalizations.of(context)!.addSite : null,
                      onAction: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AddEditSiteScreen()),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final site = filtered[i];
                        final siteWorkers = workers
                            .where((w) => w.siteId == site.id)
                            .toList();
                        return FadeInSlide(
                          delay: (i * 50).clamp(0, 400),
                          child: Slidable(
                            key: ValueKey(site.id),
                          endActionPane: ActionPane(
                            motion: const BehindMotion(),
                            extentRatio: 0.45,
                            children: [
                              SlidableAction(
                                onPressed: (_) => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditSiteScreen(site: site),
                                  ),
                                ),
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
                                onPressed: (_) => _confirmDelete(context, site),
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
                          child: GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SiteProfileScreen(site: site),
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: AppTheme.darkCard,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppTheme.darkCardBorder,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primary.withValues(
                                      alpha: 0.08,
                                    ),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // Header section
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Hero(
                                          tag: 'site_icon_${site.id}',
                                          child: Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              gradient:
                                                  AppTheme.primaryGradient,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppTheme.primary
                                                      .withValues(alpha: 0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.location_city_rounded,
                                              color: Colors.white,
                                              size: 24,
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
                                                site.name,
                                                style: GoogleFonts.outfit(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 17,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on_outlined,
                                                    color: Colors.white24,
                                                    size: 12,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      site.address,
                                                      style: GoogleFonts.outfit(
                                                        color: Colors.white38,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Site details in cards
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        _infoSlot(
                                          icon: Icons.person_outline_rounded,
                                          label: AppLocalizations.of(context)!.manager.toUpperCase(),
                                          value: site.manager,
                                          color: AppTheme.info,
                                        ),
                                        const SizedBox(width: 12),
                                        _infoSlot(
                                          icon: Icons.groups_outlined,
                                          label: AppLocalizations.of(context)!.workers.toUpperCase(),
                                          value: siteWorkers.length.toString(),
                                          color: AppTheme.success,
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Bottom action / info area
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.03,
                                      ),
                                      borderRadius: const BorderRadius.vertical(
                                        bottom: Radius.circular(20),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_rounded,
                                          color: Colors.white12,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${AppLocalizations.of(context)!.started} ${DateFormat('MMM yyyy').format(DateTime.tryParse(site.startDate) ?? DateTime.now())}'
                                              .toUpperCase(),
                                          style: GoogleFonts.outfit(
                                            color: Colors.white24,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const Spacer(),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppTheme.primary.withValues(
                                            alpha: 0.5,
                                          ),
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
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
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEditSiteScreen()),
            ),
            icon: const Icon(Icons.add_location_rounded, color: Colors.white),
            label: Text(
              AppLocalizations.of(context)!.addSite.toUpperCase(),
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            heroTag: 'site_list_fab',
          ),
        ),
      ),
    );
  }

  Widget _infoSlot({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: color.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    color: Colors.white24,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Site site) {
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
          AppLocalizations.of(context)!.deleteSite,
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.confirmDeleteSite(site.name),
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
              final provider = context.read<SiteProvider>();
              Navigator.pop(context);
              provider.deleteSite(site.id);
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
