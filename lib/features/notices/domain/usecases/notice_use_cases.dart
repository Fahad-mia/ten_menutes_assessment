import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

class GetNotices {
  const GetNotices(this._repository);
  final NoticeRepository _repository;

  Future<List<Notice>> call({bool unreadOnly = false}) =>
      _repository.getNotices(unreadOnly: unreadOnly);
}

class MarkNoticeRead {
  const MarkNoticeRead(this._repository);
  final NoticeRepository _repository;

  Future<void> call(String id) => _repository.markRead(id);
}

class MarkAllNoticesRead {
  const MarkAllNoticesRead(this._repository);
  final NoticeRepository _repository;

  Future<int> call() => _repository.markAllRead();
}
