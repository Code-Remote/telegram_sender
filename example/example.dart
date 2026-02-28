import 'package:telegram_sender/telegram_sender.dart';

void main() async {
  // --- Telegram ---
  final telegram = TelegramSender(
    botToken: 'YOUR_BOT_TOKEN',
    chatId: 'YOUR_CHAT_ID',
  );

  // Send a plain text message
  await telegram.sendMessage('Hello from Dart!');

  // Send a message with Markdown formatting
  await telegram.sendMessage(
    '*Bold text* and _italic text_',
    parseMode: ParseMode.markdown,
  );

  // --- WhatsApp ---
  final whatsapp = WhatsAppSender(
    accessToken: 'YOUR_ACCESS_TOKEN',
    phoneNumberId: 'YOUR_PHONE_NUMBER_ID',
  );

  // Send a text message
  await whatsapp.sendMessage(
    'Hello from Dart!',
    to: '31612345678',
  );

  // Send a template message (required for starting conversations)
  await whatsapp.sendTemplate(
    'hello_world',
    to: '31612345678',
    languageCode: 'nl',
  );
}
