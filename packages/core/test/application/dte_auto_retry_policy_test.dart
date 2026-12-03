import 'package:core/application/application.dart';
import 'package:test/test.dart';

void main() {
  test('SC-243-02 debounce auto-retry cola DTE', () {
    final now = DateTime.utc(2026, 12, 3, 12, 0);
    expect(
      DteAutoRetryPolicy.shouldRun(
        now: now,
        hasPending: true,
      ),
      isTrue,
    );
    expect(
      DteAutoRetryPolicy.shouldRun(
        now: now,
        lastRun: now.subtract(const Duration(minutes: 1)),
        hasPending: true,
      ),
      isFalse,
    );
    expect(
      DteAutoRetryPolicy.shouldRun(
        now: now,
        lastRun: now.subtract(const Duration(minutes: 2)),
        hasPending: true,
      ),
      isTrue,
    );
    expect(
      DteAutoRetryPolicy.shouldRun(
        now: now,
        hasPending: false,
      ),
      isFalse,
    );
  });
}