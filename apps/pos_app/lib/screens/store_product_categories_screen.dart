import 'dart:async';

import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';

class StoreProductCategoriesScreen extends StatefulWidget {
  const StoreProductCategoriesScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<StoreProductCategoriesScreen> createState() =>
      _StoreProductCategoriesScreenState();
}

class _StoreProductCategoriesScreenState
    extends State<StoreProductCategoriesScreen> {
  List<StoreProductCategoryItemResponse> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final result = await widget.composition.productService
        .listStoreProductCategories(widget.composition.requireStoreId);
    if (!mounted) return;
    if (result case ApiSuccess<ListStoreProductCategoriesResponse>(data: final data)) {
      setState(() {
        _items = data.items;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _createCategory() async {
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => const _CreateCategoryDialog(),
    );
    if (name == null || name.isEmpty) return;

    final result = await widget.composition.productService
        .createStoreProductCategory(
      widget.composition.requireStoreId,
      CreateStoreProductCategoryRequest(name: name),
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<StoreProductCategoryItemResponse>():
        await _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Categoría creada: $name')),
        );
      case ApiFailure<StoreProductCategoryItemResponse>(error: final e):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías de catálogo')),
      floatingActionButton: FloatingActionButton(
        key: const Key('store_category_fab'),
        onPressed: _createCategory,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(
                  child: Text(
                    'Sin categorías. Cree una para organizar productos.',
                  ),
                )
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return ListTile(
                      key: Key('store_category_tile_${item.id}'),
                      title: Text(item.name),
                    );
                  },
                ),
    );
  }
}

class _CreateCategoryDialog extends StatefulWidget {
  const _CreateCategoryDialog();

  @override
  State<_CreateCategoryDialog> createState() => _CreateCategoryDialogState();
}

class _CreateCategoryDialogState extends State<_CreateCategoryDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva categoría'),
      content: TextField(
        key: const Key('store_category_name_field'),
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Nombre',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('store_category_create_button'),
          onPressed: _submit,
          child: const Text('Crear'),
        ),
      ],
    );
  }
}