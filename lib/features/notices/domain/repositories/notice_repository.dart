import '../entities/notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> getNotices({bool unreadOnly = false});
  Future<void> markRead(String id);
  Future<int> markAllRead();
}

enum NoticeFailureKind { offline, load, save }

/// Typed domain failure. The UI translates it; raw infrastructure errors never
/// reach the student.
class NoticeFailure implements Exception {
  const NoticeFailure(this.kind);

  final NoticeFailureKind kind;
}
