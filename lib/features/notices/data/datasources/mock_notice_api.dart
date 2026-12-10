import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../../../core/demo/demo_options.dart';
import '../../../../core/network/network_status.dart';
import 'read_state_store.dart';

typedef SeedLoader = Future<String> Function();

/// A local HTTP client that never opens a network socket. Requests are
/// serialized so reads, bulk writes and persistence cannot race each other.
class MockNoticeApi extends http.BaseClient {
  MockNoticeApi({
    required ReadStateStore store,
    required NetworkStatus network,
    required DemoOptions options,
    SeedLoader? seedLoader,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 650),
  })  : _store = store,
        _network = network,
        _options = options,
        _seedLoader = seedLoader ??
            (() => rootBundle.loadString('assets/mock/notices.json'));

  final ReadStateStore _store;
  final NetworkStatus _network;
  final DemoOptions _options;
  final SeedLoader _seedLoader;
  final Duration loadDelay;
  final Duration saveDelay;

  List<Map<String, dynamic>>? _seed;
  Map<String, bool> _readFlags = {};
  Future<void> _tail = Future<void>.value();
  bool _closed = false;

  Future<void> _initialize() async {
    if (_seed != null) return;
    final json = jsonDecode(await _seedLoader()) as Map<String, dynamic>;
    final rows = (json['notices'] as List<dynamic>)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
    final persisted = await _store.load();
    _readFlags = {
      for (final row in rows)
        (row['id'] as String): persisted[row['id']] ?? (row['is_read'] as bool),
    };
    _seed = rows;
  }

  Future<void> _requireNetwork(Uri uri) async {
    if (_options.forceOffline.value || !await _network.isConnected()) {
      throw http.ClientException('Network unavailable', uri);
    }
  }

  http.StreamedResponse _jsonResponse(
    http.BaseRequest request,
    int status,
    Map<String, dynamic> data,
  ) {
    final bytes = utf8.encode(jsonEncode(data));
    return http.StreamedResponse(
      Stream<List<int>>.value(bytes),
      status,
      request: request,
      contentLength: bytes.length,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (_closed) {
      return Future<http.StreamedResponse>.error(
        http.ClientException('Client is closed', request.url),
      );
    }
    final response = _tail.then((_) => _answer(request));
    // Keep the request queue alive even when an offline request throws.
    _tail = response.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return response;
  }

  @override
  void close() {
    _closed = true;
    super.close();
  }

  Future<http.StreamedResponse> _answer(http.BaseRequest request) async {
    try {
      // Consume the request body, as a normal HTTP transport would.
      await request.finalize().drain<void>();
      final path = request.url.pathSegments;
      final isGet = request.method == 'GET' &&
          path.length == 1 && path.first == 'notices';
      final isBulk = request.method == 'POST' &&
          path.length == 2 && path.first == 'notices' &&
          path[1] == 'read-all';
      final isSingle = request.method == 'POST' &&
          path.length == 3 && path.first == 'notices' && path[2] == 'read';
      if (!isGet && !isBulk && !isSingle) {
        return _jsonResponse(request, 404, {'error': 'not_found'});
      }
      final injectedFailure = isGet
          ? _options.consumeLoadFailure()
          : _options.consumeSaveFailure();
      // Keep skeleton loading visible for the full configured delay, even
      // when offline. Recheck connectivity immediately before processing.
      await Future<void>.delayed(isGet ? loadDelay : saveDelay);
      await _requireNetwork(request.url);
      if (injectedFailure) {
        return _jsonResponse(request, 503, {'error': 'mock_failure'});
      }
      await _initialize();
      await _requireNetwork(request.url);

      final Map<String, dynamic> response;
      if (isGet) {
        final unreadOnly = request.url.queryParameters['filter'] == 'unread';
        final rows = _options.emptyResponse.value
            ? <Map<String, dynamic>>[]
            : _seed!
                .map((row) => {...row, 'is_read': _readFlags[row['id']]!})
                .where((row) => !unreadOnly || row['is_read'] == false)
                .toList();
        response = {
          'server_time': DateTime.now().toUtc().toIso8601String(),
          'notices': rows,
        };
      } else if (isBulk) {
        final count = _readFlags.values.where((read) => !read).length;
        final candidate = {for (final id in _readFlags.keys) id: true};
        if (count > 0) {
          await _store.save(candidate);
          _readFlags = candidate;
        }
        response = {'updated': count};
      } else {
        final id = path[1];
        if (!_readFlags.containsKey(id)) {
          return _jsonResponse(request, 404, {'error': 'not_found'});
        }
        if (!_readFlags[id]!) {
          final candidate = {..._readFlags, id: true};
          await _store.save(candidate);
          _readFlags = candidate;
        }
        response = {'id': id, 'is_read': true};
      }
      return _jsonResponse(request, 200, response);
    } on http.ClientException {
      rethrow;
    } catch (_) {
      // Storage and malformed seed failures must not expose raw internals.
      return _jsonResponse(request, 500, {'error': 'mock_internal_error'});
    }
  }
}
