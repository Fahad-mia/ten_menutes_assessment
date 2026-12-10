import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class NoticeSkeleton extends StatelessWidget {
  const NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final space = NoticeTokens.of(context);
    final colors = Theme.of(context).colorScheme;
    Widget line(double fraction, double height) => FractionallySizedBox(
      widthFactor: fraction,
      alignment: AlignmentDirectional.centerStart,
      child: Container(height: height, decoration: BoxDecoration(color: space.skeleton, borderRadius: BorderRadius.circular(space.xs))),
    );
    return Semantics(
      label: context.tr('loading'),
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(color: space.unreadSurface, borderRadius: BorderRadius.circular(space.radius), border: Border.all(color: colors.outlineVariant)),
          child: Row(children: [
            Container(width: space.iconBox, height: space.iconBox, decoration: BoxDecoration(color: space.skeleton, borderRadius: BorderRadius.circular(space.md))),
            SizedBox(width: space.md),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              line(0.88, space.md), SizedBox(height: space.sm), line(0.55, space.sm), SizedBox(height: space.sm), line(0.25, space.sm),
            ])),
          ]),
        ),
      ),
    );
  }
}

class BoardMessage extends StatelessWidget {
  const BoardMessage({required this.icon, required this.title, required this.message, this.onRetry, super.key});

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final space = NoticeTokens.of(context);
    final error = onRetry != null;
    return Center(child: Padding(
      padding: EdgeInsets.all(space.xxl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: EdgeInsets.all(space.xl),
          decoration: BoxDecoration(shape: BoxShape.circle, color: error ? colors.errorContainer : colors.primaryContainer),
          child: Icon(icon, size: 36, color: error ? colors.onErrorContainer : colors.primary),
        ),
        SizedBox(height: space.lg),
        Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        SizedBox(height: space.sm),
        Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
        if (onRetry != null) ...[
          SizedBox(height: space.xl),
          FilledButton.icon(key: const ValueKey('retry-load'), onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(context.tr('retry'))),
        ],
      ]),
    ));
  }
}
