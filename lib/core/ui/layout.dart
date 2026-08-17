import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import 'islamic_patterns.dart';

/// Section heading with an optional trailing action.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 18, color: c.primary), Gap.w8],
          Text(
            title,
            style: AppFonts.ui(size: 17, weight: FontWeight.w800, color: c.ink),
          ),
          const Spacer(),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Page scaffold with an emerald patterned header that scrolls away.
///
/// Every secondary screen uses this so navigation feels like one product.
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.actions,
    this.headerChild,
    this.expandedHeight = 132,
    this.floatingActionButton,
  });

  final String title;
  final String? subtitle;
  final List<Widget> slivers;
  final List<Widget>? actions;

  /// Extra content pinned inside the header, below the title.
  final Widget? headerChild;
  final double expandedHeight;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: expandedHeight,
            backgroundColor: c.heroBottom,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: actions,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radii.xl),
            ),
            flexibleSpace: HeroSurface(
              gradient: c.heroGradient,
              borderRadius: const BorderRadius.vertical(bottom: Radii.xl),
              child: FlexibleSpaceBar(
                titlePadding: const EdgeInsetsDirectional.only(
                  start: 56,
                  end: 56,
                  bottom: 14,
                ),
                centerTitle: true,
                title: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.ui(
                        size: 17,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.ui(
                          size: 11,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                  ],
                ),
                background: headerChild == null
                    ? null
                    : SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Gap.lg,
                            Gap.xxl,
                            Gap.lg,
                            52,
                          ),
                          child: headerChild,
                        ),
                      ),
              ),
            ),
          ),
          ...slivers,
        ],
      ),
    );
  }
}

/// Friendly placeholder for empty lists and unavailable sensors.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Gap.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: c.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: c.primary),
            ),
            Gap.h24,
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppFonts.ui(
                size: 17,
                weight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            if (message != null) ...[
              Gap.h8,
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppFonts.ui(size: 14, color: c.inkMuted, height: 1.6),
              ),
            ],
            if (action != null) ...[Gap.h24, action!],
          ],
        ),
      ),
    );
  }
}

/// Centred loading spinner sized for sliver bodies.
class LoadingSliver extends StatelessWidget {
  const LoadingSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(child: CircularProgressIndicator(color: context.c.primary)),
    );
  }
}
