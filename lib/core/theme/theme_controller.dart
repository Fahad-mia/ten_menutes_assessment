import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeController extends GetxController {
  ThemeController({required ThemeMode initial, required this.persist})
      : mode = initial.obs;

  final Rx<ThemeMode> mode;
  final Future<void> Function(String) persist;

  Future<void> change(ThemeMode value) async {
    mode.value = value;
    try {
      await persist(value.name);
    } catch (_) {
      // The selected theme still works for this session.
    }
  }
}
