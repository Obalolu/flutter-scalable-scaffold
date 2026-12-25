import 'package:flutter_test/flutter_test.dart';
import 'package:scaffold_app/core/validation/validators.dart';

void main() {
  test('email catches typos and lets real addresses through', () {
    for (final bad in [null, '', 'ada', 'ada@', 'ada@mail', 'a da@mail.com']) {
      expect(Validators.email(bad), isNotNull, reason: '$bad');
    }
    for (final good in ['ada@mail.com', ' ada+news@mail.co.uk ']) {
      expect(Validators.email(good), isNull, reason: good);
    }
  });

  test('required ignores spaces', () {
    expect(Validators.required('  '), isNotNull);
    expect(Validators.required('a'), isNull);
  });
}
