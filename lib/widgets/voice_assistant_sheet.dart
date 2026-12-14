import 'package:flutter/material.dart';

import '../models/voice_command.dart';
import '../services/speech_service.dart';
import '../services/voice_command_service.dart';

class VoiceAssistantSheet extends StatefulWidget {
  final ValueChanged<VoiceCommand> onCommand;

  const VoiceAssistantSheet({super.key, required this.onCommand});

  @override
  State<VoiceAssistantSheet> createState() => _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends State<VoiceAssistantSheet> {
  final _speechService = SpeechService();
  final _commandService = VoiceCommandService();

  String _recognizedText = '';
  String? _errorMessage;
  bool _isListening = false;
  bool _commandHandled = false;

  Future<void> _startListening() async {
    setState(() {
      _errorMessage = null;
      _recognizedText = '';
      _isListening = true;
      _commandHandled = false;
    });

    final started = await _speechService.startListening(
      onResult: (text, isFinal) {
        if (!mounted) {
          return;
        }

        final cleanedText = text.trim();

        setState(() {
          _recognizedText = cleanedText;
        });

        if (cleanedText.isEmpty || _commandHandled) {
          return;
        }

        final command = _commandService.parse(cleanedText);

        if (command.type != VoiceCommandType.unknown) {
          _commandHandled = true;
          widget.onCommand(command);

          if (command.type == VoiceCommandType.stopListening) {
            _stopListening();
          }

          return;
        }

        if (isFinal) {
          setState(() {
            _isListening = false;
            _errorMessage =
                'I did not understand the command. Try: Open schedule.';
          });
        }
      },
      onError: (message) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isListening = false;
          _errorMessage = message;
        });
      },
      onStatus: (status) {
        if (!mounted) {
          return;
        }

        if (status == 'notListening' || status == 'done') {
          setState(() {
            _isListening = false;
          });
        }
      },
    );

    if (!started && mounted) {
      setState(() {
        _isListening = false;
        _errorMessage = 'Microphone permission was denied or speech recognition is unavailable.';
      });
    }
  }

  Future<void> _stopListening() async {
    await _speechService.stopListening();

    if (!mounted) {
      return;
    }

    setState(() {
      _isListening = false;
    });
  }

  Future<void> _cancelListening() async {
    await _speechService.cancelListening();

    if (!mounted) {
      return;
    }

    setState(() {
      _isListening = false;
      _recognizedText = '';
    });
  }

  @override
  void dispose() {
    _speechService.cancelListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Voice Assistant',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Try: “Open schedule”, “Open weather”, or “Open news”.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              size: 72,
              color: _isListening
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              _isListening ? 'Listening...' : 'Press the button to speak.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _recognizedText.isEmpty
                    ? 'Recognized command will appear here.'
                    : _recognizedText,
                textAlign: TextAlign.center,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isListening ? _stopListening : _startListening,
                    icon: Icon(_isListening ? Icons.stop : Icons.mic),
                    label: Text(_isListening ? 'Stop' : 'Start listening'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton(
                    onPressed: _cancelListening,
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
