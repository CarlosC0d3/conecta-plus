import 'package:flutter/material.dart';
import '../theme/mobile_theme.dart';

class InitialAvatar extends StatelessWidget {
  const InitialAvatar({super.key, required this.name, required this.size, this.imageUrl});

  final String name;
  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.startsWith('http')) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsWidget(),
        ),
      );
    }
    return _initialsWidget();
  }

  Widget _initialsWidget() {
    final initials = name.trim().split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: MobileColors.mint,
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: TextStyle(
          color: MobileColors.deepTeal,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class ValueTags extends StatelessWidget {
  const ValueTags({super.key, required this.label, required this.values});

  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: MobileColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: values
                .map((value) => Chip(
                      label: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: MobileColors.mint,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: MobileColors.ink,
          ),
        ),
      );
}

class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
    this.backgroundColor,
  });

  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => ElevatedButton(
        style: backgroundColor != null
            ? ElevatedButton.styleFrom(backgroundColor: backgroundColor)
            : null,
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
            : Text(label),
      );
}

class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MobileColors.danger.withAlpha(25),
          border: Border.all(color: MobileColors.danger.withAlpha(100)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: MobileColors.danger, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: MobileColors.danger, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      );
}

class NoticeText extends StatelessWidget {
  const NoticeText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: MobileColors.mint,
          border: Border.all(color: MobileColors.teal.withAlpha(100)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded, color: MobileColors.teal, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: MobileColors.deepTeal, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
      );
}

class LoadingList extends StatelessWidget {
  const LoadingList({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
}

class ScrollableMessage extends StatelessWidget {
  const ScrollableMessage({
    super.key,
    this.icon,
    this.title,
    required this.message,
    this.action,
  });

  final IconData? icon;
  final String? title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) Icon(icon, size: 52, color: MobileColors.teal),
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Text(
                        title!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MobileColors.muted, fontSize: 15, height: 1.45),
                  ),
                  if (action != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: action!,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}

final outlineButtonStyle = OutlinedButton.styleFrom(
  foregroundColor: MobileColors.teal,
  minimumSize: const Size.fromHeight(52),
  side: const BorderSide(color: MobileColors.line),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(fontWeight: FontWeight.w700),
);

class StepLabel extends StatelessWidget {
  const StepLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: MobileColors.teal,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      );
}

class AccessibleSectionTitle extends StatelessWidget {
  const AccessibleSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: MobileColors.teal, size: 22),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: MobileColors.ink,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: MobileColors.muted,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
        ],
      );
}

