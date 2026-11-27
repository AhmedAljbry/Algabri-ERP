import 'package:flutter/material.dart';
import '../theme/app_radius.dart';
import '../theme/financial_colors.dart';

/// Semantic status badge that always pairs an icon and label with color
/// so financial statuses are never communicated by color alone.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    this.compact = false,
  });

  factory StatusBadge.success(String label, {bool compact = false}) =>
      StatusBadge(
        label: label,
        color: FinancialColors.success,
        icon: Icons.check_circle_outline_rounded,
        compact: compact,
      );

  factory StatusBadge.expense(String label, {bool compact = false}) =>
      StatusBadge(
        label: label,
        color: FinancialColors.expense,
        icon: Icons.arrow_downward_rounded,
        compact: compact,
      );

  factory StatusBadge.revenue(String label, {bool compact = false}) =>
      StatusBadge(
        label: label,
        color: FinancialColors.revenue,
        icon: Icons.arrow_upward_rounded,
        compact: compact,
      );

  factory StatusBadge.warning(String label, {bool compact = false}) =>
      StatusBadge(
        label: label,
        color: FinancialColors.warning,
        icon: Icons.warning_amber_rounded,
        compact: compact,
      );

  factory StatusBadge.pending(String label, {bool compact = false}) =>
      StatusBadge(
        label: label,
        color: FinancialColors.pending,
        icon: Icons.schedule_rounded,
        compact: compact,
      );

  factory StatusBadge.info(String label, {bool compact = false}) => StatusBadge(
        label: label,
        color: FinancialColors.information,
        icon: Icons.info_outline_rounded,
        compact: compact,
      );

  @override
  Widget build(BuildContext context) {
    final fg = FinancialColors.foreground(context, color);
    final bg = FinancialColors.tint(context, color);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: fg.withValues(alpha: 0.28), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 13 : 15, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
