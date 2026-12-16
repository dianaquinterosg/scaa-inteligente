import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DictationButton extends StatelessWidget {
  const DictationButton({
    super.key,
    required this.controller,
    this.enabled = true,
  });
  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Dictar descripción',
    onPressed: enabled ? () => _dictate(context) : null,
    icon: const Icon(Icons.mic_none),
  );

  Future<void> _dictate(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final text = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DictationDialog(),
    );
    if (text == null || text.isEmpty || !context.mounted) return;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _DictationDialog extends StatefulWidget {
  const _DictationDialog();

  @override
  State<_DictationDialog> createState() => _DictationDialogState();
}

class _DictationDialogState extends State<_DictationDialog> {
  static const _channel = MethodChannel('scaa/dictation');
  String? _error;
  bool _finishing = false;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  Future<void> _listen() async {
    try {
      final text = await _channel.invokeMethod<String>('listen');
      if (!mounted || !_active) return;
      if (text != null && text.trim().isNotEmpty) {
        _active = false;
        Navigator.of(context).pop(text.trim());
      } else {
        setState(() => _error = 'No se reconoció ninguna palabra.');
      }
    } on PlatformException catch (error) {
      if (!mounted || !_active) return;
      setState(
        () => _error = switch (error.code) {
          'permission' =>
            'Activa el micrófono y el reconocimiento de voz en Ajustes.',
          'unavailable' =>
            'El reconocimiento de voz sin conexión no está disponible.',
          _ => 'No pudimos completar el dictado.',
        },
      );
    } on MissingPluginException {
      if (mounted && _active) {
        setState(
          () => _error = 'El dictado no está disponible en este dispositivo.',
        );
      }
    }
  }

  Future<void> _finish() async {
    setState(() => _finishing = true);
    try {
      await _channel.invokeMethod<void>('finish');
    } on PlatformException {
      if (mounted && _active) {
        setState(() => _error = 'No pudimos completar el dictado.');
      }
    } on MissingPluginException {
      if (mounted && _active) {
        setState(() => _error = 'El dictado no está disponible.');
      }
    }
  }

  Future<void> _cancel() async {
    if (!_active) return;
    _active = false;
    try {
      await _channel.invokeMethod<void>('cancel');
    } on PlatformException {
      // La ruta se cierra aunque la plataforma haya finalizado el reconocimiento.
    } on MissingPluginException {
      // Esta plataforma puede utilizar la entrada de texto.
    } finally {
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _cancel();
    },
    child: AlertDialog(
      title: const Text('Dictar descripción'),
      content: Text(
        _error == null
            ? (_finishing
                  ? 'Procesando lo que dijiste…'
                  : 'Habla y selecciona Terminar.')
            : '$_error Puedes escribir la descripción.',
      ),
      actions: [
        TextButton(
          onPressed: _cancel,
          child: Text(_error == null ? 'Cancelar' : 'Cerrar'),
        ),
        if (_error == null)
          FilledButton(
            onPressed: _finishing ? null : _finish,
            child: const Text('Terminar'),
          ),
      ],
    ),
  );
}
