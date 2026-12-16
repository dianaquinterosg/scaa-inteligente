import 'package:flutter/material.dart';

import 'admin_session.dart';
import 'backend_client.dart';

class AdminDialog extends StatefulWidget {
  const AdminDialog({super.key, required this.access});

  final AdminAccess access;

  @override
  State<AdminDialog> createState() => _AdminDialogState();
}

class _AdminDialogState extends State<AdminDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_busy || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.access.signIn(_password.text);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        _password.clear();
        setState(() {
          _busy = false;
          _error = switch (error) {
            ApiException() => error.message,
            FormatException() => error.message,
            _ => 'No pudimos conectar con el servidor.',
          };
        });
      }
    }
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: const Text('Entrar a administración'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('admin-password'),
            controller: _password,
            enabled: !_busy,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            keyboardType: TextInputType.visiblePassword,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Contraseña administrativa',
            ),
          ),
          if (_busy)
            const LinearProgressIndicator(
              semanticsLabel: 'Verificando contraseña',
            ),
          if (_error != null) Semantics(liveRegion: true, child: Text(_error!)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: const Text('Confirmar acceso'),
        ),
      ],
    ),
  );
}
