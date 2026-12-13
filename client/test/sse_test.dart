import 'package:flutter_test/flutter_test.dart';
import 'package:tempo_client/src/api/sse.dart';

void main() {
  List<SseMessage> parse(String text) {
    final parser = SseParser();
    return text.split('\n').map(parser.addLine).whereType<SseMessage>().toList();
  }

  test('parses id and data', () {
    final messages = parse('id: 7\ndata: {"a":1}\n\n');
    expect(messages, hasLength(1));
    expect(messages.single.id, '7');
    expect(messages.single.data, '{"a":1}');
  });

  test('message without id', () {
    final messages = parse('data: hello\n\n');
    expect(messages.single.id, isNull);
  });

  test('ignores comments and joins multi-line data', () {
    final messages = parse(': ping\n\ndata: a\ndata: b\n\n: ping\n\n');
    expect(messages, hasLength(1));
    expect(messages.single.data, 'a\nb');
  });

  test('does not leak id into the next message', () {
    final messages = parse('id: 1\ndata: x\n\ndata: y\n\n');
    expect(messages[1].id, isNull);
  });

  test('value without space after colon', () {
    expect(parse('data:x\n\n').single.data, 'x');
  });
}
