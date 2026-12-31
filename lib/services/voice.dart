import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks with the phone's own voices. Stays silent when there is none.
class Voice {
  FlutterTts? _tts;

  Future<void> say(String text, String lang) async {
    try {
      final tts = _tts ??= FlutterTts();
      final code = switch (lang) {
        'fr' => 'fr-FR',
        'en' => 'en-GB',
        _ => 'ar',
      };
      if (await tts.isLanguageAvailable(code) != true) return;
      await tts.setLanguage(code);
      await tts.stop();
      await tts.speak(text);
    } on Object catch (e) {
      debugPrint('Voice unavailable: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } on Object catch (e) {
      debugPrint('Voice unavailable: $e');
    }
  }
}
