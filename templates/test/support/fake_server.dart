// #if custom
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers requests without a network, and remembers them.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.answer);

  final FutureOr<ResponseBody> Function(RequestOptions request) answer;
  final asked = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? _, Future<void>? _) async {
    asked.add(options);
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    'content-type': ['application/json'],
  },
);
// #endif
