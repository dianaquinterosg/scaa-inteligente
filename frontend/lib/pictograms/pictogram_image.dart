import 'package:flutter/material.dart';

import 'catalog_api.dart';

class PictogramImage extends StatelessWidget {
  const PictogramImage({super.key, required this.url});
  final Uri url;

  @override
  Widget build(BuildContext context) => Image.network(
    url.toString(),
    fit: BoxFit.contain,
    cacheWidth: 320,
    excludeFromSemantics: true,
    errorBuilder: (context, error, stack) =>
        const Center(child: Text('Imagen no disponible')),
  );
}

class PictogramThumbnail extends StatelessWidget {
  const PictogramThumbnail({
    super.key,
    required this.catalog,
    required this.item,
  });

  final CatalogStore catalog;
  final Pictogram item;

  @override
  Widget build(BuildContext context) => item.id != null
      ? PictogramImage(url: catalog.imageUrl(item))
      : _CandidateThumbnail(
          key: ValueKey(item.imagePath),
          catalog: catalog,
          item: item,
        );
}

class _CandidateThumbnail extends StatefulWidget {
  const _CandidateThumbnail({
    super.key,
    required this.catalog,
    required this.item,
  });

  final CatalogStore catalog;
  final Pictogram item;

  @override
  State<_CandidateThumbnail> createState() => _CandidateThumbnailState();
}

class _CandidateThumbnailState extends State<_CandidateThumbnail> {
  late final _image = widget.catalog.preview(widget.item);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _image,
    builder: (context, snapshot) {
      final image = snapshot.data;
      if (image != null) {
        return Image.memory(
          image,
          fit: BoxFit.contain,
          cacheWidth: 320,
          excludeFromSemantics: true,
        );
      }
      if (snapshot.hasError) {
        return const Center(child: Text('Imagen no disponible'));
      }
      return const SizedBox.shrink();
    },
  );
}
