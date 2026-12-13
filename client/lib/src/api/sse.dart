import 'dart:async';

/// One message received over server-sent events.
class SseMessage {
  const SseMessage({this.id, this.event, required this.data});

  /// Value of the `id:` field, if the message had one.
  final String? id;

  /// Value of the `event:` field, if the message had one.
  final String? event;

  /// All `data:` lines joined with newlines.
  final String data;

  @override
  String toString() => 'SseMessage(id: $id, event: $event, data: $data)';
}

/// Incremental parser for the text/event-stream format.
///
/// Feed it one line at a time (without line terminator); it returns a
/// message whenever a blank line completes one.
class SseParser {
  String? _id;
  String? _event;
  final List<String> _data = [];

  SseMessage? addLine(String line) {
    if (line.isEmpty) {
      return _dispatch();
    }
    if (line.startsWith(':')) {
      return null; // comment, used as keep-alive
    }
    final colon = line.indexOf(':');
    final field = colon == -1 ? line : line.substring(0, colon);
    var value = colon == -1 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) {
      value = value.substring(1);
    }
    switch (field) {
      case 'data':
        _data.add(value);
      case 'id':
        _id = value;
      case 'event':
        _event = value;
    }
    return null;
  }

  SseMessage? _dispatch() {
    final message =
        _data.isEmpty ? null : SseMessage(id: _id, event: _event, data: _data.join('\n'));
    _id = null;
    _event = null;
    _data.clear();
    return message;
  }
}

/// Turns a stream of lines into a stream of [SseMessage]s.
class SseTransformer extends StreamTransformerBase<String, SseMessage> {
  const SseTransformer();

  @override
  Stream<SseMessage> bind(Stream<String> lines) async* {
    final parser = SseParser();
    await for (final line in lines) {
      final message = parser.addLine(line);
      if (message != null) {
        yield message;
      }
    }
  }
}
