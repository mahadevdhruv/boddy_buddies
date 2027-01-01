import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/certificates.dart';
import 'package:body_buddies/data/progress.dart';

/// The certificate is English only on purpose: its PDF font cannot draw
/// Gujarati or Devanagari. These tests make sure it still prints, and that the
/// words come from the child's real progress.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
  });

  test('a new child gets a kind starting title', () {
    expect(CertificateBuilder.achievementTitle(), 'Bright beginner');
  });

  test('a maths star total changes the title', () async {
    await Progress.instance.addStars('maths', 30);
    expect(CertificateBuilder.achievementTitle(), 'Maths champion');
  });

  test('the certificate builds a PDF', () async {
    final bytes = await CertificateBuilder.build();
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });
}
