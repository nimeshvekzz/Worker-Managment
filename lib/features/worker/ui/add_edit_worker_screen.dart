import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/constants/constants.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class AddEditWorkerScreen extends StatefulWidget {
  final Worker? worker;
  const AddEditWorkerScreen({super.key, this.worker});

  @override
  State<AddEditWorkerScreen> createState() => _AddEditWorkerScreenState();
}

class _AddEditWorkerScreenState extends State<AddEditWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _wageCtrl = TextEditingController();
  String _jobType = AppConstants.jobTypes.first;
  String? _siteId;
  DateTime _joiningDate = DateTime.now();
  String? _photoPath;
  bool _saving = false;

  bool get _isEdit => widget.worker != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final w = widget.worker!;
      _nameCtrl.text = w.name;
      _phoneCtrl.text = w.phone;
      _wageCtrl.text = w.dailyWage.toStringAsFixed(0);
      _jobType = w.jobType;
      _siteId = w.siteId;
      _joiningDate = DateTime.tryParse(w.joiningDate) ?? DateTime.now();
      _photoPath = w.photoPath;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _wageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) setState(() => _photoPath = picked.path);
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: AppTheme.primary,
              ),
              title: Text(
                AppLocalizations.of(context)!.camera,
                style: GoogleFonts.outfit(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppTheme.primary,
              ),
              title: Text(
                AppLocalizations.of(context)!.gallery,
                style: GoogleFonts.outfit(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate,
      firstDate: DateTime(2000),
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
    if (picked != null) setState(() => _joiningDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final worker = Worker(
      id: _isEdit ? widget.worker!.id : '',
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      jobType: _jobType,
      dailyWage: double.parse(_wageCtrl.text.trim()),
      joiningDate: DateFormat('yyyy-MM-dd').format(_joiningDate),
      siteId: _siteId,
      photoPath: _photoPath,
    );
    try {
      if (_isEdit) {
        await context.read<WorkerProvider>().updateWorker(worker);
      } else {
        await context.read<WorkerProvider>().addWorker(worker);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? AppLocalizations.of(context)!.workerUpdated : AppLocalizations.of(context)!.workerAdded,
            style: GoogleFonts.outfit(),
          ),
          backgroundColor: AppTheme.success,
        ),
      );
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
    final sites = context.watch<SiteProvider>().sites;

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            _isEdit ? AppLocalizations.of(context)!.editWorker.toUpperCase() : AppLocalizations.of(context)!.newRegistration.toUpperCase(),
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
                  // Photo picker area
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _showPhotoOptions,
                          child: Hero(
                            tag: widget.worker == null
                                ? 'add_worker_hero'
                                : 'edit_worker_${widget.worker!.id}',
                            child: Stack(
                              children: [
                                Container(
                                  width: 110,
                                  height: 110,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppTheme.fadedGradient(0.1),
                                    border: Border.all(
                                      color: AppTheme.primary.withValues(
                                        alpha: 0.3,
                                      ),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                      BoxShadow(
                                        color: AppTheme.primary.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 30,
                                        spreadRadius: -5,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(55),
                                    child:
                                        !kIsWeb &&
                                            _photoPath != null &&
                                            File(_photoPath!).existsSync()
                                        ? Image.file(
                                            File(_photoPath!),
                                            fit: BoxFit.cover,
                                          )
                                        : Center(
                                            child: Icon(
                                              Icons.person_rounded,
                                              size: 55,
                                              color: AppTheme.primary
                                                  .withValues(alpha: 0.5),
                                            ),
                                          ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 2,
                                  right: 2,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppTheme.darkBg,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.primary.withValues(
                                            alpha: 0.4,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          (_photoPath == null
                                  ? AppLocalizations.of(context)!.tapToUpload
                                  : AppLocalizations.of(context)!.tapToChange)
                              .toUpperCase(),
                          style: GoogleFonts.outfit(
                            color: AppTheme.primary.withValues(alpha: 0.8),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  _label(AppLocalizations.of(context)!.fullName.toUpperCase()),
                  _field(
                    controller: _nameCtrl,
                    hint: 'e.g., Ramesh Patel',
                    icon: Icons.person_outline_rounded,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? AppLocalizations.of(context)!.required : null,
                  ),
                  const SizedBox(height: 24),
                  _label(AppLocalizations.of(context)!.phoneNumberHint.toUpperCase()),
                  _field(
                    controller: _phoneCtrl,
                    hint: 'e.g., 9876543210',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? AppLocalizations.of(context)!.required : null,
                  ),
                  const SizedBox(height: 24),
                  _label(AppLocalizations.of(context)!.designation.toUpperCase()),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _jobType,
                        dropdownColor: AppTheme.darkCard,
                        icon: const Icon(
                          Icons.expand_more_rounded,
                          color: Colors.white24,
                        ),
                        isExpanded: true,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        hint: Row(
                          children: [
                            const Icon(
                              Icons.work_outline_rounded,
                              color: Colors.white24,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              AppLocalizations.of(context)!.selectDesignation,
                              style: GoogleFonts.outfit(
                                color: Colors.white24,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        items: AppConstants.jobTypes
                            .map(
                              (j) => DropdownMenuItem(
                                value: j,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.work_outline_rounded,
                                      color: Colors.white24,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(j),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _jobType = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _label(AppLocalizations.of(context)!.dailyWageLabel.toUpperCase()),
                  _field(
                    controller: _wageCtrl,
                    hint: 'e.g., 700',
                    icon: Icons.currency_rupee_rounded,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return AppLocalizations.of(context)!.required;
                      if (double.tryParse(v.trim()) == null) {
                        return AppLocalizations.of(context)!.enterValidAmount;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _label(AppLocalizations.of(context)!.joiningDateLabel.toUpperCase()),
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
                            DateFormat(
                              'EEEE, d MMMM yyyy',
                            ).format(_joiningDate),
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
                  const SizedBox(height: 24),
                  _label(AppLocalizations.of(context)!.assignedSite.toUpperCase()),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.darkCardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: sites.any((s) => s.id == _siteId)
                            ? _siteId
                            : null,
                        dropdownColor: AppTheme.darkCard,
                        icon: const Icon(
                          Icons.expand_more_rounded,
                          color: Colors.white24,
                        ),
                        isExpanded: true,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        hint: Row(
                          children: [
                            const Icon(
                              Icons.location_city_rounded,
                              color: Colors.white24,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              AppLocalizations.of(context)!.chooseSiteOptional,
                              style: GoogleFonts.outfit(
                                color: Colors.white24,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        items: [
                          DropdownMenuItem<String>(
                            value: null,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_city_rounded,
                                  color: Colors.transparent,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  AppLocalizations.of(context)!.notAssigned,
                                  style: GoogleFonts.outfit(
                                    color: Colors.white38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...sites.map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_city_rounded,
                                    color: Colors.white24,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(s.name),
                                ],
                              ),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _siteId = v),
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
                              _isEdit ? AppLocalizations.of(context)!.updateDetails.toUpperCase() : AppLocalizations.of(context)!.registerWorker.toUpperCase(),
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

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    style: GoogleFonts.outfit(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    validator: validator,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.white24, size: 20),
      fillColor: AppTheme.darkCard,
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
