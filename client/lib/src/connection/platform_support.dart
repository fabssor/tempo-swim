import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether [platform] is a phone or tablet (Android, iOS).
bool isMobilePlatform([TargetPlatform? platform]) {
  final p = platform ?? defaultTargetPlatform;
  return p == TargetPlatform.android || p == TargetPlatform.iOS;
}

/// Whether this platform can host the data itself, i.e. start the bundled
/// server program. Only desktop can; phones and tablets only connect to a
/// server elsewhere (and the web build has no processes). Replaced in tests.
final canHostServerProvider = Provider<bool>((ref) => !kIsWeb && !isMobilePlatform());
