import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../generated/tempo/v1/events.pb.dart';
import 'server_connection.dart';

/// Base class for server data that is loaded once over REST and then kept
/// up to date by live events.
///
/// Subclasses implement [load] and [apply]. Events that arrive while
/// [load] is still running are queued and applied afterwards; [apply] must
/// therefore be idempotent (compare revisions). On `resyncRequired` the data
/// is reloaded.
abstract class LiveNotifier<T> extends AsyncNotifier<T> {
  /// Fetches the current state from the server.
  Future<T> load(ApiClient api);

  /// Returns the new state after [event], or [current] if it does not apply.
  T apply(T current, Event event);

  ApiClient get api => ref.read(apiProvider);

  @override
  Future<T> build() async {
    final api = ref.watch(apiProvider);
    final events = ref.watch(eventStreamProvider).events;

    final pending = <Event>[];
    var loaded = false;
    final subscription = events.listen((event) {
      if (event.hasResyncRequired()) {
        ref.invalidateSelf();
      } else if (!loaded) {
        pending.add(event);
      } else if (state.value case final current?) {
        final next = apply(current, event);
        if (!identical(next, current)) state = AsyncData(next);
      }
    });
    ref.onDispose(subscription.cancel);

    var value = await load(api);
    for (final event in pending) {
      value = apply(value, event);
    }
    loaded = true;
    return value;
  }

  /// Applies a change the server confirmed (e.g. a REST response) right away,
  /// without waiting for its live event.
  void applyLocal(T Function(T current) update) {
    if (state.value case final current?) {
      state = AsyncData(update(current));
    }
  }
}
