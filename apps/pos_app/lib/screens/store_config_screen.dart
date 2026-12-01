import 'dart:async';

import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

import '../config/store_config_sections.dart';
import '../config/store_operational_preset_diff.dart';
import '../di/pos_composition.dart';
import '../theme/atria_touch_targets.dart';
import '../widgets/section_header.dart';

class StoreConfigScreen extends StatefulWidget {
  const StoreConfigScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<StoreConfigScreen> createState() => _StoreConfigScreenState();
}

class _StoreConfigScreenState extends State<StoreConfigScreen> {
  StoreOperationalConfigResponse? _config;
  List<StoreOperationalPresetItemResponse> _presets = const [];
  String? _error;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final storeId = widget.composition.requireStoreId;
    final configResult =
        await widget.composition.storeService.getStoreOperationalConfig(storeId);
    final presetsResult =
        await widget.composition.storeService.listStoreOperationalPresets();
    if (!mounted) return;
    switch (configResult) {
      case ApiSuccess<StoreOperationalConfigResponse>(data: final data):
        final List<StoreOperationalPresetItemResponse> presets =
            switch (presetsResult) {
          ApiSuccess<ListStoreOperationalPresetsResponse>(data: final list) =>
            list.items,
          ApiFailure<ListStoreOperationalPresetsResponse>() =>
            const <StoreOperationalPresetItemResponse>[],
        };
        setState(() {
          _config = data;
          _presets = presets;
          _loading = false;
        });
      case ApiFailure<StoreOperationalConfigResponse>(error: final e):
        setState(() {
          _error = e.message;
          _loading = false;
        });
    }
  }

  Future<void> _patch(PatchStoreOperationalConfigRequest patch) async {
    setState(() => _saving = true);
    final result = await widget.composition.storeService.patchStoreOperationalConfig(
      widget.composition.requireStoreId,
      patch,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case ApiSuccess<StoreOperationalConfigResponse>(data: final data):
        setState(() => _config = data);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración guardada')),
        );
      case ApiFailure<StoreOperationalConfigResponse>(error: final e):
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  Future<void> _confirmPreset(StoreOperationalPresetItemResponse preset) async {
    final diff = buildPresetDiffLines(
      current: _config?.overrides,
      presetId: preset.presetId,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('store_config_preset_confirm_dialog'),
        title: Text('Aplicar atajo «${preset.displayName}»'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(preset.description),
              const SizedBox(height: 12),
              const Text(
                'Cambios respecto a la configuración actual:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...diff.map((line) => Text('· $line')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('store_config_preset_apply'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    final result = await widget.composition.storeService.applyStoreOperationalPreset(
      widget.composition.requireStoreId,
      ApplyStoreOperationalPresetRequest(presetId: preset.presetId),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case ApiSuccess<StoreOperationalConfigResponse>(data: final data):
        setState(() => _config = data);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('store_config_preset_applied_snackbar'),
            content: Text('Atajo «${preset.displayName}» aplicado'),
          ),
        );
      case ApiFailure<StoreOperationalConfigResponse>(error: final e):
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  bool _flag(String feature) =>
      _config?.effectiveFeatures.contains(feature) ?? false;

  Widget _toggle({
    required StoreConfigToggleDef def,
    required bool value,
    required bool? customized,
    required Future<void> Function(bool) onChanged,
  }) {
    final subtitle = customized != null
        ? '${def.subtitle}\nPersonalizado respecto a plantilla.'
        : def.subtitle;

    return SizedBox(
      height: kMinTouchHeight * (customized != null ? 2.4 : 2.2),
      child: SwitchListTile(
        key: def.key,
        title: Text(def.title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: _saving
            ? null
            : (next) async {
                await onChanged(next);
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sections = groupStoreConfigToggles();
    final overrides = _config?.overrides;
    final templateLabel = templateDisplayName(_config?.templateId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de tienda'),
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        templateLabel.isEmpty
                            ? 'Plantilla base: ${_config?.templateId ?? ''}'
                            : 'Plantilla base: $templateLabel',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 16),
                      AtriaSectionHeader(
                        key: const Key('store_config_presets_section'),
                        title: 'Atajos por tipo de negocio',
                        accentColor: scheme.primary,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Atajos de configuración; no cambian la plantilla base.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      for (final preset in _presets)
                        Card(
                          key: Key('store_config_preset_${preset.presetId}'),
                          child: ListTile(
                            title: Text(preset.displayName),
                            subtitle: Text(preset.description),
                            trailing: const Icon(Icons.chevron_right),
                            enabled: !_saving,
                            onTap: _saving ? null : () => _confirmPreset(preset),
                          ),
                        ),
                      const SizedBox(height: 16),
                      for (final entry in sections.entries) ...[
                        AtriaSectionHeader.forStoreSection(
                          section: entry.key,
                          key: Key('store_config_section_${entry.key.name}'),
                        ),
                        ...entry.value.map((def) {
                          return _toggle(
                            def: def,
                            value: _flag(def.feature),
                            customized: def.overrideValue(overrides),
                            onChanged: (next) => _patch(def.patch(next)),
                          );
                        }),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
    );
  }
}