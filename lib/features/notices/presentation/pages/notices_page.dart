import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../controllers/board_state.dart';
import '../controllers/notice_controller.dart';
import '../widgets/board_states.dart';
import '../widgets/demo_panel.dart';
import '../widgets/notice_card.dart';

class NoticesPage extends StatefulWidget {
  const NoticesPage({super.key});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

enum _Menu { english, bangla, systemTheme, lightTheme, darkTheme, demo }

class _NoticesPageState extends State<NoticesPage> {
  late final NoticeController _controller = Get.find<NoticeController>();
  late final ThemeController _theme = Get.find<ThemeController>();
  late final Worker _failureWorker;
  static const _demoEnabled = kDebugMode || bool.fromEnvironment('ENABLE_DEMO_TOOLS');

  @override
  void initState() {
    super.initState();
    _failureWorker = ever<SaveFailure?>(_controller.saveFailure, (failure) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      if (failure == null) return;
      messenger.showSnackBar(SnackBar(
        key: const ValueKey('save-error'),
        content: Text(context.tr(failure.all ? 'bulk_save_failed' : 'save_failed')),
        duration: const Duration(seconds: 7),
        action: SnackBarAction(
          label: context.tr('retry'),
          onPressed: () => unawaited(_controller.retrySave(failure)),
        ),
      ));
    });
    // Start after the first frame, so the skeleton is visible before fetching.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_controller.load());
    });
  }

  @override
  void dispose() {
    _failureWorker.dispose();
    super.dispose();
  }

  Future<void> _selectMenu(_Menu item) async {
    switch (item) {
      case _Menu.english:
        await context.setLocale(const Locale('en'));
      case _Menu.bangla:
        await context.setLocale(const Locale('bn'));
      case _Menu.systemTheme:
        await _theme.change(ThemeMode.system);
      case _Menu.lightTheme:
        await _theme.change(ThemeMode.light);
      case _Menu.darkTheme:
        await _theme.change(ThemeMode.dark);
      case _Menu.demo:
        await showDemoPanel(context, _controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = NoticeTokens.of(context);
    return Scaffold(
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: space.maxWidth),
        child: Obx(() {
          final state = _controller.state;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _header(context, state),
            if (state.status == LoadStatus.ready) _filters(context, state),
            if (state.saving) LinearProgressIndicator(minHeight: space.xs, semanticsLabel: context.tr('saving')),
            Expanded(child: RefreshIndicator(
              onRefresh: () => _controller.load(refresh: true),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: _slivers(context, state),
              ),
            )),
          ]);
        }),
      ))),
    );
  }

  Widget _header(BuildContext context, BoardState state) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final space = NoticeTokens.of(context);
    final count = localizedDigits(state.unreadCount.toString(), context.locale.languageCode);
    final ready = state.status == LoadStatus.ready;
    return Padding(
      padding: EdgeInsets.fromLTRB(space.lg, space.md, space.sm, space.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Row(children: [
            Flexible(child: Text(context.tr('notices'), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
            if (ready) ...[
              SizedBox(width: space.sm),
              Semantics(
                key: const ValueKey('unread-badge'),
                label: context.tr('unread_count', namedArgs: {'count': count}),
                child: ExcludeSemantics(child: Container(
                  constraints: BoxConstraints(minWidth: space.xxl),
                  padding: EdgeInsets.symmetric(horizontal: space.sm, vertical: space.xs),
                  decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(space.radius)),
                  child: Text(count, textAlign: TextAlign.center, style: theme.textTheme.labelLarge?.copyWith(color: colors.primary, fontWeight: FontWeight.w800)),
                )),
              ),
            ],
          ])),
          PopupMenuButton<_Menu>(
            key: const ValueKey('settings-menu'),
            tooltip: context.tr('settings'),
            enabled: !state.busy,
            onSelected: (item) => unawaited(_selectMenu(item)),
            itemBuilder: (context) => [
              PopupMenuItem(value: _Menu.english, child: Text(context.tr('english'))),
              PopupMenuItem(value: _Menu.bangla, child: Text(context.tr('bangla'))),
              const PopupMenuDivider(),
              PopupMenuItem(value: _Menu.systemTheme, child: Text(context.tr('system_theme'))),
              PopupMenuItem(value: _Menu.lightTheme, child: Text(context.tr('light_theme'))),
              PopupMenuItem(value: _Menu.darkTheme, child: Text(context.tr('dark_theme'))),
              if (_demoEnabled) ...[
                const PopupMenuDivider(),
                PopupMenuItem(value: _Menu.demo, child: Text(context.tr('demo_title'))),
              ],
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ]),
        if (ready) Row(children: [
          Expanded(child: Text(context.tr('unread_count', namedArgs: {'count': count}), style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant))),
          TextButton(
            key: const ValueKey('mark-all-read'),
            onPressed: state.busy || state.unreadCount == 0 ? null : () => unawaited(_controller.markAllRead()),
            child: Text(context.tr('mark_all_read'), textAlign: TextAlign.end),
          ),
        ]),
      ]),
    );
  }

  Widget _filters(BuildContext context, BoardState state) {
    final space = NoticeTokens.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(space.lg, 0, space.lg, space.md),
      child: Wrap(spacing: space.sm, runSpacing: space.xs, children: [
        for (final filter in NoticeFilter.values)
          FilterChip(
            key: ValueKey('filter-${filter.name}'),
            label: Text(context.tr('filter_${filter.name}')),
            selected: state.filter == filter,
            onSelected: state.busy ? null : (_) => _controller.selectFilter(filter),
          ),
      ]),
    );
  }

  List<Widget> _slivers(BuildContext context, BoardState state) {
    final space = NoticeTokens.of(context);
    if (state.status == LoadStatus.loading) {
      return [SliverPadding(
        padding: EdgeInsets.fromLTRB(space.lg, space.sm, space.lg, space.lg),
        sliver: SliverList(delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(padding: EdgeInsets.only(bottom: space.md), child: NoticeSkeleton(key: ValueKey('skeleton-$index'))),
          childCount: 6,
        )),
      )];
    }
    if (state.status == LoadStatus.error) {
      return [SliverFillRemaining(hasScrollBody: false, child: BoardMessage(
        key: const ValueKey('error-state'),
        icon: Icons.warning_amber_rounded,
        title: context.tr('load_failed'),
        message: context.tr('load_failed_hint'),
        onRetry: () => unawaited(_controller.load()),
      ))];
    }
    final visible = state.visibleNotices;
    if (visible.isEmpty) {
      final unread = state.filter == NoticeFilter.unread;
      final noNotices = state.notices.isEmpty;
      return [SliverFillRemaining(hasScrollBody: false, child: BoardMessage(
        key: const ValueKey('empty-state'),
        icon: unread ? Icons.task_alt : Icons.campaign_outlined,
        title: context.tr(unread ? 'caught_up' : noNotices ? 'empty_title' : 'category_empty'),
        message: context.tr(unread ? 'caught_up_hint' : noNotices ? 'empty_hint' : 'category_empty_hint'),
      ))];
    }
    return [SliverPadding(
      padding: EdgeInsets.fromLTRB(space.lg, space.xs, space.lg, space.xl),
      sliver: SliverList(delegate: SliverChildBuilderDelegate(
        (context, index) {
          final notice = visible[index];
          return Padding(
            key: ValueKey(notice.id),
            padding: EdgeInsets.only(bottom: space.md),
            child: NoticeCard(
              notice: notice,
              expanded: state.expandedId == notice.id,
              enabled: !state.busy,
              onTap: () => unawaited(_controller.toggleNotice(notice.id)),
            ),
          );
        },
        childCount: visible.length,
        findChildIndexCallback: (key) {
          if (key is! ValueKey<String>) return null;
          final index = visible.indexWhere((notice) => notice.id == key.value);
          return index == -1 ? null : index;
        },
      )),
    )];
  }
}
