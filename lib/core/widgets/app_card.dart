import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// Theme-aware enterprise card using [Material] as its surface so child
/// [ListTile] and [InkWell] widgets render ink splashes without framework assertions.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final bool elevated;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.borderColor,
    this.borderRadius = AppRadius.lg,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceColor = color ?? AppColors.surfaceOf(context);
    final outlineColor = borderColor ?? AppColors.borderOf(context);
    final radius = BorderRadius.circular(borderRadius);

    Widget content = Padding(
      padding: padding ?? AppSpacing.cardPadding,
      child: child,
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: content,
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated
            ? AppShadows.elevatedShadow(context)
            : AppShadows.cardShadow(context),
      ),
      child: Material(
        color: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: outlineColor, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}
