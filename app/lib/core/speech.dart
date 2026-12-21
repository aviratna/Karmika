import 'package:flutter_tts/flutter_tts.dart';

/// Reads a screen aloud with the phone's own voice (text-to-speech).
/// Later this can play recorded audio by a real speaker instead.
class Speech {
  Speech._();
  static final Speech instance = Speech._();

  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;

  static const _voices = {'mr': 'mr-IN', 'hi': 'hi-IN', 'en': 'en-IN'};

  Future<void> speak(String text, String lang) async {
    try {
      if (_speaking) {
        await stop();
        return; // second tap stops reading
      }
      await _tts.setLanguage(_voices[lang] ?? 'mr-IN');
      await _tts.setSpeechRate(0.45); // slow and clear
      _tts.setCompletionHandler(() => _speaking = false);
      _speaking = true;
      await _tts.speak(text);
    } catch (_) {
      _speaking = false; // no voice on this device: fail quietly
    }
  }

  Future<void> stop() async {
    _speaking = false;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
