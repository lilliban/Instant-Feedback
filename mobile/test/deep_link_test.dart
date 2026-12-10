import 'package:flutter_test/flutter_test.dart';
import 'package:instant_feedback/deep_link.dart';

void main() {
  const id = '3f2b8c1e-5a4d-4e8f-9b0a-1c2d3e4f5a6b';

  test('reads the company id from tag and QR links', () {
    for (final link in [
      'instantfeedback://c/$id',
      'https://example.test/c/$id',
      '/c/$id',
      '/$id',
    ]) {
      expect(companyIdFromLink(link), id, reason: link);
    }
  });

  test('rejects anything that is not a company link', () {
    for (final link in [
      null,
      '/',
      'instantfeedback://c/',
      'instantfeedback://c/../admin',
      'https://example.test/x/y/$id',
      '/c/123',
    ]) {
      expect(companyIdFromLink(link), isNull, reason: '$link');
    }
  });
}
