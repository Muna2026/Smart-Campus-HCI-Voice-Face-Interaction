enum VoiceCommandType {
  openSchedule,
  openWeather,
  openNews,
  stopListening,
  unknown,
}

class VoiceCommand {
  final VoiceCommandType type;
  final String originalText;

  const VoiceCommand({required this.type, required this.originalText});
}
