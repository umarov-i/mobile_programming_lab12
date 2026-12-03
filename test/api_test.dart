import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/people_api.dart';

import 'test_helpers.dart';

void main() {
  test('an {"error": ...} body makes getPeople throw ApiException', () {
    final api = apiAnswering(200, {'error': 'down'});
    expect(api.getPeople(seed: 'lab12'), throwsA(isA<ApiException>()));
  });

  test('getPeople returns the people of a mocked page', () async {
    final page = await apiAnswering(200, loadFixture()).getPeople(seed: 'lab12');
    expect(page.people, hasLength(3));
  });
}
