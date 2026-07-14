import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF3EEFF);
  static const cream = Color(0xFFFAF7F2);
  static const primary = Color(0xFF6B4FD4);
  static const primaryLight = Color(0xFFB8A4FF);
  static const headerStart = Color(0xFF6B4FD4);
  static const headerEnd = Color(0xFF8B6FE8);
  static const card = Colors.white;
  static const textPrimary = Color(0xFF1E1A2E);
  static const textSecondary = Color(0xFF8A8499);
  static const tileBg = Color(0xFFEEF0FA);
}

class AppRadius {
  static const double card = 24;
  static const double button = 18;
  static const double small = 14;
}

class AppSpacing {
  static const double screen = 16;
  static const double cardGap = 14;
  static const double sectionGap = 20;
}

class CapsLabel extends StatelessWidget {
  const CapsLabel({
    super.key,
    required this.text,
    this.color = AppColors.primary,
    this.fontSize = 11,
  });

  final String text;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: 0.8,
      ),
    );
  }
}

class RoundedCard extends StatelessWidget {
  const RoundedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    this.size = 44,
    this.fontSize = 22,
    this.backgroundColor,
  });

  final String emoji;
  final double size;
  final double fontSize;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: fontSize)),
    );
  }
}
class RoleButton extends StatelessWidget {
  const RoleButton({
    required this.emoji,
    required this.label,
    required this.subtitle,
    required this.isPrimary,
    required this.onPressed,
  });

  final String emoji;
  final String label;
  final String subtitle;
  final bool isPrimary;
  final VoidCallback onPressed;


  @override
  Widget build(BuildContext context) {
    return Material(
      color: isPrimary ? AppColors.primary : AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      elevation: isPrimary ? 4 : 0,
      shadowColor: AppColors.primary.withOpacity(0.35),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: isPrimary
                ? null
                : Border.all(
                    color: AppColors.primaryLight.withOpacity(0.4),
                  ),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color:
                                isPrimary ? Colors.white : AppColors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isPrimary
                                ? Colors.white.withOpacity(0.85)
                                : AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: isPrimary
                    ? Colors.white.withOpacity(0.8)
                    : AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class CardHeader extends StatelessWidget {
  const CardHeader({
    super.key,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.titleColor = AppColors.primary,
    this.emojiBackground,
  });

  final String emoji;
  final String title;
  final String? subtitle;
  final Color titleColor;
  final Color? emojiBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Row(
      children: [
        EmojiBadge(
          emoji: emoji,
          backgroundColor: emojiBackground,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.titleMedium?.copyWith(color: titleColor),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: theme.bodyMedium),
              ],
            ],
          ),
        ),
      ],
    );
  }
}