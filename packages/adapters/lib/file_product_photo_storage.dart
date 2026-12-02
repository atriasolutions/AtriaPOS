import 'dart:io';

import 'package:core/atria_pos_core.dart';
import 'package:path/path.dart' as p;

/// Fotos de producto en disco junto a la base (RF-108).
class FileProductPhotoStorage implements ProductPhotoStorage {
  FileProductPhotoStorage(this._dataRoot);

  final String _dataRoot;

  @override
  Future<String> saveProductPhoto(
    StoreId storeId,
    ProductId productId,
    List<int> imageBytes,
    String fileExtension,
  ) async {
    final relative = 'product-photos/$storeId/$productId.$fileExtension';
    final file = File(p.join(_dataRoot, relative));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(imageBytes, flush: true);
    return relative;
  }

  @override
  Future<void> deletePhoto(String relativePath) async {
    final file = File(p.join(_dataRoot, relativePath));
    if (file.existsSync()) {
      await file.delete();
    }
  }

  @override
  Future<List<int>?> readPhoto(String relativePath) async {
    final file = File(p.join(_dataRoot, relativePath));
    if (!file.existsSync()) return null;
    return file.readAsBytes();
  }

  @override
  String? resolveAbsolutePath(String? relativePath) {
    if (relativePath == null) return null;
    return p.normalize(p.join(_dataRoot, relativePath));
  }
}