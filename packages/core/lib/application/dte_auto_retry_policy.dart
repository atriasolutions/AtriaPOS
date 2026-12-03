/// Política de reintento automático cola DTE (DEC-083, RF-051).
abstract final class DteAutoRetryPolicy {
  /// Intervalo mínimo entre ejecuciones automáticas.
  static const Duration minInterval = Duration(minutes: 2);

  static bool shouldRun({
    required DateTime now,
    DateTime? lastRun,
    required bool hasPending,
  }) {
    if (!hasPending) return false;
    if (lastRun == null) return true;
    return now.difference(lastRun) >= minInterval;
  }
}