import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../connection/local_server.dart';
import '../../connection/platform_support.dart';

enum StartMode { local, remote }

/// What the start page remembers between app starts.
@immutable
class StartSettings {
  const StartSettings({
    this.mode = StartMode.local,
    this.dataFolder,
    this.shareOnNetwork = false,
    this.host = 'localhost',
    this.port = 8080,
  });

  final StartMode mode;

  /// Folder holding the data on this computer; null until one was chosen.
  final String? dataFolder;
  final bool shareOnNetwork;

  /// Last server connected to.
  final String host;
  final int port;
}

/// Reads and writes [StartSettings]. Replaced in tests.
class StartSettingsStore {
  const StartSettingsStore();

  static const _prefix = 'start.';

  Future<StartSettings> load() async {
    try {
      final prefs = SharedPreferencesAsync();
      final values = await prefs.getAll(allowList: {
        '${_prefix}mode',
        '${_prefix}dataFolder',
        '${_prefix}shareOnNetwork',
        '${_prefix}host',
        '${_prefix}port',
      });
      const defaults = StartSettings();
      return StartSettings(
        mode: values['${_prefix}mode'] == 'remote' ? StartMode.remote : StartMode.local,
        dataFolder: values['${_prefix}dataFolder'] as String?,
        shareOnNetwork: values['${_prefix}shareOnNetwork'] as bool? ?? defaults.shareOnNetwork,
        host: values['${_prefix}host'] as String? ?? defaults.host,
        port: values['${_prefix}port'] as int? ?? defaults.port,
      );
    } catch (_) {
      // Unreadable settings are not worth failing the start page over.
      return const StartSettings();
    }
  }

  Future<void> save(StartSettings settings) async {
    try {
      final prefs = SharedPreferencesAsync();
      await prefs.setString('${_prefix}mode', settings.mode.name);
      if (settings.dataFolder case final folder?) {
        await prefs.setString('${_prefix}dataFolder', folder);
      }
      await prefs.setBool('${_prefix}shareOnNetwork', settings.shareOnNetwork);
      await prefs.setString('${_prefix}host', settings.host);
      await prefs.setInt('${_prefix}port', settings.port);
    } catch (_) {
      // Not remembering the choice is acceptable.
    }
  }
}

final startSettingsStoreProvider = Provider<StartSettingsStore>((ref) => const StartSettingsStore());

/// Whether this client can open data on this computer, and with which server
/// program. Null on the web, on phones (see [canHostServerProvider]) and in builds
/// without the server. Replaced in tests.
final serverBinaryProvider =
    Provider<String?>((ref) => ref.watch(canHostServerProvider) ? findServerBinary() : null);
