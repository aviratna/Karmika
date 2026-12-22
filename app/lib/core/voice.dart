import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'read_bytes.dart';

/// Why speak-to-type could not give words.
enum VoiceProblem {
  /// No microphone, or the person said no to the microphone.
  unavailable,

  /// Today's limit of speech uses is reached (setting speech_max_per_day).
  limit,

  /// Nothing was heard.
  noSpeech,

  /// No internet, or the speech service did not answer.
  network,
}

/// What the text box is for; helps the speech service hear the right words.
enum VoiceKind { work, village, text }

/// "Speak to type": the person speaks, the words are typed into the box.
abstract class Voice {
  /// Starts listening. [onThinking] is called when listening ended and the
  /// words are being worked out; then exactly one of [onWords] (done) or
  /// [onProblem] follows. Returns false if listening could not start.
  Future<bool> start({
    required String lang,
    required VoiceKind kind,
    required void Function(String words, bool done) onWords,
    required void Function(VoiceProblem problem) onProblem,
    void Function()? onThinking,
  });

  /// Stops listening early (the person tapped the button again).
  Future<void> stop();
}

/// Sarvam AI through our server function "speech-to-text". The recording
/// stops by itself after a short silence or [maxSeconds]. If Sarvam is not
/// set up on the server yet, it falls back to the phone's own recognition.
class SarvamVoice implements Voice {
  SarvamVoice(this._db, {required this.maxSeconds});

  final SupabaseClient _db;
  final int Function() maxSeconds;
  final _rec = AudioRecorder();
  final _fallback = DeviceVoice();
  bool _useFallback = false;

  Timer? _limit;
  StreamSubscription<Amplitude>? _level;
  void Function()? _finish;

  @override
  Future<bool> start({
    required String lang,
    required VoiceKind kind,
    required void Function(String words, bool done) onWords,
    required void Function(VoiceProblem problem) onProblem,
    void Function()? onThinking,
  }) async {
    if (_useFallback) {
      return _fallback.start(lang: lang, kind: kind, onWords: onWords, onProblem: onProblem, onThinking: onThinking);
    }
    try {
      if (!await _rec.hasPermission()) return false;
      // Small files for weak networks: AAC 16 kHz mono on phones, Opus in browsers.
      final web = kIsWeb && await _rec.isEncoderSupported(AudioEncoder.opus);
      final config = RecordConfig(
        encoder: web ? AudioEncoder.opus : AudioEncoder.aacLc,
        sampleRate: 16000,
        numChannels: 1,
        bitRate: 32000,
        noiseSuppress: true,
        autoGain: true,
      );
      final name = web ? 'speech.webm' : 'speech.m4a';
      final path = kIsWeb ? '' : '${(await getTemporaryDirectory()).path}/$name';
      await _rec.start(config, path: path);

      var done = false;
      _finish = () async {
        if (done) return;
        done = true;
        _limit?.cancel();
        await _level?.cancel();
        final out = await _rec.stop();
        onThinking?.call();
        if (out == null) return onProblem(VoiceProblem.noSpeech);
        final bytes = await readRecording(out);
        if (bytes.length < 1500) return onProblem(VoiceProblem.noSpeech);
        await _send(bytes, name, lang, kind, onWords, onProblem, onThinking);
      };

      // Stop after the person has spoken and then been quiet for a moment.
      var spoke = false;
      var quietSince = DateTime.now();
      _level = _rec.onAmplitudeChanged(const Duration(milliseconds: 200)).listen((a) {
        final now = DateTime.now();
        if (a.current > -38) {
          spoke = true;
          quietSince = now;
        } else if (spoke && now.difference(quietSince) > const Duration(milliseconds: 1600)) {
          _finish?.call();
        }
      });
      _limit = Timer(Duration(seconds: maxSeconds()), () => _finish?.call());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _send(Uint8List bytes, String name, String lang, VoiceKind kind,
      void Function(String, bool) onWords, void Function(VoiceProblem) onProblem, void Function()? onThinking) async {
    try {
      final res = await _db.functions.invoke(
        'speech-to-text',
        body: {'lang': lang, 'kind': kind.name},
        files: [http.MultipartFile.fromBytes('file', bytes, filename: name)],
      );
      final text = ((res.data as Map?)?['text'] as String? ?? '').trim();
      text.isEmpty ? onProblem(VoiceProblem.noSpeech) : onWords(text, true);
    } on FunctionException catch (e) {
      final code = (e.details is Map ? (e.details as Map)['error'] : null) as String?;
      if (code == 'not_configured') {
        // Sarvam not set up yet: use the phone's own recognition for now.
        _useFallback = true;
        onProblem(VoiceProblem.noSpeech);
      } else {
        onProblem(code == 'limit' ? VoiceProblem.limit : VoiceProblem.network);
      }
    } catch (_) {
      onProblem(VoiceProblem.network);
    }
  }

  @override
  Future<void> stop() async => _useFallback ? _fallback.stop() : _finish?.call();
}

/// The phone's (or Chrome's) own speech recognition. Used only when Sarvam
/// is not set up, and in the sample version.
class DeviceVoice implements Voice {
  final _stt = SpeechToText();
  bool? _ready;

  /// Called when the phone stops listening (finished, silence or error).
  void Function()? _ended;

  static const _locales = {'mr': 'mr_IN', 'hi': 'hi_IN', 'en': 'en_IN'};

  @override
  Future<bool> start({
    required String lang,
    required VoiceKind kind,
    required void Function(String words, bool done) onWords,
    required void Function(VoiceProblem problem) onProblem,
    void Function()? onThinking,
  }) async {
    try {
      _ready ??= await _stt.initialize(
        onStatus: (s) {
          if (s == 'done' || s == 'notListening') _ended?.call();
        },
        onError: (_) => _ended?.call(),
      );
      if (_ready != true) return false;
      var finished = false;
      _ended = () {
        if (finished) return;
        finished = true;
        onProblem(VoiceProblem.noSpeech);
      };
      await _stt.listen(
        onResult: (r) {
          if (finished) return;
          if (r.finalResult) finished = true;
          onWords(r.recognizedWords, r.finalResult);
        },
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

/// Tests: "hears" a fixed sentence.
class FakeVoice implements Voice {
  FakeVoice([this.words = 'हिंगणघाट']);
  final String words;

  @override
  Future<bool> start({
    required String lang,
    required VoiceKind kind,
    required void Function(String words, bool done) onWords,
    required void Function(VoiceProblem problem) onProblem,
    void Function()? onThinking,
  }) async {
    onThinking?.call();
    onWords(words, true);
    return true;
  }

  @override
  Future<void> stop() async {}
}
