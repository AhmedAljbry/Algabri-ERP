import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../models/party_model.dart';

/// Card displaying party (Customer/Supplier) summary information.
class PartyCard extends StatelessWidget {
  final PartyModel party;
  final String baseCurrencyCode;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;

  const PartyCard({
    super.key,
    required this.party,
    required this.baseCurrencyCode,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
  });

  String _formatMoney(int amountMinor) {
    final double val = amountMinor / 100.0;
    return val.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final bool isCustomer = party.partyType == 'CUSTOMER';
    final bool isBoth = party.partyType == 'BOTH';

    final Color typeColor = isBoth
        ? const Color(0xFF7C3AED)
        : (isCustomer ? const Color(0xFF2563EB) : const Color(0xFFD97706));

    final Color typeBgColor = isBoth
        ? const Color(0xFFF5F3FF)
        : (isCustomer ? const Color(0xFFEFF6FF) : const Color(0xFFFFFBEB));

    final balanceVal = party.balanceBase;
    final bool hasBalance = balanceVal != 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: party.isActive
              ? AppColors.borderOf(context)
              : AppColors.borderOf(context).withValues(alpha: 0.5),
        ),
        boxShadow: party.isActive ? AppTheme.cardShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Name, Code & Popup Menu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: typeBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isBoth
                            ? Icons.swap_horiz_rounded
                            : (isCustomer
                                ? Icons.person_rounded
                                : Icons.storefront_rounded),
                        color: typeColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name & Code
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  party.nameAr,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                    color: party.isActive
                                        ? AppColors.textPrimaryOf(context)
                                        : AppColors.textSecondaryOf(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (!party.isActive) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'مؤرشف',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            party.code,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryOf(context),
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Type Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: typeBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        party.typeLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: typeColor,
                        ),
                      ),
                    ),
                    // Actions Menu
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.textSecondaryOf(context),
                        size: 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (val) {
                        switch (val) {
                          case 'edit':
                            onEdit();
                            break;
                          case 'toggle':
                            onToggleActive();
                            break;
                          case 'delete':
                            onDelete();
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined,
                                  size: 18, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text('تعديل البيانات'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'toggle',
                          child: Row(
                            children: [
                              Icon(
                                party.isActive
                                    ? Icons.archive_outlined
                                    : Icons.unarchive_outlined,
                                size: 18,
                                color: AppColors.textSecondaryOf(context),
                              ),
                              SizedBox(width: 8),
                              Text(party.isActive ? 'أرشفة' : 'إلغاء الأرشفة'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded,
                                  size: 18, color: AppColors.danger),
                              SizedBox(width: 8),
                              Text(
                                'حذف',
                                style: TextStyle(color: AppColors.danger),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: AppColors.borderOf(context)),
                const SizedBox(height: 12),
                // Contact info & Balance row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Phone / Contact
                    if (party.phone != null && party.phone!.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 14,
                            color: AppColors.textSecondaryOf(context),
                          ),
                          const SizedBox(width: 4),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              party.phone!,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        'لا يوجد هاتف مسجل',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                    // Net Balance
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isCustomer
                              ? 'الرصيد المدين (لنا):'
                              : 'الرصيد الدائن (علينا):',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              _formatMoney(balanceVal.abs()),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: !hasBalance
                                    ? AppColors.textPrimaryOf(context)
                                    : (balanceVal > 0
                                        ? AppColors.primary
                                        : AppColors.danger),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              baseCurrencyCode,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
