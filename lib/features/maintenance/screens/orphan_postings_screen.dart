import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../data/orphan_posting_repository.dart';

/// Lists invoices / vouchers that are POSTED but have no journal entry and
/// lets the user fix the safe ones, one at a time, after an explicit
/// confirmation. Nothing changes without a tap on "إصلاح" and a confirmation.
class OrphanPostingsScreen extends StatefulWidget {
  final String organizationId;

  const OrphanPostingsScreen({super.key, required this.organizationId});

  @override
  State<OrphanPostingsScreen> createState() => _OrphanPostingsScreenState();
}

class _OrphanPostingsScreenState extends State<OrphanPostingsScreen> {
  final OrphanPostingRepository _repo = OrphanPostingRepository();

  List<OrphanPosting> _items = [];
  bool _isLoading = true;
  String? _busyId;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final items = await _repo.findOrphans(widget.organizationId);
      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'تعذر فحص العمليات: $e';
        _isLoading = false;
      });
    }
  }

  String _money(int minor) {
    final neg = minor < 0;
    final v = minor.abs();
    final whole = (v ~/ 100).toString();
    final frac = (v % 100).toString().padLeft(2, '0');
    return '${neg ? '-' : ''}$whole.$frac';
  }

  Future<AccountChoice?> _pickAccount(OrphanPosting item) async {
    final choices =
        await _repo.candidateAccounts(item.id, widget.organizationId);
    if (!mounted) return null;
    if (choices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('لا يوجد حساب فرعي مناسب. أنشئ حساباً فرعياً أولاً.')));
      return null;
    }
    return showDialog<AccountChoice>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: SimpleDialog(
          title: const Text('اختر الحساب الفرعي لبنود الفاتورة'),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'بنود هذه الفاتورة على حساب رئيسي لا يقبل الترحيل. '
                'سيُحفظ الحساب الذي تختاره على البنود فقط، ولا تتغير المبالغ.',
                style: TextStyle(height: 1.5),
              ),
            ),
            for (final c in choices)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, c),
                child: Text('${c.code} - ${c.nameAr}'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndRepair(OrphanPosting item) async {
    AccountChoice? chosen;
    if (item.needsAccountChoice) {
      chosen = await _pickAccount(item);
      if (chosen == null || !mounted) return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الإصلاح'),
          content: Text(
            '${item.typeLabel} رقم ${item.number}\n'
            'المبلغ: ${_money(item.amount)}\n\n'
            '${chosen != null ? 'سيُحفظ الحساب (${chosen.code} - ${chosen.nameAr}) على بنود الفاتورة.\n' : ''}'
            'سيُنشأ القيد المحاسبي الناقص فقط ويُربط بالعملية.\n'
            'لن يُحذف أو يتغير أي مبلغ آخر، ولن تتغير المدفوعات.\n'
            'إذا فشل الإصلاح تعود العملية كما كانت.',
            style: const TextStyle(height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('إصلاح الآن'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busyId = item.id);
    try {
      if (item.isInvoice) {
        await _repo.repairInvoice(item.id, widget.organizationId,
            replacementAccountId: chosen?.id);
      } else {
        await _repo.repairPayment(item.id, widget.organizationId);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إنشاء القيد الناقص للعملية ${item.number}'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'تعذر الإصلاح وعادت العملية كما كانت: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إصلاح العمليات بلا قيد محاسبي'),
          actions: [
            IconButton(
              tooltip: 'إعادة الفحص',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _isLoading ? null : _load,
            ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_loadError!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_rounded, size: 56, color: AppColors.success),
              const SizedBox(height: 12),
              const Text(
                'لا توجد عمليات تحتاج إصلاحاً',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'كل الفواتير والسندات المرحّلة لها قيد محاسبي سليم.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Text(
            'هذه عمليات حُفظت كمرحّلة لكن بدون قيد محاسبي، بسبب خلل قديم. '
            'لا تظهر مبالغها في الميزان والتقارير حتى يُنشأ لها قيد. '
            'لا يتغير شيء إلا بعد أن تضغط «إصلاح» وتؤكد.',
            style: TextStyle(
                height: 1.5, color: AppColors.textSecondaryOf(context)),
          ),
        ),
        const SizedBox(height: 12),
        for (final item in _items) ...[
          _buildItem(item),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildItem(OrphanPosting item) {
    final busy = _busyId == item.id;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.typeLabel} • ${item.number}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Text(
                _money(item.amount),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${item.date}${item.partyName != null ? ' • ${item.partyName}' : ''}',
            style: TextStyle(color: AppColors.textSecondaryOf(context)),
          ),
          const SizedBox(height: 8),
          Text(item.reason, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 10),
          if (item.repairable)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: _busyId != null ? null : () => _confirmAndRepair(item),
                icon: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.build_rounded, size: 18),
                label: const Text('إصلاح'),
              ),
            )
          else
            Row(
              children: [
                Icon(Icons.pan_tool_rounded,
                    size: 18, color: AppColors.warning),
                const SizedBox(width: 6),
                const Text('مراجعة يدوية',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
        ],
      ),
    );
  }
}
