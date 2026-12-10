import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'app/app_dependencies.dart';
import 'app/notice_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await registerDependencies();
  runApp(EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('bn')],
    fallbackLocale: const Locale('en'),
    path: 'assets/translations',
    useOnlyLangCode: true,
    saveLocale: true,
    child: const NoticeApp(),
  ));
}
