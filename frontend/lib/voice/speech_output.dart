import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SpeakLabel extends StatelessWidget {
  const SpeakLabel({super.key, required this.label});
  final String label;

  static const _channel = MethodChannel('scaa/speech_output');

  Future<void> _speak(BuildContext context) async {
    try {
      await _channel.invokeMethod<void>('speak', label);
    } on PlatformException {
      if (context.mounted) _unavailable(context);
    } on MissingPluginException {
      if (context.mounted) _unavailable(context);
    }
  }

  void _unavailable(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('La voz no está disponible en este dispositivo.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: 'Escuchar $label',
    onPressed: () => _speak(context),
    icon: const Icon(Icons.volume_up_outlined),
    constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
  );
}
