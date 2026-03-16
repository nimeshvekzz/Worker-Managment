import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_construction_worker_management_system/features/worker/models/worker.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/salary/logic/advance_provider.dart';
import 'package:smart_construction_worker_management_system/features/salary/models/advance.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/core/widgets/premium_background.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

class AddAdvanceScreen extends StatefulWidget {
  final Worker? preselectedWorker;
  const AddAdvanceScreen({super.key, this.preselectedWorker});

  @override
  State<AddAdvanceScreen> createState() => _AddAdvanceScreenState();
}

class _AddAdvanceScreenState extends State<AddAdvanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  String? _workerId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedWorker != null) {
      _workerId = widget.preselectedWorker!.id;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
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
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _workerId == null) {
      if (_workerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.pleaseSelectWorker),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
      return;
    }

    setState(() => _saving = true);
    final advance = Advance(
      id: '', // Will be generated in provider
      workerId: _workerId!,
      amount: double.parse(_amountCtrl.text.trim()),
      date: DateFormat('yyyy-MM-dd').format(_date),
      reason: _reasonCtrl.text.trim(),
    );

    try {
      await context.read<AdvanceProvider>().addAdvance(advance);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.error}: ${e.toString()}'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final workers = context.watch<WorkerProvider>().workers;

    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.recordAdvance.toUpperCase(),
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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(AppLocalizations.of(context)!.selectWorkerLabel.toUpperCase()),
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
                      value: _workerId,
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
                            Icons.person_outline_rounded,
                            color: Colors.white24,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            AppLocalizations.of(context)!.selectAWorker,
                            style: GoogleFonts.outfit(
                              color: Colors.white24,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      items: workers
                          .map(
                            (w) => DropdownMenuItem(
                              value: w.id,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline_rounded,
                                    color: Colors.white24,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(w.name),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _workerId = v),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _label(AppLocalizations.of(context)!.advanceAmountLabel.toUpperCase()),
                _field(
                  controller: _amountCtrl,
                  hint: AppLocalizations.of(context)!.amountExample,
                  icon: Icons.currency_rupee_rounded,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return AppLocalizations.of(context)!.required;
                    if (double.tryParse(v.trim()) == null) {
                      return AppLocalizations.of(context)!.invalidAmount;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _label(AppLocalizations.of(context)!.date.toUpperCase()),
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
                          DateFormat('EEEE, d MMMM yyyy').format(_date),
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
                _label(AppLocalizations.of(context)!.reasonOptional.toUpperCase()),
                _field(
                  controller: _reasonCtrl,
                  hint: AppLocalizations.of(context)!.reasonExample,
                  icon: Icons.notes_rounded,
                  maxLines: 3,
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
                            AppLocalizations.of(context)!.recordAdvanceLabel.toUpperCase(),
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ],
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
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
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
