import 'package:flutter_tts/flutter_tts.dart';

/// Asistan yanıtlarını Türkçe sesli okur.
class SpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  final _tts = FlutterTts();
  bool _ready = false;

  Future<void> _ensureReady() async {
    if (_ready) return;
    _ready = true;
    await _tts.setLanguage('tr-TR');
    await _tts.setSpeechRate(0.5);
  }

  Future<void> speak(String text) async {
    await _ensureReady();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
