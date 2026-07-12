import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

final appCurrency =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

/// Soft-shadowed, bordered container. Optional tap ripple and gradient.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final bool border;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.gradient,
    this.border = true,
  });

  @override
  Widget build(BuildContext context) {
    final deco = BoxDecoration(
      color: gradient == null ? (color ?? AppColors.surface) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(AppDecor.radius),
      border: border && gradient == null
          ? Border.all(color: AppColors.outline)
          : null,
      boxShadow: AppDecor.softShadow,
    );
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
    if (onTap == null) return Container(decoration: deco, child: content);
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: deco,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDecor.radius),
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }
}

/// Colour-tinted rounded square holding an icon.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double padding;
  const IconBadge(this.icon,
      {super.key, this.color = AppColors.primary, this.size = 22, this.padding = 10});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}

/// Small uppercase section label.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Row(
        children: [
          Text(text.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Month pill with prev / next chevrons.
class MonthNavigator extends StatelessWidget {
  final DateTime month;
  final ValueChanged<int> onDelta;
  const MonthNavigator({super.key, required this.month, required this.onDelta});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDecor.radiusSm),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _navBtn(Icons.chevron_left_rounded, () => onDelta(-1)),
            Text(DateFormat('MMMM yyyy').format(month),
                style: Theme.of(context).textTheme.titleMedium),
            _navBtn(Icons.chevron_right_rounded, () => onDelta(1)),
          ],
        ),
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) => IconButton(
        icon: Icon(icon, color: AppColors.muted),
        onPressed: onTap,
        splashRadius: 22,
      );
}

/// Centered empty / zero-state.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  const EmptyState({super.key, required this.icon, required this.title, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Label / value row used inside summary cards.
class MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;
  const MetricRow(this.label, this.value,
      {super.key, this.bold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final onHero = valueColor == null && bold;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: bold ? 15 : 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: valueColor != null ? AppColors.muted : null,
              )),
          Text(value,
              style: TextStyle(
                fontSize: bold ? 17 : 14.5,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                color: valueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              )),
        ],
      ),
    );
  }
}

/// Two-stat header strip: count on the left, total on the right.
class SummaryStrip extends StatelessWidget {
  final String count;
  final String totalLabel;
  final String total;
  final Color totalColor;
  const SummaryStrip({
    super.key,
    required this.count,
    required this.totalLabel,
    required this.total,
    this.totalColor = AppColors.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(count, style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            Text('$totalLabel  ',
                style: Theme.of(context).textTheme.bodySmall),
            Text(total,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: totalColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
          ],
        ),
      ),
    );
  }
}

/// Rich list item: icon badge + title + subtitle + trailing amount.
class EntryTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final String? amount;
  final Color? amountColor;
  final VoidCallback? onTap;
  final Widget? trailing;
  const EntryTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.amount,
    this.amountColor,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          IconBadge(icon, color: color, size: 20, padding: 9),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (amount != null)
            Text(amount!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: amountColor ?? AppColors.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ─── Form building blocks ───────────────────────────────────────────────────

class FieldLabel extends StatelessWidget {
  final String label;
  final bool required;
  const FieldLabel(this.label, {super.key, this.required = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7, left: 2),
      child: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(
              color: AppColors.ink, fontSize: 13.5, fontWeight: FontWeight.w600),
          children: required
              ? const [
                  TextSpan(
                      text: '  *',
                      style: TextStyle(color: AppColors.expense))
                ]
              : null,
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool required;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.required = false,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: required),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class AppDropdownField<T> extends StatelessWidget {
  final String label;
  final bool required;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final String? hint;
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.required = false,
    this.validator,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: required),
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          validator: validator,
          isExpanded: true,
          icon: const Icon(Icons.expand_more_rounded, color: AppColors.muted),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class AppDateField extends StatelessWidget {
  final String label;
  final DateTime value;
  final VoidCallback onTap;
  const AppDateField(
      {super.key, required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDecor.radiusSm),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDecor.radiusSm),
              border: Border.all(color: AppColors.outlineStrong),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_outlined, size: 20, color: AppColors.muted),
                const SizedBox(width: 12),
                Text(DateFormat('dd MMM yyyy').format(value),
                    style: Theme.of(context).textTheme.bodyLarge),
                const Spacer(),
                const Icon(Icons.edit_calendar_outlined,
                    size: 18, color: AppColors.faint),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Standard confirm-delete dialog. Returns true if confirmed.
Future<bool> confirmDelete(BuildContext context,
    {required String title, String message = 'This cannot be undone.'}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.expense, minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return res == true;
}
