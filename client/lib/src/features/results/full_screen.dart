import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart' show WindowManager;

import '../../connection/platform_support.dart';

/// Full screen of the app window. A provider, so that tests can replace the
/// native window. On desktop this is the window; on a phone, the immersive
/// mode (system bars hidden), because window_manager has no mobile
/// implementation.
class FullScreen {
  FullScreen();

  final bool _mobile = isMobilePlatform();
  bool _mobileOn = false;

  bool get isOn => _mobile ? _mobileOn : WindowManager.instance.getCurrent()?.isFullScreen ?? false;

  void set(bool on) {
    if (_mobile) {
      _mobileOn = on;
      SystemChrome.setEnabledSystemUIMode(on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    } else {
      WindowManager.instance.getCurrent()?.isFullScreen = on;
    }
  }
}

final fullScreenProvider = Provider((ref) => FullScreen());
