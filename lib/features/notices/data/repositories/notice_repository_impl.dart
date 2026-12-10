import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../models/notice_dto.dart';

/// Consumes the HTTP contract, independent of the mock implementation.
class NoticeRepositoryImpl implements NoticeRepository {
  const NoticeRepositoryImpl(this._client);

  final http.Client _client;

  Uri _uri(List<String> segments, {Map<String, String>? query}) => Uri(
        scheme: 'https',
        host: 'notice101.invalid',
        pathSegments: segments,
        queryParameters: query,
      );

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode != 200) {
      throw const FormatException('Unexpected HTTP status');
    }
    // Explicit UTF-8 decoding preserves English and Bangla text.
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<T> _guard<T>(
    Future<T> Function() operation,
    NoticeFailureKind kind,
  ) async {
    try {
      return await operation();
    } on NoticeFailure {
      rethrow;
    } on http.ClientException {
      throw const NoticeFailure(NoticeFailureKind.offline);
    } catch (_) {
      throw NoticeFailure(kind);
    }
  }

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) => _guard(() async {
        final response = await _client.get(_uri(
          ['notices'],
          query: unreadOnly ? {'filter': 'unread'} : null,
        ));
        final rows = _decode(response)['notices'] as List<dynamic>;
        return rows
            .map((row) => NoticeDto(
                  Map<String, dynamic>.from(row as Map),
                ).toDomain())
            .toList(growable: false);
      }, NoticeFailureKind.load);

  @override
  Future<void> markRead(String id) => _guard(() async {
        final response = await _client.post(_uri(['notices', id, 'read']));
        final data = _decode(response);
        if (data['id'] != id || data['is_read'] != true) {
          throw const NoticeFailure(NoticeFailureKind.save);
        }
      }, NoticeFailureKind.save);

  @override
  Future<int> markAllRead() => _guard(() async {
        final response = await _client.post(_uri(['notices', 'read-all']));
        return _decode(response)['updated'] as int;
      }, NoticeFailureKind.save);
}
