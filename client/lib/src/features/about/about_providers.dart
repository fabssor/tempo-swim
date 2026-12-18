import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The web address of the project on GitHub (no credentials, https).
const repositoryUrl = 'https://github.com/fabssor/tempo-swim';
const issuesUrl = '$repositoryUrl/issues';

/// Version of this app: the `version:` of pubspec.yaml, set once per
/// release (a tag `vX.Y.Z` must match it). Overridden in tests.
final clientVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

/// Opens addresses in the browser. A provider, so that tests can replace
/// the platform; returns false when nothing could open the address.
class LinkOpener {
  const LinkOpener();

  Future<bool> open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

final linkOpenerProvider = Provider((ref) => const LinkOpener());
