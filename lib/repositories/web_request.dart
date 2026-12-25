import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../services/ports.dart';

const _timeout = Duration(seconds: 20);
const _maxAnswerBytes = 10000000;
const _headers = {'User-Agent': 'Paroles/2.0.0'};

/// Returns the answer, or null for a status in [notFoundCodes].
///
/// Sends a POST when there is a form. Throws [ServiceUnavailable] for any failure.
Future<Uint8List?> requestBytes(
  http.Client client,
  Uri url, {
  Map<String, String>? form,
  Set<int> notFoundCodes = const {},
}) async {
  final http.Response response;
  try {
    response =
        await (form == null
                ? client.get(url, headers: _headers)
                : client.post(url, headers: _headers, body: form))
            .timeout(_timeout);
  } on IOException catch (error) {
    throw ServiceUnavailable('$error');
  } on TimeoutException catch (error) {
    throw ServiceUnavailable('$error');
  } on http.ClientException catch (error) {
    throw ServiceUnavailable('$error');
  }
  if (notFoundCodes.contains(response.statusCode)) return null;
  if (response.statusCode != 200) {
    throw ServiceUnavailable('HTTP ${response.statusCode}');
  }
  if (response.bodyBytes.length > _maxAnswerBytes) {
    throw const ServiceUnavailable('The answer is too large');
  }
  return response.bodyBytes;
}

Future<Object?> requestJson(
  http.Client client,
  Uri url, {
  Map<String, String>? form,
  Set<int> notFoundCodes = const {},
}) async {
  final answer = await requestBytes(
    client,
    url,
    form: form,
    notFoundCodes: notFoundCodes,
  );
  if (answer == null) return null;
  try {
    return jsonDecode(utf8.decode(answer));
  } on FormatException {
    throw const ServiceUnavailable('The answer is not JSON');
  }
}
