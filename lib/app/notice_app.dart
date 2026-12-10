import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../features/notices/presentation/pages/notices_page.dart';

class NoticeApp extends StatefulWidget {
  const NoticeApp({super.key});

  @override
  State<NoticeApp> createState() => _NoticeAppState();
}

class _NoticeAppState extends State<NoticeApp> {
  final _router = GoRouter(routes: [
    GoRoute(path: '/', builder: (context, state) => const NoticesPage()),
  ], errorBuilder: (context, state) => const NoticesPage());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // EasyLocalization owns the locale. GetX owns feature and theme state.
    // Retain go_router from the brief; expanding a notice never navigates.
    final locale = context.locale;
    final supported = context.supportedLocales;
    final delegates = context.localizationDelegates;
    final themeController = Get.find<ThemeController>();
    return Obx(() => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeController.mode.value,
          locale: locale,
          supportedLocales: supported,
          localizationsDelegates: delegates,
          onGenerateTitle: (context) => context.tr('app_title'),
        ));
  }
}
