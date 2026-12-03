import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

import 'test_helpers.dart';

void main() {
  test('fixture: three people, String postcode, double coordinates', () {
    final page = PeoplePage.fromJson(loadFixture());

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    for (final p in page.people) {
      expect(p.uuid, isNotEmpty);
      expect(p.postcode, isA<String>());
      expect(p.latitude, isA<double>());
      expect(p.longitude, isA<double>());
    }
    expect(page.people.first.fullName, isNotEmpty);
  });

  test('postcode as int and id.value null do not crash', () {
    final person = Person.fromJson({
      'name': {'first': 'Test', 'last': 'User'},
      'location': {
        'city': 'Oslo',
        'country': 'Norway',
        'postcode': 12345, // an int on purpose
        'coordinates': {'latitude': '-69.8246', 'longitude': '134.8719'},
      },
      'email': 't@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1990-01-01T00:00:00.000Z', 'age': 36},
      'phone': '1',
      'id': {'name': '', 'value': null}, // null on purpose
      'picture': {'large': 'l', 'thumbnail': 't'},
      'nat': 'NO',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
  });
}
