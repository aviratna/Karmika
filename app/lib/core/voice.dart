import 'package:speech_to_text/speech_to_text.dart';

/// "Speak to type": turns speech into text using the phone's own speech
/// recognition (Android, or Chrome on the web). Nothing is recorded or
/// stored by Kaam Mitra; only the typed words go into the box.
abstract class Voice {
  /// False when this phone or browser has no speech recognition, or the
  /// person refused the microphone.
  Future<bool> start({required String lang, required void Function(String words, bool done) onWords});
  Future<void> stop();
}

class DeviceVoice implements Voice {
  final _stt = SpeechToText();
  bool? _ready;

  static const _locales = {'mr': 'mr_IN', 'hi': 'hi_IN', 'en': 'en_IN'};

  @override
  Future<bool> start({required String lang, required void Function(String words, bool done) onWords}) async {
    try {
      _ready ??= await _stt.initialize();
      if (_ready != true) return false;
      await _stt.listen(
        onResult: (r) => onWords(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: _locales[lang] ?? 'mr_IN',
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
        ),
      );
      return true;
    } catch (_) {
      _ready = false;
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }
}

/// Tests and sample mode: "hears" a fixed sentence.
class FakeVoice implements Voice {
  FakeVoice([this.words = 'हिंगणघाट']);
  final String words;

  @override
  Future<bool> start({required String lang, required void Function(String words, bool done) onWords}) async {
    onWords(words, true);
    return true;
  }

  @override
  Future<void> stop() async {}
}
