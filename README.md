# telegram_sender

A simple Dart package to send messages via the Telegram Bot API and WhatsApp Cloud API.

## Telegram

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

## WhatsApp

Requires a Meta Business account with WhatsApp Business API access.
See the [WhatsApp Cloud API docs](https://developers.facebook.com/docs/whatsapp/cloud-api) for setup.

```dart
import 'package:telegram_sender/telegram_sender.dart';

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
```

## Installation

Add as a git dependency in your `pubspec.yaml`:

```yaml
dependencies:
  telegram_sender:
    git:
      url: https://github.com/Code-Remote/telegram_sender.git
```
