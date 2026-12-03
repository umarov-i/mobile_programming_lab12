import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

Map<String, dynamic> loadFixture() =>
    jsonDecode(File('test/fixtures/people.json').readAsStringSync()) as Map<String, dynamic>;

List<Person> fixturePeople() => PeoplePage.fromJson(loadFixture()).people;

/// A PeopleApi whose HTTP client always answers [status] with [body] as JSON.
PeopleApi apiAnswering(int status, Object body) => PeopleApi(
      client: MockClient((_) async => http.Response(
            jsonEncode(body),
            status,
            headers: {'content-type': 'application/json; charset=utf-8'},
          )),
    );
