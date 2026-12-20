import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../data/budget_repository.dart';
import '../models/budget_line_model.dart';

/// Annual budgets (الموازنات التقديرية) with live budget-vs-actual tracking
/// for revenue and expense accounts.
class BudgetsScreen extends StatefulWidget {
  final String organizationId;
  final String baseCurrencyCode;

  const BudgetsScreen({
    super.key,
    required this.organizationId,
    required this.baseCurrencyCode,
  });

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  final BudgetRepository _repo = BudgetRepository();

  int _year = DateTime.now().year;
  List<BudgetLineModel> _lines = [];
  bool _isLoading = true;
  String _filter = 'ALL'; // ALL, REVENUE, EXPENSE, OVER

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final lines = await _repo.getBudgetLines(widget.organizationId, _year);
      if (!mounted) return;
      setState(() {
        _lines = lines;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _toast('تعذر تحميل الموازنة: $e', isError: true);
    }
  }

  void _toast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _money(int v) => AppFormatters.formatCurrency(
        v,
        currencySymbol: widget.baseCurrencyCode,
      );

  List<BudgetLineModel> get _visibleLines {
    switch (_filter) {
      case 'REVENUE':
        return _lines.where((l) => l.isRevenue).toList();
      case 'EXPENSE':
        return _lines.where((l) => !l.isRevenue).toList();
      case 'OVER':
        return _lines.where((l) => l.isOverBudget).toList();
      default:
        return _lines;
    }
  }

  /// Parses a user-typed major-unit amount ("1,250,000.50") into minor
  /// units without floating-point arithmetic.
  static int? parseMinorUnits(String input) {
    final cleaned = input.replaceAll(',', '').replaceAll(' ', '').trim();
    if (cleaned.isEmpty) return null;
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    final frac = (match.group(2) ?? '').padRight(2, '0');
    return whole * 100 + int.parse(frac);
  }

  static String _minorToInput(int minor) {
    final whole = minor ~/ 100;
    final frac = minor % 100;
    return frac == 0 ? '$whole' : '$whole.${frac.toString().padLeft(2, '0')}';
  }

  // ---------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------

  Future<void> _openEditor({BudgetLineModel? line}) async {
    final accounts = await _repo.getBudgetableAccounts(widget.organizationId);
    if (!mounted) return;
    if (accounts.isEmpty) {
      _toast('لا توجد حسابات إيرادات أو مصروفات في دليل الحسابات',
          isError: true);
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BudgetLineEditorSheet(
        repo: _repo,
        organizationId: widget.organizationId,
        currencyCode: widget.baseCurrencyCode,
        year: _year,
        accounts: accounts,
        line: line,
      ),
    );

    if (saved == true) {
      _toast('تم حفظ بند الموازنة');
      _load();
    }
  }

  Future<void> _confirmDelete(BudgetLineModel line) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف بند الموازنة'),
        content: Text(
            'هل تريد حذف موازنة "${line.accountNameAr}" لسنة ${line.fiscalYear}؟ لا يؤثر ذلك على القيود المحاسبية.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteBudget(line.id);
      _toast('تم حذف البند');
      _load();
    }
  }

  Future<void> _openToolsSheet() async {
    final result = await showModalBottomSheet<(String, int)>(
      context: context,
      backgroundColor: AppColors.surfaceOf(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BudgetToolsSheet(year: _year),
    );
    if (result == null) return;
    final (action, percent) = result;

    try {
      final count = action == 'ACTUALS'
          ? await _repo.generateFromActuals(
              organizationId: widget.organizationId,
              fromYear: _year - 1,
              toYear: _year,
              changePercent: percent,
            )
          : await _repo.copyYear(
              organizationId: widget.organizationId,
              fromYear: _year - 1,
              toYear: _year,
              changePercent: percent,
            );
      if (count == 0) {
        _toast('لا توجد بيانات في سنة ${_year - 1} لاستخدامها', isError: true);
      } else {
        _toast('تم إعداد $count بنداً لموازنة $_year');
      }
      _load();
    } catch (e) {
      _toast('تعذر تنفيذ العملية: $e', isError: true);
    }
  }

  // ---------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final summary = BudgetRepository.summarize(_lines);
    final rev = summary['REVENUE']!;
    final exp = summary['EXPENSE']!;
    final plannedProfit = rev.budget - exp.budget;
    final actualProfit = rev.actual - exp.actual;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        title: const Text('الموازنات التقديرية'),
        actions: [
          IconButton(
            tooltip: 'أدوات الإعداد',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openToolsSheet,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('بند موازنة'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            _buildYearSelector(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    title: 'الإيرادات',
                    summary: rev,
                    color: AppColors.success,
                    icon: Icons.trending_up_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryCard(
                    title: 'المصروفات',
                    summary: exp,
                    color: AppColors.danger,
                    icon: Icons.trending_down_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _profitCard(plannedProfit, actualProfit),
            const SizedBox(height: 16),
            _buildFilters(),
            const SizedBox(height: 10),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_visibleLines.isEmpty)
              _buildEmpty()
            else
              ..._visibleLines.map(_buildLineCard),
          ],
        ),
      ),
    );
  }

  Widget _buildYearSelector() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () {
              setState(() => _year--);
              _load();
            },
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'السنة المالية',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                Text(
                  '$_year',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryOf(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () {
              setState(() => _year++);
              _load();
            },
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required BudgetSummary summary,
    required Color color,
    required IconData icon,
  }) {
    final ratio = summary.ratio;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryOf(context))),
            ],
          ),
          const SizedBox(height: 10),
          _kv('المخطط', _money(summary.budget)),
          _kv('الفعلي', _money(summary.actual)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 7,
              color: color,
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(ratio * 100).toStringAsFixed(1)}% من المخطط',
            style: TextStyle(
                fontSize: 11, color: AppColors.textSecondaryOf(context)),
          ),
        ],
      ),
    );
  }

  Widget _profitCard(int planned, int actual) {
    final good = actual >= planned;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.insights_rounded, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Computed from budgeted lines only; unbudgeted expenses (e.g.
                // cost of goods) are not included, so say so in the title.
                const Text('صافي الربح (على بنود الموازنة فقط)',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Text('المخطط: ${_money(planned)}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                Text('الفعلي: ${_money(actual)}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (good ? AppColors.accentEmerald : AppColors.warning)
                  .withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  good ? Icons.check_circle_rounded : Icons.warning_rounded,
                  size: 16,
                  color: good ? AppColors.accentEmerald : AppColors.warning,
                ),
                const SizedBox(width: 4),
                Text(
                  good ? 'ضمن الهدف' : 'دون الهدف',
                  style: TextStyle(
                    color: good ? AppColors.accentEmerald : AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = {
      'ALL': 'الكل',
      'REVENUE': 'الإيرادات',
      'EXPENSE': 'المصروفات',
      'OVER': 'متجاوز للموازنة',
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.entries.map((e) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(e.value),
              selected: _filter == e.key,
              onSelected: (_) => setState(() => _filter = e.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.account_balance_wallet_outlined,
              size: 64, color: AppColors.textSecondaryOf(context)),
          const SizedBox(height: 12),
          Text(
            _lines.isEmpty
                ? 'لا توجد موازنة لسنة $_year بعد'
                : 'لا توجد بنود مطابقة للفلتر',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'أضف بنداً يدوياً أو استخدم أدوات الإعداد لتوليدها من السنة السابقة',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondaryOf(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildLineCard(BudgetLineModel line) {
    final Color statusColor;
    final String statusText;
    if (line.isRevenue) {
      statusColor = line.isTargetMet ? AppColors.success : AppColors.info;
      statusText = line.isTargetMet ? 'تحقق الهدف' : 'جارٍ التحقيق';
    } else if (line.isOverBudget) {
      statusColor = AppColors.danger;
      statusText = 'تجاوز الموازنة';
    } else if (line.usageRatio >= 0.85) {
      statusColor = AppColors.warning;
      statusText = 'قارب الحد';
    } else {
      statusColor = AppColors.success;
      statusText = 'ضمن الموازنة';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openEditor(line: line),
        onLongPress: () => _confirmDelete(line),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    line.isRevenue
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: line.isRevenue ? AppColors.success : AppColors.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${line.accountCode} - ${line.accountNameAr}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryOf(context),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _openEditor(line: line);
                      if (v == 'delete') _confirmDelete(line);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('تعديل')),
                      PopupMenuItem(value: 'delete', child: Text('حذف')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _kv('المخطط', _money(line.budgetAmount))),
                  Expanded(child: _kv('الفعلي', _money(line.actualAmount))),
                ],
              ),
              _kv(
                line.isRevenue ? 'المتبقي لتحقيق الهدف' : 'المتبقي المتاح',
                _money(line.remaining),
                valueColor: line.remaining < 0 && !line.isRevenue
                    ? AppColors.danger
                    : null,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: line.usageRatio.clamp(0.0, 1.0),
                  minHeight: 8,
                  color: statusColor,
                  backgroundColor: statusColor.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(line.usageRatio * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text('$k: ',
              style: TextStyle(
                  fontSize: 12, color: AppColors.textSecondaryOf(context))),
          Flexible(
            child: Text(
              v,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textPrimaryOf(context),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Add / edit form for one budget line. Owns its text controllers so they are
/// disposed only after the bottom sheet has fully closed.
class _BudgetLineEditorSheet extends StatefulWidget {
  final BudgetRepository repo;
  final String organizationId;
  final String currencyCode;
  final int year;
  final List<Map<String, Object?>> accounts;
  final BudgetLineModel? line;

  const _BudgetLineEditorSheet({
    required this.repo,
    required this.organizationId,
    required this.currencyCode,
    required this.year,
    required this.accounts,
    this.line,
  });

  @override
  State<_BudgetLineEditorSheet> createState() => _BudgetLineEditorSheetState();
}

class _BudgetLineEditorSheetState extends State<_BudgetLineEditorSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _notesCtrl;
  String? _accountId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final line = widget.line;
    _accountId = line?.accountId;
    _amountCtrl = TextEditingController(
      text: line == null
          ? ''
          : _BudgetsScreenState._minorToInput(line.budgetAmount),
    );
    _notesCtrl = TextEditingController(text: line?.notes ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = _BudgetsScreenState.parseMinorUnits(_amountCtrl.text);
    if (_accountId == null) {
      setState(() => _error = 'اختر الحساب');
      return;
    }
    if (amount == null) {
      setState(() => _error = 'أدخل مبلغاً صحيحاً');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repo.upsertBudget(
        organizationId: widget.organizationId,
        accountId: _accountId!,
        year: widget.year,
        amount: amount,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'تعذر الحفظ: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.line == null;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isNew ? 'إضافة بند موازنة ${widget.year}' : 'تعديل بند الموازنة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'الحساب (إيرادات / مصروفات)',
              border: OutlineInputBorder(),
            ),
            items: widget.accounts.map((a) {
              final isRev = a['account_type'] == 'REVENUE';
              return DropdownMenuItem<String>(
                value: a['id'] as String,
                child: Row(
                  children: [
                    Icon(
                      isRev
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 18,
                      color: isRev ? AppColors.success : AppColors.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${a['account_code']} - ${a['account_name_ar']}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged:
                isNew ? (v) => setState(() => _accountId = v) : null,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: 'المبلغ السنوي المخطط',
              suffixText: widget.currencyCode,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesCtrl,
            decoration: const InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
            label: const Text('حفظ'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

/// Year-preparation tools: returns (action, percent) or null.
class _BudgetToolsSheet extends StatefulWidget {
  final int year;

  const _BudgetToolsSheet({required this.year});

  @override
  State<_BudgetToolsSheet> createState() => _BudgetToolsSheetState();
}

class _BudgetToolsSheetState extends State<_BudgetToolsSheet> {
  final TextEditingController _percentCtrl = TextEditingController(text: '0');

  @override
  void dispose() {
    _percentCtrl.dispose();
    super.dispose();
  }

  void _pick(String action) {
    final percent = int.tryParse(_percentCtrl.text.trim()) ?? 0;
    Navigator.pop(context, (action, percent));
  }

  @override
  Widget build(BuildContext context) {
    final prev = widget.year - 1;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'أدوات إعداد موازنة ${widget.year}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _percentCtrl,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,3}')),
            ],
            decoration: const InputDecoration(
              labelText: 'نسبة التعديل % (مثال: 10 زيادة، -5 تخفيض)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          ListTile(
            leading:
                const Icon(Icons.auto_graph_rounded, color: AppColors.primary),
            title: Text('توليد من فعلي سنة $prev'),
            subtitle: const Text(
                'ينشئ بنود الموازنة من النتائج الفعلية المرحّلة للسنة السابقة'),
            onTap: () => _pick('ACTUALS'),
          ),
          ListTile(
            leading:
                const Icon(Icons.copy_all_rounded, color: AppColors.primary),
            title: Text('نسخ موازنة سنة $prev'),
            subtitle: const Text('ينسخ المبالغ المخططة للسنة السابقة'),
            onTap: () => _pick('COPY'),
          ),
        ],
      ),
    );
  }
}
