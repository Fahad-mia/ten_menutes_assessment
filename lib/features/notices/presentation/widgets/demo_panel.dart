import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/notice_controller.dart';

Future<void> showDemoPanel(BuildContext context, NoticeController controller) async {
  final reload = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final space = NoticeTokens.of(sheetContext);
      final demo = controller.demo;
      return SafeArea(child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(space.lg, 0, space.lg, space.xl),
        child: Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(sheetContext.tr('demo_title'), style: Theme.of(sheetContext).textTheme.titleLarge),
            SizedBox(height: space.sm),
            Text(sheetContext.tr('demo_description')),
            SwitchListTile(
              key: const ValueKey('fail-next-load'),
              contentPadding: EdgeInsets.zero,
              title: Text(sheetContext.tr('fail_next_load')),
              value: demo.failNextLoad.value,
              onChanged: (value) => demo.failNextLoad.value = value,
            ),
            SwitchListTile(
              key: const ValueKey('fail-next-save'),
              contentPadding: EdgeInsets.zero,
              title: Text(sheetContext.tr('fail_next_save')),
              value: demo.failNextSave.value,
              onChanged: (value) => demo.failNextSave.value = value,
            ),
            SwitchListTile(
              key: const ValueKey('empty-response'),
              contentPadding: EdgeInsets.zero,
              title: Text(sheetContext.tr('empty_response')),
              value: demo.emptyResponse.value,
              onChanged: (value) => demo.emptyResponse.value = value,
            ),
            SwitchListTile(
              key: const ValueKey('force-offline'),
              contentPadding: EdgeInsets.zero,
              title: Text(sheetContext.tr('force_offline')),
              value: demo.forceOffline.value,
              onChanged: (value) => demo.forceOffline.value = value,
            ),
            SizedBox(height: space.md),
            FilledButton(onPressed: () => Navigator.of(sheetContext).pop(true), child: Text(sheetContext.tr('reload'))),
            TextButton(onPressed: () => Navigator.of(sheetContext).pop(false), child: Text(sheetContext.tr('done'))),
          ],
        )),
      ));
    },
  );
  if (reload == true) await controller.load();
}
