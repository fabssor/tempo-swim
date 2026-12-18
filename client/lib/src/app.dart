import 'dart:math' show max;
import 'dart:ui' show AppExitResponse;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'connection/server_connection.dart';
import 'features/competitions/competitions_page.dart';
import 'features/connect/connect_page.dart';
import 'features/settings/app_settings.dart';
import 'theme/app_theme.dart';
import 'widgets/messages.dart';
import 'l10n/l10n.dart';

class TempoApp extends ConsumerStatefulWidget {
  const TempoApp({super.key});

  @override
  ConsumerState<TempoApp> createState() => _TempoAppState();
}

class _TempoAppState extends ConsumerState<TempoApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Closing the window also closes data opened on this computer (stops the
    // local server cleanly). Should the app crash instead, the server stops on
    // its own when its stdin closes.
    _lifecycle = AppLifecycleListener(onExitRequested: _onExitRequested);
  }

  bool _asking = false;

  Future<AppExitResponse> _onExitRequested() async {
    if (_asking) return AppExitResponse.cancel;
    _asking = true;
    try {
      if (!await _confirmClose()) return AppExitResponse.cancel;
    } finally {
      _asking = false;
    }
    await ref.read(connectionProvider.notifier).disconnect();
    return AppExitResponse.exit;
  }

  /// While other devices are connected to the data on this computer, closing
  /// stops it for them too: ask first (requirements §5.14).
  Future<bool> _confirmClose() async {
    final connection = ref.read(connectionProvider);
    final api = connection.api;
    if (api == null || connection.local?.shareOnNetwork != true) return true;
    final int others;
    try {
      // The count includes this app's own live connection.
      others = max(0, await api.getConnectionCount().timeout(const Duration(seconds: 2)) - 1);
    } catch (_) {
      return true; // not reachable: nothing to protect
    }
    final context = _navigatorKey.currentContext;
    if (others == 0 || context == null || !context.mounted) return true;
    final l = context.l10n;
    return confirm(context,
        title: l.closeWithDevicesTitle,
        message: l.closeWithDevicesMessage(others),
        action: l.closeWithDevicesAction,
        icon: Icons.devices_outlined);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // After a disconnect, close all pages that need the server.
    ref.listen(connectionProvider.select((c) => c.isConnected), (_, connected) {
      if (!connected) _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    });
    final connected = ref.watch(connectionProvider.select((c) => c.isConnected));
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      // German or English: the chosen language, else the system language
      // (English otherwise).
      locale: settings.locale,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorKey: _navigatorKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      home: connected ? const CompetitionsPage() : const ConnectPage(),
    );
  }
}
