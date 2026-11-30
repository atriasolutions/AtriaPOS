import '../domain/domain.dart';

class ListStoreOperationalPresets {
  List<StoreOperationalPresetDefinition> call() =>
      StoreOperationalPresetRegistry.catalog();
}