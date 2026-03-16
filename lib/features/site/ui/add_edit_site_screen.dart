import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/features/site/models/site.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class AddEditSiteScreen extends StatefulWidget {
  final Site? site;
  const AddEditSiteScreen({super.key, this.site});

  @override
  State<AddEditSiteScreen> createState() => _AddEditSiteScreenState();
}

class _AddEditSiteScreenState extends State<AddEditSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _managerCtrl = TextEditingController();
  DateTime _startDate = DateTime.now();
  bool _saving = false;

  bool get _isEdit => widget.site != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final s = widget.site!;
      _nameCtrl.text = s.name;
      _addressCtrl.text = s.address;
      _managerCtrl.text = s.manager;
      _startDate = DateTime.tryParse(s.startDate) ?? DateTime.now();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _managerCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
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
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final site = Site(
      id: _isEdit ? widget.site!.id : '',
      name: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      manager: _managerCtrl.text.trim(),
      startDate: DateFormat('yyyy-MM-dd').format(_startDate),
    );
    try {
      if (_isEdit) {
        await context.read<SiteProvider>().updateSite(site);
      } else {
        await context.read<SiteProvider>().addSite(site);
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit ? AppLocalizations.of(context)!.siteUpdated : AppLocalizations.of(context)!.siteAdded,
              style: GoogleFonts.outfit(),
            ),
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
    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            _isEdit ? AppLocalizations.of(context)!.editSite.toUpperCase() : AppLocalizations.of(context)!.newProject.toUpperCase(),
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontSize: 16,
              letterSpacing: 1.5,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white54),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Hero(
                      tag: widget.site == null
                          ? 'add_site_hero'
                          : 'site_icon_${widget.site!.id}',
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.3),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.location_city_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      (_isEdit
                              ? AppLocalizations.of(context)!.updateSiteInfo
                              : AppLocalizations.of(context)!.enterProjectDetails)
                          .toUpperCase(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        color: Colors.white24,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                   _label(AppLocalizations.of(context)!.projectName.toUpperCase()),
                  _field(
                    _nameCtrl,
                    AppLocalizations.of(context)!.projectExample,
                    Icons.location_city_rounded,
                  ),
                  const SizedBox(height: 24),
                   _label(AppLocalizations.of(context)!.siteAddress.toUpperCase()),
                  _field(
                    _addressCtrl,
                    AppLocalizations.of(context)!.fullSiteLocation,
                    Icons.location_on_rounded,
                  ),
                  const SizedBox(height: 24),
                   _label(AppLocalizations.of(context)!.projectManagerLabel.toUpperCase()),
                  _field(
                    _managerCtrl,
                    AppLocalizations.of(context)!.managerName,
                    Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 24),
                  _label(AppLocalizations.of(context)!.commencementDate.toUpperCase()),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.darkCardBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 14),
                          Text(
                            DateFormat('EEEE, d MMMM yyyy').format(_startDate),
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.edit_calendar_rounded,
                            color: Colors.white12,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                  Container(
                    width: double.infinity,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: _saving ? null : AppTheme.primaryGradient,
                      color: _saving ? AppTheme.darkCard : null,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: _saving
                          ? []
                          : [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                    ),
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _isEdit ? 'UPDATE PROJECT' : 'CREATE PROJECT',
                              style: GoogleFonts.outfit(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 4),
    child: Text(
      text,
      style: GoogleFonts.outfit(
        color: AppTheme.primary.withValues(alpha: 0.8),
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _field(TextEditingController ctrl, String hint, IconData icon) =>
      TextFormField(
        controller: ctrl,
        style: GoogleFonts.outfit(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.of(context)!.required : null,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.outfit(color: Colors.white24, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.white24, size: 20),
          fillColor: AppTheme.darkCard,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.darkCardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.darkCardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppTheme.primary.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
        ),
      );
}
