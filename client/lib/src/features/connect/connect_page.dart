import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../connection/local_server.dart';
import '../../connection/server_connection.dart';
import '../../theme/app_theme.dart';
import '../../widgets/messages.dart';
import 'start_settings.dart';
import '../../l10n/l10n.dart';

/// Server address given at build time:
/// `flutter run --dart-define=TEMPO_SERVER=localhost:8080`. Fills in the
/// "Connect to server" form and connects once at startup.
const _presetServer = String.fromEnvironment('TEMPO_SERVER');

/// Start page: open the data on this computer, or connect to a server
/// elsewhere on the network. That a server also runs for the local data is an
/// implementation detail and not shown here.
class ConnectPage extends ConsumerStatefulWidget {
  const ConnectPage({super.key});

  @override
  ConsumerState<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends ConsumerState<ConnectPage> {
  final _formKey = GlobalKey<FormState>();
  final _host = TextEditingController();
  final _port = TextEditingController();
  StartSettings? _settings;
  bool _busy = false;
  String? _errorTitle;
  String? _error;

  /// The preset server is used once per app start; after a disconnect the
  /// page stays open.
  static bool _presetUsed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var settings = await ref.read(startSettingsStoreProvider).load();
    final separator = _presetServer.lastIndexOf(':');
    final usePreset = !_presetUsed && separator > 0;
    if (usePreset) {
      _presetUsed = true;
      settings = StartSettings(
        mode: StartMode.remote,
        dataFolder: settings.dataFolder,
        shareOnNetwork: settings.shareOnNetwork,
        host: _presetServer.substring(0, separator),
        port: int.tryParse(_presetServer.substring(separator + 1)) ?? settings.port,
      );
    }
    if (!mounted) return;
    _host.text = settings.host;
    _port.text = '${settings.port}';
    setState(() => _settings = settings);
    if (usePreset) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _connect();
      });
    }
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  void _update(StartSettings Function(StartSettings s) change) {
    final next = change(_settings!);
    setState(() {
      _settings = next;
      _error = null;
      _errorTitle = null;
    });
    ref.read(startSettingsStoreProvider).save(next);
  }

  StartSettings _with(StartSettings s,
          {StartMode? mode, String? dataFolder, bool? shareOnNetwork, String? host, int? port}) =>
      StartSettings(
        mode: mode ?? s.mode,
        dataFolder: dataFolder ?? s.dataFolder,
        shareOnNetwork: shareOnNetwork ?? s.shareOnNetwork,
        host: host ?? s.host,
        port: port ?? s.port,
      );

  Future<String?> _chooseFolder() async {
    final folder = await getDirectoryPath(
      initialDirectory: _settings?.dataFolder,
      confirmButtonText: context.l10n.connectUseFolder,
    );
    if (folder != null && mounted) _update((s) => _with(s, dataFolder: folder));
    return folder;
  }

  Future<void> _run(String errorTitle, Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _errorTitle = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorTitle = errorTitle;
          _error = e is LocalServerException ? _localServerError(e) : '$e';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _localServerError(LocalServerException e) {
    final l = context.l10n;
    final message = switch (e.problem) {
      LocalServerProblem.folderMissing => l.localFolderMissing,
      LocalServerProblem.portInUse => '${l.localPortInUse(e.port ?? 0)}\n${l.localPortInUseHint}',
      LocalServerProblem.startFailed => l.localStartFailed,
      LocalServerProblem.openFailed => l.localOpenFailed,
    };
    return e.detail == null ? message : '$message\n${e.detail}';
  }

  Future<void> _openLocal() async {
    final binary = ref.read(serverBinaryProvider);
    if (binary == null) return;
    var folder = _settings!.dataFolder;
    // The first time, ask where the data goes (the choice is remembered).
    folder ??= await _chooseFolder();
    if (folder == null || !mounted) return;
    final share = _settings!.shareOnNetwork;
    await _run(context.l10n.connectOpenFailed, () {
      return ref
          .read(connectionProvider.notifier)
          .openLocal(binary: binary, dataFolder: folder!, shareOnNetwork: share);
    });
  }

  /// Host and port are there and valid: Connect is enabled (§5.12).
  bool get _remoteValid {
    final port = int.tryParse(_port.text.trim());
    return _host.text.trim().isNotEmpty && port != null && port >= 1 && port <= 65535;
  }

  Future<void> _connect() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final host = _host.text.trim();
    final port = int.parse(_port.text.trim());
    _update((s) => _with(s, host: host, port: port));
    await _run(context.l10n.connectFailed, () => ref.read(connectionProvider.notifier).connect(host, port));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = _settings;
    // Shown when the local data closed on its own (e.g. the process crashed).
    final lostError = ref.watch(connectionProvider.select((c) => c.error));
    final l = context.l10n;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.l),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Header ---
                ExcludeSemantics(
                  child: Center(
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(Icons.pool, size: 32, color: scheme.onPrimaryContainer),
                    ),
                  ),
                ),
                const SizedBox(height: Space.m),
                Text(l.connectGreeting,
                    textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                const SizedBox(height: Space.xs),
                Text.rich(
                  _acronym(l.connectAcronym),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Space.s),
                Text(
                  l.connectIntro,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: Space.l),

                if (settings == null)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  SegmentedButton<StartMode>(
                    segments: [
                      ButtonSegment(
                        value: StartMode.local,
                        icon: const Icon(Icons.computer),
                        label: Text(l.connectModeLocal),
                      ),
                      ButtonSegment(
                        value: StartMode.remote,
                        icon: const Icon(Icons.lan_outlined),
                        label: Text(l.connectModeRemote),
                      ),
                    ],
                    selected: {settings.mode},
                    showSelectedIcon: false,
                    onSelectionChanged:
                        _busy ? null : (s) => _update((old) => _with(old, mode: s.single)),
                  ),
                  const SizedBox(height: Space.m),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.l),
                      child: settings.mode == StartMode.local
                          ? _buildLocal(theme, settings, lostError)
                          : _buildRemote(theme),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The sentence spelling out TEMPO, with each letter after a `*`
  /// highlighted.
  TextSpan _acronym(String text) {
    final parts = text.split('*');
    final initial = TextStyle(
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.primary,
    );
    return TextSpan(
      children: [
        TextSpan(text: parts.first),
        for (final part in parts.skip(1)) ...[
          TextSpan(text: part.substring(0, 1), style: initial),
          TextSpan(text: part.substring(1)),
        ],
      ],
    );
  }

  Widget _buildLocal(ThemeData theme, StartSettings settings, String? lostError) {
    final available = ref.watch(serverBinaryProvider) != null;
    final folder = settings.dataFolder;
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l.connectLocalTitle, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: Space.xs),
        Text(l.connectLocalInfo,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: Space.m),
        if (!available) ...[
          InlineMessage(
            l.connectLocalUnavailable,
            kind: MessageKind.warning,
            detail: l.connectLocalUnavailableDetail,
          ),
        ] else ...[
          InputDecorator(
            decoration: InputDecoration(
              labelText: l.connectDataFolder,
              prefixIcon: const Icon(Icons.folder_outlined),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    folder ?? l.connectNotChosen,
                    overflow: TextOverflow.ellipsis,
                    style: folder == null
                        ? theme.textTheme.bodyLarge
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)
                        : theme.textTheme.bodyLarge,
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : _chooseFolder,
                  child: Text(l.connectChoose),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: settings.shareOnNetwork,
            onChanged: _busy ? null : (v) => _update((s) => _with(s, shareOnNetwork: v ?? false)),
            title: Text(l.connectShare),
            subtitle: Text(l.connectShareDetail),
          ),
          if (_error != null || lostError != null) ...[
            const SizedBox(height: Space.m),
            InlineMessage(_errorTitle ?? l.connectDataClosed, detail: _error ?? lostError),
          ],
          const SizedBox(height: Space.l),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: _busy ? null : _openLocal,
            child: BusyLabel(
              busy: _busy,
              label: _busy
                  ? l.connectOpening
                  : folder == null
                      ? l.connectChooseAndOpen
                      : l.connectOpen,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRemote(ThemeData theme) {
    final l = context.l10n;
    return Form(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.connectRemoteTitle, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: Space.xs),
          Text(l.connectRemoteInfo,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: Space.m),
          TextFormField(
            controller: _host,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: l.connectHost,
              helperText: l.connectHostHelper,
              prefixIcon: const Icon(Icons.dns_outlined),
            ),
            textInputAction: TextInputAction.next,
            validator: (v) => (v == null || v.trim().isEmpty) ? l.connectHostMissing : null,
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) => _connect(),
          ),
          const SizedBox(height: Space.m),
          TextFormField(
            controller: _port,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: l.connectPort,
              prefixIcon: const Icon(Icons.numbers),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            validator: (v) {
              final port = int.tryParse(v?.trim() ?? '');
              return (port == null || port < 1 || port > 65535)
                  ? l.connectPortInvalid
                  : null;
            },
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) => _connect(),
          ),
          if (_error != null) ...[
            const SizedBox(height: Space.m),
            InlineMessage(_errorTitle ?? l.connectFailed, detail: _error),
          ],
          const SizedBox(height: Space.l),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: _busy || !_remoteValid ? null : _connect,
            child: BusyLabel(busy: _busy, label: _busy ? l.connectionConnecting : l.connectConnect),
          ),
        ],
      ),
    );
  }
}
