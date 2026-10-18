import 'package:flutter/material.dart';

/// A card that shows an icon, a primary line, and a secondary line.
/// Mirrors `.card` (filled) and `.card.o` (outlined) from the HTML mockup.
///
/// Used for ride items, bike items, service log entries, etc.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.outlined = false,
    this.trailing,
  });

  /// Main label shown in bold.
  final String title;

  /// Secondary info shown below [title].
  final String subtitle;

  /// Icon shown inside the coloured avatar circle.
  final IconData icon;

  /// When `true` renders an outlined card instead of the tonal filled card.
  final bool outlined;

  /// Optional widget placed at the trailing end (e.g. favourite star).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final avatarBg =
        outlined ? colorScheme.surface : colorScheme.primaryContainer;
    final avatarFg =
        outlined ? colorScheme.primary : colorScheme.onPrimaryContainer;
    final cardBg =
        outlined ? colorScheme.surface : colorScheme.secondaryContainer;
    final border = outlined
        ? Border.all(color: colorScheme.outlineVariant)
        : const Border.fromBorderSide(BorderSide.none);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: border,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Avatar circle
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: avatarFg),
          ),
          const SizedBox(width: 16),
          // Text block
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
