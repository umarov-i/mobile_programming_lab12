import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _host = 'randomuser.me';
  // login is included only because the uuid lives there
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed,
      'page': '$page',
      'results': '$results',
      'inc': _fields,
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    return _get(uri, PeoplePage.fromJson);
  }

  Future<T> _get<T>(Uri uri, T Function(Map<String, dynamic>) parse) async {
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw ApiException('Server answered ${response.statusCode}');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      // The service reports trouble as a 200-ish JSON object with an "error" key.
      if (json['error'] case final String message) {
        throw ApiException(message);
      }
      return parse(json);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The server took too long to answer. Please try again.');
    } on http.ClientException {
      throw const ApiException('No connection. Check your internet and try again.');
    } on FormatException {
      throw const ApiException('The server sent data we could not read.');
    } on TypeError {
      throw const ApiException('The server sent data in an unexpected format.');
    }
  }
}
