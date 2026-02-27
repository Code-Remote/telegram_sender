import 'dart:convert';

import 'package:http/http.dart' as http;

/// Parse mode for Telegram messages.
enum ParseMode {
  markdown('Markdown'),
  markdownV2('MarkdownV2'),
  html('HTML');

  const ParseMode(this.value);
  final String value;
}

/// A simple client for sending messages via the Telegram Bot API.
class TelegramSender {
  TelegramSender({
    required this.botToken,
    required this.chatId,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String botToken;
  final String chatId;
  final http.Client _httpClient;

  String get _baseUrl => 'https://api.telegram.org/bot$botToken';

  /// Sends a text message to the configured chat.
  ///
  /// Returns `true` if the message was sent successfully.
  /// Throws [TelegramException] if the API returns an error.
  Future<bool> sendMessage(
    String text, {
    ParseMode? parseMode,
    bool? disableNotification,
  }) async {
    final body = <String, dynamic>{
      'chat_id': chatId,
      'text': text,
    };

    if (parseMode != null) {
      body['parse_mode'] = parseMode.value;
    }
    if (disableNotification != null) {
      body['disable_notification'] = disableNotification;
    }

    final response = await _httpClient.post(
      Uri.parse('$_baseUrl/sendMessage'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return true;
    }

    final error = jsonDecode(response.body) as Map<String, dynamic>;
    throw TelegramException(
      error['description'] as String? ?? 'Unknown error',
      statusCode: response.statusCode,
    );
  }
}

/// Exception thrown when the Telegram API returns an error.
class TelegramException implements Exception {
  TelegramException(this.message, {required this.statusCode});

  final String message;
  final int statusCode;

  @override
  String toString() => 'TelegramException($statusCode): $message';
}
