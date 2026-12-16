import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../backend_client.dart';
import 'catalog_api.dart';
import 'catalog_controls.dart';

typedef GeneratedPictogram = ({Pictogram item, Uint8List image});
typedef PictogramGenerator = Future<GeneratedPictogram?> Function(
  String label,
  Future<void> cancelled,
);

Future<GeneratedPictogram?> requestGeneratedPictogram(
  String label,
  Future<void> cancelled, {
  BackendClient? client,
}) async {
  final data = await (client ?? BackendClient()).requestJson(
    'POST',
    '/api/v1/pictograms/generate',
    body: {'label': label},
    responseTimeout: const Duration(seconds: 126),
    cancelled: cancelled,
  ) as Map<String, dynamic>?;
  if (data == null) return null;
  return (
    item: Pictogram(
      label: data['label'] as String,
      imagePath: '',
      generationProof: data['generation_proof'] as String,
    ),
    image: base64Decode(data['image_base64'] as String),
  );
}

Future<GeneratedPictogram?> showGeneratedPictogram(
  BuildContext context,
  String label,
  PictogramGenerator generate,
) async {
  final cancel = Completer<void>();
  final request = Future<GeneratedPictogram?>.sync(
    () => generate(label, cancel.future),
  );
  try {
    return await showDialog<GeneratedPictogram>(
      context: context,
      barrierDismissible: false,
      builder: (context) => FutureBuilder<GeneratedPictogram?>(
        future: request,
        builder: (context, snapshot) {
          final waiting = snapshot.connectionState != ConnectionState.done;
          final proposal = snapshot.data;
          return AlertDialog(
            title: const Text('Generación de pictograma'),
            content: waiting
                ? const LinearProgressIndicator(
                    semanticsLabel: 'Generando imagen',
                  )
                : Text(
                    proposal != null
                        ? 'La imagen está lista para revisión.'
                        : catalogError(
                            snapshot.error ?? const FormatException(),
                            'No pudimos generar la imagen. Puedes volver a buscar o importar.',
                          ),
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              if (proposal != null)
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(proposal),
                  child: const Text('Revisar propuesta'),
                ),
            ],
          );
        },
      ),
    );
  } finally {
    cancel.complete();
  }
}
