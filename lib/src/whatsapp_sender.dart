import 'dart:convert';

import 'package:http/http.dart' as http;

/// A simple client for sending messages via the WhatsApp Cloud API.
///
/// Requires a Meta Business account with WhatsApp Business API access.
/// See https://developers.facebook.com/docs/whatsapp/cloud-api for setup.
class WhatsAppSender {
  WhatsAppSender({
    required this.accessToken,
    required this.phoneNumberId,
    this.apiVersion = 'v21.0',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String accessToken;
  final String phoneNumberId;
  final String apiVersion;
  final http.Client _httpClient;

  String get _baseUrl =>
      'https://graph.facebook.com/$apiVersion/$phoneNumberId/messages';

  /// Sends a text message to the specified phone number.
  ///
  /// [to] must be a phone number in international format (e.g. '31612345678').
  /// [previewUrl] enables link previews in the message when set to `true`.
  ///
  /// Returns `true` if the message was sent successfully.
  /// Throws [WhatsAppException] if the API returns an error.
  Future<bool> sendMessage(
    String text, {
    required String to,
    bool? previewUrl,
  }) async {
    final body = <String, dynamic>{
      'messaging_product': 'whatsapp',
      'to': to,
      'type': 'text',
      'text': <String, dynamic>{
        'body': text,
      },
    };

    if (previewUrl != null) {
      (body['text'] as Map<String, dynamic>)['preview_url'] = previewUrl;
    }

    final response = await _httpClient.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return true;
    }

    final error = jsonDecode(response.body) as Map<String, dynamic>;
    final errorInfo = error['error'] as Map<String, dynamic>?;
    throw WhatsAppException(
      errorInfo?['message'] as String? ?? 'Unknown error',
      statusCode: response.statusCode,
      errorCode: errorInfo?['code'] as int?,
    );
  }

  /// Sends a template message to the specified phone number.
  ///
  /// Template messages are pre-approved message formats required for
  /// initiating conversations. [templateName] is the name of the approved
  /// template, and [languageCode] is the language code (e.g. 'en_US', 'nl').
  ///
  /// Returns `true` if the message was sent successfully.
  /// Throws [WhatsAppException] if the API returns an error.
  Future<bool> sendTemplate(
    String templateName, {
    required String to,
    String languageCode = 'en_US',
  }) async {
    final body = <String, dynamic>{
      'messaging_product': 'whatsapp',
      'to': to,
      'type': 'template',
      'template': <String, dynamic>{
        'name': templateName,
        'language': <String, dynamic>{
          'code': languageCode,
        },
      },
    };

    final response = await _httpClient.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return true;
    }

    final error = jsonDecode(response.body) as Map<String, dynamic>;
    final errorInfo = error['error'] as Map<String, dynamic>?;
    throw WhatsAppException(
      errorInfo?['message'] as String? ?? 'Unknown error',
      statusCode: response.statusCode,
      errorCode: errorInfo?['code'] as int?,
    );
  }
}

/// Exception thrown when the WhatsApp Cloud API returns an error.
class WhatsAppException implements Exception {
  WhatsAppException(this.message, {required this.statusCode, this.errorCode});

  final String message;
  final int statusCode;
  final int? errorCode;

  @override
  String toString() => 'WhatsAppException($statusCode): $message';
}
