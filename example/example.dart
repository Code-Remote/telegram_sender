import 'package:telegram_sender/telegram_sender.dart';

void main() async {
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
}
