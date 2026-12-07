import 'dart:io';

/// Rutas y red para piloto companion en smartphone (LAN).
abstract final class CompanionLanConfig {
  /// Carpeta del cliente servido en `/companion/` (`companion_html` o PWA build).
  static const webRootFromEnvironment = String.fromEnvironment(
    'COMPANION_WEB_ROOT',
    defaultValue: '',
  );

  /// IP mostrada en el QR (--dart-define=COMPANION_LAN_HOST).
  static const advertisedHostOverride = String.fromEnvironment(
    'COMPANION_LAN_HOST',
    defaultValue: '',
  );

  /// Puerto TCP (--dart-define=COMPANION_LAN_PORT; default 8765 DEC-059).
  static const lanPort = int.fromEnvironment(
    'COMPANION_LAN_PORT',
    defaultValue: 8765,
  );

  /// Bind del socket (default escucha en todas las interfaces).
  static const bindHost = String.fromEnvironment(
    'COMPANION_LAN_BIND',
    defaultValue: '0.0.0.0',
  );

  /// Solo para tests (SLICE-113).
  static Directory? Function()? resolveWebRootOverride;

  static Directory? resolveCompanionWebRoot() {
    final override = resolveWebRootOverride;
    if (override != null) return override();
    return selectCompanionWebRoot(
      environmentRoot: webRootFromEnvironment,
      candidates: _rootCandidates(),
      besideExecutable: _resolveBesideExecutable(),
    );
  }

  static bool hasValidCompanionWebBuild() =>
      resolveCompanionWebRoot() != null;

  /// Elige la carpeta de la PWA.
  /// Solo se aceptan carpetas con `index.html` (SC-113-01).
  static Directory? selectCompanionWebRoot({
    required String environmentRoot,
    required Iterable<String> candidates,
    Directory? besideExecutable,
  }) {
    final fromEnv = environmentRoot.trim();
    if (fromEnv.isNotEmpty) {
      final dir = Directory(fromEnv);
      if (_isValidWebBuild(dir)) return dir;
    }
    for (final candidate in candidates) {
      final dir = Directory(candidate);
      if (_isValidWebBuild(dir)) return dir;
    }
    if (besideExecutable != null && _isValidWebBuild(besideExecutable)) {
      return besideExecutable;
    }
    return null;
  }

  static bool _isValidWebBuild(Directory dir) {
    if (!dir.existsSync()) return false;
    return File('${dir.path}${Platform.pathSeparator}index.html').existsSync();
  }

  static Directory? _resolveBesideExecutable() {
    try {
      final exe = File(Platform.resolvedExecutable);
      var dir = exe.parent;
      if (Platform.isMacOS) {
        final resources = Directory(
          '${dir.path}${Platform.pathSeparator}..${Platform.pathSeparator}Resources${Platform.pathSeparator}companion_html',
        );
        if (_isValidWebBuild(resources)) return resources;
      }
      for (var i = 0; i < 10; i++) {
        final html = Directory(
          '${dir.path}${Platform.pathSeparator}apps${Platform.pathSeparator}companion_html',
        );
        if (_isValidWebBuild(html)) return html;
        final web = Directory(
          '${dir.path}${Platform.pathSeparator}apps${Platform.pathSeparator}companion_web${Platform.pathSeparator}build${Platform.pathSeparator}web',
        );
        if (_isValidWebBuild(web)) return web;
        final web2 = Directory(
          '${dir.path}${Platform.pathSeparator}companion_web${Platform.pathSeparator}build${Platform.pathSeparator}web',
        );
        if (_isValidWebBuild(web2)) return web2;
        final html2 = Directory(
          '${dir.path}${Platform.pathSeparator}companion_html',
        );
        if (_isValidWebBuild(html2)) return html2;
        dir = dir.parent;
      }
    } catch (_) {}
    return null;
  }

  static Iterable<String> _rootCandidates() {
    final cwd = Directory.current.path;
    final sep = Platform.pathSeparator;
    return [
      '$cwd${sep}..${sep}..${sep}apps${sep}companion_html',
      '$cwd${sep}apps${sep}companion_html',
      '$cwd${sep}companion_html',
      '$cwd${sep}..${sep}..${sep}apps${sep}companion_web${sep}build${sep}web',
      '$cwd${sep}apps${sep}companion_web${sep}build${sep}web',
      '$cwd${sep}companion_web${sep}build${sep}web',
    ];
  }

  /// Solo para tests (SLICE-114).
  static String? advertisedHostOverrideForTests;

  /// Puerto companion en tests (0 = efímero). Evita choque con POS en 8765.
  static int? lanPortOverrideForTests;

  static String resolveAdvertisedHostSync() {
    final testOverride = advertisedHostOverrideForTests;
    if (testOverride != null && testOverride.trim().isNotEmpty) {
      return testOverride.trim();
    }
    final override = advertisedHostOverride.trim();
    if (override.isNotEmpty) return override;
    try {
      final interfaces = _listNetworkInterfacesBlocking();
      return _pickAdvertisedHostFromInterfaces(interfaces);
    } catch (_) {}
    return InternetAddress.loopbackIPv4.address;
  }

  static List<NetworkInterface> _listNetworkInterfacesBlocking() {
    List<NetworkInterface>? result;
    Object? error;
    NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLinkLocal: false,
    )
        .then((value) => result = value)
        .catchError((Object e) => error = e);
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (result == null && error == null) {
      if (DateTime.now().isAfter(deadline)) break;
      sleep(const Duration(milliseconds: 5));
    }
    if (result != null) return result!;
    if (error != null) throw error!;
    return [];
  }

  static Future<String> resolveAdvertisedHost() async {
    return (await resolveAdvertisedEndpoint()).host;
  }

  /// Host e interfaz para el QR (SLICE-126/127).
  static Future<CompanionAdvertisedEndpoint> resolveAdvertisedEndpoint() async {
    final testOverride = advertisedHostOverrideForTests;
    if (testOverride != null && testOverride.trim().isNotEmpty) {
      return CompanionAdvertisedEndpoint(
        host: testOverride.trim(),
      );
    }
    final override = advertisedHostOverride.trim();
    if (override.isNotEmpty) {
      return CompanionAdvertisedEndpoint(host: override);
    }
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
      return _pickEndpointFromInterfaces(interfaces);
    } catch (_) {}
    return CompanionAdvertisedEndpoint(
      host: InternetAddress.loopbackIPv4.address,
    );
  }

  /// Prioriza la mejor IPv4 entre candidatos (SLICE-114).
  static String pickAdvertisedHostIpv4({
    required String hostOverride,
    required Iterable<({String interfaceName, String ipv4})> addresses,
  }) {
    return pickAdvertisedEndpointIpv4(
      hostOverride: hostOverride,
      addresses: addresses,
    ).host;
  }

  /// IPv4 e interfaz ganadora (SLICE-127).
  static CompanionAdvertisedEndpoint pickAdvertisedEndpointIpv4({
    required String hostOverride,
    required Iterable<({String interfaceName, String ipv4})> addresses,
  }) {
    final override = hostOverride.trim();
    if (override.isNotEmpty) {
      return CompanionAdvertisedEndpoint(host: override);
    }
    var bestIp = '';
    var bestName = '';
    var bestScore = -1 << 30;
    for (final entry in addresses) {
      final raw = entry.ipv4;
      if (raw.startsWith('169.254.')) continue;
      final score = companionLanScoreInterface(entry.interfaceName, raw);
      if (score > bestScore) {
        bestScore = score;
        bestIp = raw;
        bestName = entry.interfaceName;
      }
    }
    if (bestIp.isNotEmpty) {
      return CompanionAdvertisedEndpoint(
        host: bestIp,
        interfaceName: bestName.isEmpty ? null : bestName,
      );
    }
    return CompanionAdvertisedEndpoint(
      host: InternetAddress.loopbackIPv4.address,
    );
  }

  static CompanionAdvertisedEndpoint _pickEndpointFromInterfaces(
    List<NetworkInterface> interfaces,
  ) {
    final entries = <({String interfaceName, String ipv4})>[];
    for (final interface in interfaces) {
      for (final addr in interface.addresses) {
        if (addr.isLoopback) continue;
        entries.add((interfaceName: interface.name, ipv4: addr.address));
      }
    }
    return pickAdvertisedEndpointIpv4(
      hostOverride: '',
      addresses: entries,
    );
  }

  static String _pickAdvertisedHostFromInterfaces(
    List<NetworkInterface> interfaces,
  ) {
    return _pickEndpointFromInterfaces(interfaces).host;
  }

  /// Prioriza USB tether (RNDIS) y redes 192.168.42.x típicas de Android.
  static int companionLanScoreInterface(String interfaceName, String ipv4) {
    final name = interfaceName.toLowerCase();
    var score = 0;
    if (name.contains('rndis') ||
        name.contains('remote ndis') ||
        name.contains('android') ||
        name.contains('usb ethernet')) {
      score += 120;
    }
    if (ipv4.startsWith('192.168.42.') ||
        ipv4.startsWith('192.168.43.') ||
        ipv4.startsWith('192.168.57.')) {
      score += 90;
    } else if (ipv4.startsWith('192.168.')) {
      score += 50;
    } else if (ipv4.startsWith('10.')) {
      score += 15;
    }
    if (name.contains('ethernet') ||
        name.contains('wi-fi') ||
        name.contains('wifi')) {
      score += 45;
    }
    if (name.contains('vmware') ||
        name.contains('virtual') ||
        name.contains('hyper-v') ||
        name.contains('vethernet') ||
        name.contains('bluetooth') ||
        name.contains('miniport')) {
      score -= 100;
    }
    return score;
  }
}

/// IP anunciada en el QR y nombre de adaptador si se autodetectó.
class CompanionAdvertisedEndpoint {
  const CompanionAdvertisedEndpoint({
    required this.host,
    this.interfaceName,
  });

  final String host;
  final String? interfaceName;
}