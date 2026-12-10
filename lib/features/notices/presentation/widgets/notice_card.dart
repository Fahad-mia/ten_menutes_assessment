import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice.dart';

String localizedDigits(String value, String languageCode) {
  if (languageCode != 'bn') return value;
  const bangla = '০১২৩৪৫৬৭৮৯';
  return value.replaceAllMapped(RegExp(r'[0-9]'), (match) => bangla[int.parse(match[0]!)]);
}

String localizedTime(BuildContext context, String value) {
  final parts = value.split(':');
  final hour = parts.isNotEmpty ? int.tryParse(parts.first) : null;
  final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
    return localizedDigits(value, context.locale.languageCode);
  }
  // The supplied data contains only time-of-day; do not invent dates/ages.
  final formatted = MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: hour, minute: minute),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return localizedDigits(formatted, context.locale.languageCode);
}

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.expanded,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final Notice notice;
  final bool expanded;
  final bool enabled;
  final VoidCallback onTap;

  IconData get _icon => switch (notice.category) {
        NoticeCategory.exams => Icons.assignment_outlined,
        NoticeCategory.classes => Icons.school_outlined,
        NoticeCategory.general => Icons.campaign_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final space = NoticeTokens.of(context);
    final language = context.locale.languageCode;
    final unread = !notice.isRead;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(space.radius),
      side: BorderSide(color: unread ? colors.primary.withValues(alpha: 0.42) : colors.outlineVariant),
    );
    return Material(
      color: unread ? space.unreadSurface : space.readSurface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              key: ValueKey('notice-${notice.id}'),
              onTap: enabled ? onTap : null,
              child: Padding(
                padding: EdgeInsets.all(space.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: space.iconBox,
                      height: space.iconBox,
                      decoration: BoxDecoration(
                        color: unread ? colors.primaryContainer : colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(space.md),
                      ),
                      child: Icon(_icon, color: unread ? colors.primary : colors.onSurfaceVariant),
                    ),
                    SizedBox(width: space.md),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notice.title(language), style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: unread ? FontWeight.w800 : FontWeight.w500,
                          color: unread ? colors.onSurface : colors.onSurfaceVariant,
                        )),
                        SizedBox(height: space.xs),
                        Wrap(
                          spacing: space.sm,
                          runSpacing: space.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(localizedTime(context, notice.publishedAt), style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                            Text('•', style: TextStyle(color: colors.onSurfaceVariant)),
                            Text(context.tr('category_${notice.category.name}'), style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                            if (notice.attachmentUrl != null) Icon(Icons.attach_file, size: 16, color: colors.onSurfaceVariant),
                          ],
                        ),
                        if (unread) ...[
                          SizedBox(height: space.xs),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.circle, size: 8, color: colors.primary),
                            SizedBox(width: space.xs),
                            Text(context.tr('new_label'), style: theme.textTheme.labelMedium?.copyWith(color: colors.primary, fontWeight: FontWeight.w800)),
                          ]),
                        ] else
                          Padding(
                            padding: EdgeInsets.only(top: space.xs),
                            child: Text(context.tr('read_label'), style: theme.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
                          ),
                      ],
                    )),
                    SizedBox(width: space.sm),
                    Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: colors.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: EdgeInsets.fromLTRB(space.lg, 0, space.lg, space.lg),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Divider(),
                      SizedBox(height: space.sm),
                      SelectableText(notice.body(language), style: theme.textTheme.bodyLarge?.copyWith(height: 1.55, color: colors.onSurface)),
                      if (notice.attachmentUrl != null) ...[
                        SizedBox(height: space.md),
                        ActionChip(
                          avatar: const Icon(Icons.attach_file, size: 18),
                          label: Text(context.tr('attachment')),
                          onPressed: () => _showAttachment(context),
                        ),
                      ],
                    ]),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Future<void> _showAttachment(BuildContext context) async {
    final url = notice.attachmentUrl!;
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.tr('attachment')),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(dialogContext.tr('attachment_demo')),
        SizedBox(height: NoticeTokens.of(dialogContext).sm),
        SelectableText(url),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(dialogContext.tr('close'))),
        FilledButton(onPressed: () async {
          try {
            await Clipboard.setData(ClipboardData(text: url));
          } catch (_) {
            return; // The selectable link remains available for manual copying.
          }
          if (dialogContext.mounted) Navigator.of(dialogContext).pop();
        }, child: Text(dialogContext.tr('copy_link'))),
      ],
    ));
  }
}
