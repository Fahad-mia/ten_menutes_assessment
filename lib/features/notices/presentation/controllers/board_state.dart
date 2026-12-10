import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';

enum LoadStatus { loading, ready, error }

enum NoticeFilter { all, unread, exams, classes, general }

/// Immutable view snapshot consumed by GetX. Copies protect rollback from
/// mutation of a repository's list, and nullable fields can be cleared.
class BoardState {
  BoardState({
    this.status = LoadStatus.loading,
    List<Notice> notices = const [],
    this.filter = NoticeFilter.all,
    this.expandedId,
    this.refreshing = false,
    this.saving = false,
    this.loadFailure,
  }) : notices = List<Notice>.unmodifiable(notices);

  final LoadStatus status;
  final List<Notice> notices;
  final NoticeFilter filter;
  final String? expandedId;
  final bool refreshing;
  final bool saving;
  final NoticeFailureKind? loadFailure;

  static const _unchanged = Object();

  BoardState copyWith({
    LoadStatus? status,
    List<Notice>? notices,
    NoticeFilter? filter,
    Object? expandedId = _unchanged,
    bool? refreshing,
    bool? saving,
    Object? loadFailure = _unchanged,
  }) => BoardState(
    status: status ?? this.status,
    notices: notices ?? this.notices,
    filter: filter ?? this.filter,
    expandedId: identical(expandedId, _unchanged)
        ? this.expandedId
        : expandedId as String?,
    refreshing: refreshing ?? this.refreshing,
    saving: saving ?? this.saving,
    loadFailure: identical(loadFailure, _unchanged)
        ? this.loadFailure
        : loadFailure as NoticeFailureKind?,
  );

  bool get busy => status == LoadStatus.loading || refreshing || saving;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  List<Notice> get visibleNotices => notices.where((notice) {
    switch (filter) {
      case NoticeFilter.all:
        return true;
      case NoticeFilter.unread:
        // Keep the open card visible until it closes, even after marking read.
        return !notice.isRead || notice.id == expandedId;
      case NoticeFilter.exams:
        return notice.category == NoticeCategory.exams;
      case NoticeFilter.classes:
        return notice.category == NoticeCategory.classes;
      case NoticeFilter.general:
        return notice.category == NoticeCategory.general;
    }
  }).toList(growable: false);
}
