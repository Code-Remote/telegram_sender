import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:telegram_sender/telegram_sender.dart';
import 'package:test/test.dart';

void main() {
  group('WhatsAppSender', () {
    test('sendMessage sends correct request', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.toString(),
            contains('/v21.0/test-phone-id/messages'));
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Content-Type'], 'application/json');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['messaging_product'], 'whatsapp');
        expect(body['to'], '31612345678');
        expect(body['type'], 'text');
        expect((body['text'] as Map)['body'], 'Hello');
        return http.Response(
          jsonEncode({
            'messaging_product': 'whatsapp',
            'messages': [
              {'id': 'wamid.abc123'}
            ],
          }),
          200,
        );
      });

      final sender = WhatsAppSender(
        accessToken: 'test-token',
        phoneNumberId: 'test-phone-id',
        httpClient: mockClient,
      );

      final result = await sender.sendMessage('Hello', to: '31612345678');
      expect(result, isTrue);
    });

    test('sendMessage includes preview_url when specified', () async {
      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect((body['text'] as Map)['preview_url'], true);
        return http.Response(
          jsonEncode({
            'messaging_product': 'whatsapp',
            'messages': [
              {'id': 'wamid.abc123'}
            ],
          }),
          200,
        );
      });

      final sender = WhatsAppSender(
        accessToken: 'test-token',
        phoneNumberId: 'test-phone-id',
        httpClient: mockClient,
      );

      await sender.sendMessage(
        'Check https://example.com',
        to: '31612345678',
        previewUrl: true,
      );
    });

    test('sendTemplate sends correct request', () async {
      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['messaging_product'], 'whatsapp');
        expect(body['to'], '31612345678');
        expect(body['type'], 'template');
        final template = body['template'] as Map<String, dynamic>;
        expect(template['name'], 'hello_world');
        expect((template['language'] as Map)['code'], 'nl');
        return http.Response(
          jsonEncode({
            'messaging_product': 'whatsapp',
            'messages': [
              {'id': 'wamid.abc123'}
            ],
          }),
          200,
        );
      });

      final sender = WhatsAppSender(
        accessToken: 'test-token',
        phoneNumberId: 'test-phone-id',
        httpClient: mockClient,
      );

      final result = await sender.sendTemplate(
        'hello_world',
        to: '31612345678',
        languageCode: 'nl',
      );
      expect(result, isTrue);
    });

    test('sendMessage throws WhatsAppException on error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'message': 'Invalid OAuth access token',
              'type': 'OAuthException',
              'code': 190,
            },
          }),
          401,
        );
      });

      final sender = WhatsAppSender(
        accessToken: 'invalid-token',
        phoneNumberId: 'test-phone-id',
        httpClient: mockClient,
      );

      expect(
        () => sender.sendMessage('Hello', to: '31612345678'),
        throwsA(isA<WhatsAppException>()),
      );
    });

    test('sendTemplate throws WhatsAppException on error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'message': 'Template not found',
              'type': 'GraphMethodException',
              'code': 100,
            },
          }),
          404,
        );
      });

      final sender = WhatsAppSender(
        accessToken: 'test-token',
        phoneNumberId: 'test-phone-id',
        httpClient: mockClient,
      );

      expect(
        () => sender.sendTemplate('nonexistent', to: '31612345678'),
        throwsA(isA<WhatsAppException>()),
      );
    });
  });
}
