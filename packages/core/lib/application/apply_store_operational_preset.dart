import '../domain/domain.dart';
import 'get_store_operational_config.dart';
import 'update_store_operational_config.dart';

class ApplyStoreOperationalPresetInput {
  const ApplyStoreOperationalPresetInput({
    required this.storeId,
    required this.presetId,
  });

  final StoreId storeId;
  final StoreOperationalPresetId presetId;
}

class ApplyStoreOperationalPreset {
  ApplyStoreOperationalPreset(this._update);

  final UpdateStoreOperationalConfig _update;

  Future<StoreOperationalConfigResult> call(
    ApplyStoreOperationalPresetInput input,
  ) async {
    final preset = StoreOperationalPresetRegistry.resolve(input.presetId);
    return _update(
      UpdateStoreOperationalConfigInput(
        storeId: input.storeId,
        patch: preset.overrides,
        eventSummary: 'Atajo «${preset.displayName}» aplicado',
      ),
    );
  }
}