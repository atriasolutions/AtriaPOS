import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('SC-235-04 normalize a mayúsculas', () {
    expect(ProductShortPlu.normalize(' ab-12 '), 'AB-12');
    expect(ProductShortPlu.normalize(''), isNull);
  });
}