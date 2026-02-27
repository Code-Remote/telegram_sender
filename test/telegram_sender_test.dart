import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegram_sender/telegram_sender.dart';
import 'package:test/test.dart';

void main() {
  group('TelegramSender', () {
    test('sendMessage sends correct request', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, contains('/sendMessage'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['chat_id'], '123');
        expect(body['text'], 'Hello');
        return http.Response(
          jsonEncode({'ok': true, 'result': {}}),
          200,
        );
      });

      final sender = TelegramSender(
        botToken: 'test-token',
        chatId: '123',
        httpClient: mockClient,
      );

      final result = await sender.sendMessage('Hello');
      expect(result, isTrue);
    });

    test('sendMessage includes parse_mode when specified', () async {
      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['parse_mode'], 'Markdown');
        return http.Response(
          jsonEncode({'ok': true, 'result': {}}),
          200,
        );
      });

      final sender = TelegramSender(
        botToken: 'test-token',
        chatId: '123',
        httpClient: mockClient,
      );

      await sender.sendMessage('*bold*', parseMode: ParseMode.markdown);
    });

    test('sendMessage throws TelegramException on error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'ok': false,
            'description': 'Bad Request: chat not found',
          }),
          400,
        );
      });

      final sender = TelegramSender(
        botToken: 'test-token',
        chatId: 'invalid',
        httpClient: mockClient,
      );

      expect(
        () => sender.sendMessage('Hello'),
        throwsA(isA<TelegramException>()),
      );
    });
  });
}
