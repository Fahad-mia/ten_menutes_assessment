import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/demo/demo_options.dart';
import '../core/network/network_status.dart';
import '../core/theme/theme_controller.dart';
import '../features/notices/data/datasources/mock_notice_api.dart';
import '../features/notices/data/datasources/read_state_store.dart';
import '../features/notices/data/repositories/notice_repository_impl.dart';
import '../features/notices/domain/repositories/notice_repository.dart';
import '../features/notices/domain/usecases/notice_use_cases.dart';
import '../features/notices/presentation/controllers/notice_controller.dart';

/// Composition root: only here do concrete data and presentation layers meet.
Future<void> registerDependencies() async {
  final prefs = SharedPreferencesAsync();
  const themeKey = 'notice101.theme.v1';
  var theme = ThemeMode.system;
  try {
    final saved = await prefs.getString(themeKey);
    theme = ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  } catch (_) {
    // The app can still start; storage errors are surfaced by the repository.
  }
  final demo = DemoOptions();
  final http.Client client = MockNoticeApi(
    store: PreferencesReadStateStore(prefs),
    network: DeviceNetworkStatus(),
    options: demo,
  );
  Get.put<http.Client>(client, permanent: true);
  final repository = NoticeRepositoryImpl(client);
  Get.put<NoticeRepository>(repository, permanent: true);
  Get.put(NoticeController(
    getNotices: GetNotices(repository),
    markNoticeRead: MarkNoticeRead(repository),
    markAllNoticesRead: MarkAllNoticesRead(repository),
    demo: demo,
  ), permanent: true);
  Get.put(ThemeController(
    initial: theme,
    persist: (name) => prefs.setString(themeKey, name),
  ), permanent: true);
}
