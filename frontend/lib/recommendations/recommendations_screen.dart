import 'package:flutter/material.dart';

import '../backend_client.dart';
import '../design/scaa_components.dart';
import '../design/scaa_theme.dart';
import '../pictograms/catalog_api.dart';
import '../pictograms/catalog_controls.dart';
import '../pictograms/pictogram_editor.dart';
import '../pictograms/pictogram_image.dart';

typedef RecommendationBatch = ({List<Pictogram> suggestions, String status});

class RecommendationApi {
  RecommendationApi([BackendClient? client])
    : _client = client ?? BackendClient();

  final BackendClient _client;

  Future<RecommendationBatch> load() async {
    final result = await _client.requestJson(
      'POST',
      '/api/v1/recommendations',
      responseTimeout: const Duration(seconds: 155),
    ) as Map<String, dynamic>;
    return (
      suggestions: (result['suggestions'] as List)
          .map((item) => Pictogram.fromJson(item as Map<String, dynamic>))
          .toList(),
      status: result['status'] as String,
    );
  }
}

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({
    super.key,
    required this.catalog,
    required this.load,
    required this.onExitAdministration,
  });

  final CatalogStore catalog;
  final Future<RecommendationBatch> Function() load;
  final VoidCallback onExitAdministration;

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  List<Pictogram> _items = [];
  String? _status;
  String? _error;
  bool _busy = false;
  bool _reviewing = false;

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final batch = await widget.load();
      if (!mounted) return;
      setState(() {
        _items = batch.suggestions;
        _status = batch.status;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = catalogError(
            error,
            'No pudimos obtener recomendaciones. Reintenta.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _review(Pictogram item) async {
    setState(() => _reviewing = true);
    try {
      final categories = await widget.catalog.categories();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final approved = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => PictogramEditor(
            store: widget.catalog,
            categories: categories,
            item: item,
          ),
        ),
      );
      if (mounted && approved != null) {
        setState(() => _items.remove(item));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(approved)));
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = catalogError(
            error,
            'No pudimos abrir la recomendación. Reintenta.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _reviewing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_busy && !_reviewing;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SCAA · Recomendaciones'),
        actions: [ScaaExitAdministration(onExit: widget.onExitAdministration)],
      ),
      body: SafeArea(
        child: ScaaWidth(
          maxWidth: ScaaLayout.contentWidth,
          child: ListView(
            padding: const EdgeInsets.all(ScaaLayout.section),
            children: [
              const ScaaModeBanner(administration: true),
              const SizedBox(height: ScaaLayout.gap),
              ScaaSection(
                title: 'Vocabulario recomendado',
                icon: Icons.lightbulb_outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ScaaLayout.gap,
                  children: [
                    const Text(
                      'Obtén sugerencias a partir del contexto confirmado del perfil.',
                    ),
                    FilledButton.icon(
                      onPressed: enabled ? _load : null,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Obtener recomendaciones'),
                    ),
                    if (_busy || _reviewing)
                      const LinearProgressIndicator(
                        semanticsLabel: 'Consultando recomendaciones',
                      ),
                    if (_error != null)
                      ScaaNotice(_error!, kind: ScaaNoticeKind.error),
                    if (_status == 'no_context')
                      const ScaaNotice(
                        'Registra intereses, actividades o rutinas frecuentes en Perfil y contexto.',
                      ),
                    if (_status == 'partial_unavailable')
                      const ScaaNotice(
                        'ARASAAC no pudo completar todas las consultas. Puedes reintentar.',
                      ),
                    if (_status == 'ok' && _items.isEmpty)
                      const ScaaNotice(
                        'No hay sugerencias nuevas para revisar.',
                      ),
                    for (final item in _items)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(ScaaLayout.gap),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: ScaaLayout.small,
                            children: [
                              SizedBox(
                                height: 112,
                                width: 112,
                                child: PictogramThumbnail(
                                  catalog: widget.catalog,
                                  item: item,
                                ),
                              ),
                              Text(
                                item.label,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              if (item.attribution case final attribution?)
                                Text(attribution),
                              Wrap(
                                spacing: ScaaLayout.small,
                                runSpacing: ScaaLayout.small,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: enabled
                                        ? () => _review(item)
                                        : null,
                                    child: const Text('Revisar y aceptar'),
                                  ),
                                  OutlinedButton(
                                    onPressed: enabled
                                        ? () => setState(
                                            () => _items.remove(item),
                                          )
                                        : null,
                                    child: const Text('Rechazar'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
