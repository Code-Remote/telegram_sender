# telegram_sender

A simple Dart package to send messages via the Telegram Bot API.

## Usage

```dart
import 'package:telegram_sender/telegram_sender.dart';

final telegram = TelegramSender(
  botToken: 'YOUR_BOT_TOKEN',
  chatId: 'YOUR_CHAT_ID',
);

await telegram.sendMessage('Hello from Dart!');

// With Markdown formatting
await telegram.sendMessage(
  '*Bold text* and _italic text_',
  parseMode: ParseMode.markdown,
);
```

## Installation

Add as a git dependency in your `pubspec.yaml`:

```yaml
dependencies:
  telegram_sender:
    git:
      url: https://github.com/Code-Remote/telegram_sender.git
```
