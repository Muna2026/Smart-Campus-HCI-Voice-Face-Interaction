import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();

  bool _isInitialized = false;

  bool get isListening => _speechToText.isListening;

  Future<bool> initialize({
    void Function(String message)? onError,
    void Function(String status)? onStatus,
  }) async {
    if (_isInitialized) {
      return true;
    }

    _isInitialized = await _speechToText.initialize(
      onError: (error) {
        onError?.call(error.errorMsg);
      },
      onStatus: (status) {
        onStatus?.call(status);
      },
    );

    return _isInitialized;
  }

  Future<bool> startListening({
    required void Function(String text, bool isFinal) onResult,
    void Function(String message)? onError,
    void Function(String status)? onStatus,
  }) async {
    final isReady = await initialize(onError: onError, onStatus: onStatus);

    if (!isReady) {
      return false;
    }

    await _speechToText.listen(
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      listenOptions: stt.SpeechListenOptions(
        localeId: 'en_US',
        listenMode: stt.ListenMode.dictation,
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 5),
      ),
    );

    return true;
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
  }

  Future<void> cancelListening() async {
    await _speechToText.cancel();
  }
}
