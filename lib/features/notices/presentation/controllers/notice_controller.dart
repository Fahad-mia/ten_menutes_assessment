import 'package:get/get.dart';

import '../../../../core/demo/demo_options.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../../domain/usecases/notice_use_cases.dart';
import 'board_state.dart';

/// A retry intent is independent of the currently selected filter or card.
class SaveFailure {
  SaveFailure.single(this.noticeId) : all = false;
  SaveFailure.all() : noticeId = null, all = true;

  final bool all;
  final String? noticeId;
}

class NoticeController extends GetxController {
  NoticeController({
    required GetNotices getNotices,
    required MarkNoticeRead markNoticeRead,
    required MarkAllNoticesRead markAllNoticesRead,
    required this.demo,
  })  : _getNotices = getNotices,
        _markNoticeRead = markNoticeRead,
        _markAllNoticesRead = markAllNoticesRead;

  final GetNotices _getNotices;
  final MarkNoticeRead _markNoticeRead;
  final MarkAllNoticesRead _markAllNoticesRead;
  final DemoOptions demo;

  final _state = BoardState().obs;
  BoardState get state => _state.value;
  final saveFailure = Rxn<SaveFailure>();
  bool _fetching = false;
  bool _disposed = false;

  void _emit(BoardState next) {
    if (!_disposed) _state.value = next;
  }

  @override
  void onClose() {
    _disposed = true;
    super.onClose();
  }

  Future<void> load({bool refresh = false}) async {
    if (_fetching || state.saving || _disposed) return;
    _fetching = true;
    final keepList = refresh && state.status == LoadStatus.ready;
    _emit(state.copyWith(
      status: keepList ? LoadStatus.ready : LoadStatus.loading,
      refreshing: keepList,
      loadFailure: null,
      expandedId: null,
    ));
    try {
      // Fetch all items so badge and bulk action always cover every category.
      final notices = await _getNotices();
      _emit(state.copyWith(
        notices: notices,
        status: LoadStatus.ready,
        refreshing: false,
      ));
    } catch (error) {
      _emit(state.copyWith(
        status: LoadStatus.error,
        refreshing: false,
        loadFailure: error is NoticeFailure ? error.kind : NoticeFailureKind.load,
      ));
    } finally {
      _fetching = false;
    }
  }

  void selectFilter(NoticeFilter filter) {
    if (state.busy || state.status != LoadStatus.ready) return;
    if (state.filter == filter) return;
    _emit(state.copyWith(filter: filter, expandedId: null));
  }

  Notice? _find(String id) {
    for (final notice in state.notices) {
      if (notice.id == id) return notice;
    }
    return null;
  }

  Future<void> toggleNotice(String id) async {
    if (state.busy || state.status != LoadStatus.ready || _disposed) return;
    final notice = _find(id);
    if (notice == null) return;
    if (state.expandedId == id) {
      _emit(state.copyWith(expandedId: null));
      return;
    }
    if (notice.isRead) {
      _emit(state.copyWith(expandedId: id));
      return;
    }
    await _save(SaveFailure.single(id), expandId: id);
  }

  Future<void> markAllRead() => _save(SaveFailure.all());

  Future<void> retrySave(SaveFailure failure) => _save(failure);

  Future<void> _save(SaveFailure intent, {String? expandId}) async {
    if (_disposed || state.busy || state.status != LoadStatus.ready) return;
    if (intent.all) {
      if (state.unreadCount == 0) return;
    } else if (_find(intent.noticeId!)?.isRead != false) {
      return;
    }
    // One write at a time. Capture a complete immutable snapshot before
    // changing the UI; no refresh, filter change or second save can race it.
    final before = state;
    final optimistic = before.notices
        .map((notice) => intent.all || notice.id == intent.noticeId
            ? notice.copyWith(isRead: true)
            : notice)
        .toList(growable: false);
    saveFailure.value = null;
    _emit(before.copyWith(
      notices: optimistic,
      expandedId: expandId ?? before.expandedId,
      saving: true,
    ));
    try {
      if (intent.all) {
        await _markAllNoticesRead();
      } else {
        await _markNoticeRead(intent.noticeId!);
      }
      _emit(state.copyWith(saving: false));
    } catch (_) {
      // Restore exact prior read flags (including all prior read items), but
      // preserve expansion so a student can still read the full message.
      _emit(state.copyWith(notices: before.notices, saving: false));
      if (!_disposed) saveFailure.value = intent;
    }
  }
}
