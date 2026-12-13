import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart' show WindowManager;

/// Full screen of the app window. A provider, so that tests can replace the
/// native window.
class FullScreen {
  const FullScreen();

  bool get isOn => WindowManager.instance.getCurrent()?.isFullScreen ?? false;

  void set(bool on) => WindowManager.instance.getCurrent()?.isFullScreen = on;
}

final fullScreenProvider = Provider((ref) => const FullScreen());
