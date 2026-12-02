import 'dart:typed_data';

import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';
import '../util/api_failure_handler.dart';

/// Miniatura o placeholder de foto de producto (vía API local).
class ProductPhotoView extends StatelessWidget {
  const ProductPhotoView({
    super.key,
    required this.composition,
    required this.productId,
    this.photoLocalPath,
    this.size = 120,
  });

  final PosComposition composition;
  final String productId;
  final String? photoLocalPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoLocalPath != null && photoLocalPath!.isNotEmpty;
    if (!hasPhoto) {
      return SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.image_outlined,
            size: size * 0.35,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return FutureBuilder<ApiResult<ProductPhotoBytesResponse>>(
      future: composition.productService.getProductPhotoBytes(
        composition.requireStoreId,
        productId,
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        return switch (snapshot.data!) {
          ApiSuccess<ProductPhotoBytesResponse>(data: final data) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                Uint8List.fromList(data.bytes),
                width: size,
                height: size,
                fit: BoxFit.cover,
                key: Key('product_photo_image_$productId'),
                gaplessPlayback: true,
              ),
            ),
          ApiFailure<ProductPhotoBytesResponse>() => SizedBox(
              width: size,
              height: size,
              child: Icon(
                Icons.broken_image_outlined,
                size: size * 0.35,
              ),
            ),
        };
      },
    );
  }
}

/// Subir / quitar foto (supervisor o dueño).
class ProductPhotoSection extends StatefulWidget {
  const ProductPhotoSection({
    super.key,
    required this.composition,
    required this.productId,
    required this.photoLocalPath,
    this.onPhotoChanged,
  });

  final PosComposition composition;
  final String productId;
  final String? photoLocalPath;
  final void Function(String? photoLocalPath)? onPhotoChanged;

  @override
  State<ProductPhotoSection> createState() => _ProductPhotoSectionState();
}

class _ProductPhotoSectionState extends State<ProductPhotoSection> {
  late String? _photoLocalPath;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _photoLocalPath = widget.photoLocalPath;
  }

  @override
  void didUpdateWidget(covariant ProductPhotoSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoLocalPath != widget.photoLocalPath) {
      _photoLocalPath = widget.photoLocalPath;
    }
  }

  bool get _canEdit {
    final role = widget.composition.sessionProvider.current?.role;
    if (role == null) return false;
    return AuthPolicy.allows(role, Permission.configurarCatalogo);
  }

  Future<void> _pickPhoto() async {
    const typeGroup = XTypeGroup(
      label: 'Imágenes',
      mimeTypes: ['image/jpeg', 'image/png'],
      extensions: ['jpg', 'jpeg', 'png'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => _busy = true);
    final result = await widget.composition.productService.setProductPhoto(
      widget.composition.requireStoreId,
      widget.productId,
      SetProductPhotoRequest(imageBytes: bytes),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case ApiSuccess<ProductResponse>(data: final data):
        setState(() => _photoLocalPath = data.photoLocalPath);
        widget.onPhotoChanged?.call(data.photoLocalPath);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            key: Key('product_photo_success'),
            content: Text('Foto guardada.'),
          ),
        );
      case ApiFailure<ProductResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  Future<void> _clearPhoto() async {
    setState(() => _busy = true);
    final result = await widget.composition.productService.clearProductPhoto(
      widget.composition.requireStoreId,
      widget.productId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case ApiSuccess<ProductResponse>():
        setState(() => _photoLocalPath = null);
        widget.onPhotoChanged?.call(null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto eliminada.')),
        );
      case ApiFailure<ProductResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        _photoLocalPath != null && _photoLocalPath!.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Foto del producto',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductPhotoView(
              composition: widget.composition,
              productId: widget.productId,
              photoLocalPath: _photoLocalPath,
            ),
            if (_canEdit) ...[
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('product_photo_pick_button'),
                      onPressed: _busy ? null : _pickPhoto,
                      icon: const Icon(Icons.photo_outlined),
                      label: const Text('Subir foto'),
                    ),
                    if (hasPhoto) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        key: const Key('product_photo_clear_button'),
                        onPressed: _busy ? null : _clearPhoto,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Quitar foto'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'JPEG o PNG, máximo 2 MB. Se guarda solo en este equipo.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}