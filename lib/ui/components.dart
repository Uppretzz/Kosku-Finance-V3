import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../core/app_settings.dart';
import '../core/money.dart';

const Color ink = Color(0xFF111111);
const Color muted = Color(0xFF777777);
const Color incomeGreen = Color(0xFF16865B);
const Color expenseRed = Color(0xFFD64A4A);

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.color,
    this.border = true,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        final settings = AppSettings.instance;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final base = color ?? Theme.of(context).colorScheme.surface;
        final opacity = settings.surfaceGlassEnabled
            ? settings.surfaceTransparency
            : 0.0;
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: settings.surfaceGlassEnabled ? settings.surfaceBlur : 0,
              sigmaY: settings.surfaceGlassEnabled ? settings.surfaceBlur : 0,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                color: settings.surfaceGlassEnabled
                    ? base.withValues(
                        alpha: (0.92 - opacity).clamp(0.68, 0.96).toDouble(),
                      )
                    : base,
                borderRadius: BorderRadius.circular(radius),
                border: border
                    ? Border.all(
                        color: (isDark ? Colors.white : Colors.black)
                            .withValues(
                              alpha: settings.surfaceGlassEnabled
                                  ? 0.04 + settings.surfaceBorder * 0.12
                                  : 0.06,
                            ),
                      )
                    : null,
                gradient: settings.surfaceGlassEnabled
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(
                            alpha:
                                settings.surfaceReflection *
                                (isDark ? 0.06 : 0.14),
                          ),
                          base.withValues(alpha: 0.0),
                          base,
                        ],
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.14 : 0.035,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class GlassAction extends StatelessWidget {
  const GlassAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
    this.primary = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        final settings = AppSettings.instance;
        final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
        return ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: settings.buttonGlassEnabled ? settings.buttonBlur : 0,
              sigmaY: settings.buttonGlassEnabled ? settings.buttonBlur : 0,
            ),
            child: Material(
              color: primary
                  ? Theme.of(context).colorScheme.primary
                  : bg.withValues(
                      alpha: settings.buttonGlassEnabled
                          ? (1.0 - settings.buttonTransparency)
                                .clamp(0.25, 1.0)
                                .toDouble()
                          : 1,
                    ),
              child: InkWell(
                onTap: onTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 16,
                    vertical: compact ? 12 : 15,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: settings.buttonGlassEnabled
                            ? settings.buttonBorder * 0.25
                            : 0.04,
                      ),
                    ),
                    gradient: settings.buttonGlassEnabled
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(
                                alpha: settings.buttonReflection * 0.22,
                              ),
                              Colors.transparent,
                            ],
                          )
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: primary
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: primary
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      ?trailing,
    ],
  );
}

class MoneyText extends StatelessWidget {
  const MoneyText(this.value, {super.key, this.style, this.color});
  final num value;
  final TextStyle? style;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(
    Money.format(value),
    style:
        style ??
        Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: color,
        ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
    child: Column(
      children: [
        Icon(
          icon,
          size: 40,
          color: Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
        ),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class PagePadding extends StatelessWidget {
  const PagePadding({super.key, required this.child, this.bottom = 22});
  final Widget child;
  final double bottom;
  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(18, 14, 18, bottom),
      child: child,
    ),
  );
}

String monthKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}';
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
