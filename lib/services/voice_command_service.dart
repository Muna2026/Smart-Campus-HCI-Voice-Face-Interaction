import '../models/voice_command.dart';

class VoiceCommandService {
  VoiceCommand parse(String text) {
    final normalizedText = text.trim().toLowerCase();

    if (_containsAny(normalizedText, [
      'open schedule',
      'show schedule',
      'view schedule',
      'open my schedule',
      'show my schedule',
    ])) {
      return VoiceCommand(
        type: VoiceCommandType.openSchedule,
        originalText: text,
      );
    }

    if (_containsAny(normalizedText, [
      'open weather',
      'show weather',
      'current weather',
      'show current weather',
      'open current weather',
    ])) {
      return VoiceCommand(
        type: VoiceCommandType.openWeather,
        originalText: text,
      );
    }

    if (_containsAny(normalizedText, [
      'open news',
      'show news',
      'campus news',
      'open campus news',
      'show campus news',
    ])) {
      return VoiceCommand(type: VoiceCommandType.openNews, originalText: text);
    }

    if (_containsAny(normalizedText, ['stop listening', 'stop', 'cancel'])) {
      return VoiceCommand(
        type: VoiceCommandType.stopListening,
        originalText: text,
      );
    }

    return VoiceCommand(type: VoiceCommandType.unknown, originalText: text);
  }

  bool _containsAny(String text, List<String> phrases) {
    return phrases.any(text.contains);
  }
}
