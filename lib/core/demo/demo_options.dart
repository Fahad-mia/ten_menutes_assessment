import 'package:get/get.dart';

/// Deterministic failure injection; no random failures and no actual server.
class DemoOptions {
  final failNextLoad = false.obs;
  final failNextSave = false.obs;
  final emptyResponse = false.obs;
  final forceOffline = false.obs;

  bool consumeLoadFailure() {
    final value = failNextLoad.value;
    failNextLoad.value = false;
    return value;
  }

  bool consumeSaveFailure() {
    final value = failNextSave.value;
    failNextSave.value = false;
    return value;
  }
}
