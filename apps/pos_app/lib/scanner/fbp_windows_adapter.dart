import 'fbp_windows_adapter_stub.dart'
    if (dart.library.js) 'fbp_windows_adapter_stub.dart'
    if (dart.library.io) 'fbp_windows_adapter_desktop.dart' as impl;

/// Registra el adaptador BLE de Windows (no-op en macOS/Linux).
void registerFlutterBluePlusWindows() =>
    impl.registerFlutterBluePlusWindowsImpl();