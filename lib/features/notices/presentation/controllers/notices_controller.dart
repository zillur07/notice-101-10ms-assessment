import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/storage/local_read_storage.dart';
import '../../data/datasources/notices_mock_api.dart';
import '../../data/repositories/notices_repository_impl.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notices_repository.dart';

final mockApiProvider = Provider<NoticesMockApi>((ref) => NoticesMockApi());

final noticesRepositoryProvider = Provider<NoticesRepository>((ref) {
  return NoticesRepositoryImpl(ref.watch(mockApiProvider), LocalReadStorage());
});

class NoticesUiState {
  const NoticesUiState({
    this.notices = const [],
    this.isLoading = true,
    this.errorMessage,
    this.unreadOnly = false,
    this.expandedId,
    this.busyIds = const {},
    this.isMarkingAll = false,
  });

  final List<Notice> notices;
  final bool isLoading;
  final String? errorMessage;
  final bool unreadOnly;
  final String? expandedId;
  final Set<String> busyIds;
  final bool isMarkingAll;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  List<Notice> get visibleNotices =>
      unreadOnly ? notices.where((n) => !n.isRead).toList() : notices;

  NoticesUiState copyWith({
    List<Notice>? notices,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? unreadOnly,
    String? expandedId,
    bool clearExpanded = false,
    Set<String>? busyIds,
    bool? isMarkingAll,
  }) {
    return NoticesUiState(
      notices: notices ?? this.notices,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      unreadOnly: unreadOnly ?? this.unreadOnly,
      expandedId: clearExpanded ? null : (expandedId ?? this.expandedId),
      busyIds: busyIds ?? this.busyIds,
      isMarkingAll: isMarkingAll ?? this.isMarkingAll,
    );
  }
}

class NoticesController extends StateNotifier<NoticesUiState> {
  NoticesController(this._repo) : super(const NoticesUiState()) {
    loadNotices();
  }

  final NoticesRepository _repo;

  Future<void> loadNotices() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _repo.fetchNotices();
      state = state.copyWith(notices: list, isLoading: false, clearError: true);
    } catch (_) {
      state = state.copyWith(isLoading: false, errorMessage: 'load_error');
    }
  }

  void setUnreadOnly(bool value) {
    state = state.copyWith(unreadOnly: value);
  }

  Future<void> onNoticeTap(
    Notice notice, {
    required void Function(Notice failedNotice) onSaveFailed,
  }) async {
    final willExpand = state.expandedId != notice.id;
    state = state.copyWith(
      expandedId: willExpand ? notice.id : null,
      clearExpanded: !willExpand,
    );

    if (notice.isRead || state.busyIds.contains(notice.id)) return;

    final previousNotices = state.notices;
    final nextBusy = {...state.busyIds, notice.id};

    // Optimistic update: mark read immediately
    final updated = state.notices
        .map((n) => n.id == notice.id ? n.copyWith(isRead: true) : n)
        .toList();

    state = state.copyWith(notices: updated, busyIds: nextBusy);

    try {
      await _repo.markAsRead(notice.id);
      final doneBusy = {...state.busyIds}..remove(notice.id);
      state = state.copyWith(busyIds: doneBusy);
    } catch (_) {
      final doneBusy = {...state.busyIds}..remove(notice.id);
      // Rollback kindly
      state = state.copyWith(notices: previousNotices, busyIds: doneBusy);
      onSaveFailed(notice);
    }
  }

  Future<void> markAllAsRead({required void Function() onSaveFailed}) async {
    if (state.isMarkingAll || state.unreadCount == 0) return;

    final previousNotices = state.notices;
    final optimisticAllRead = state.notices
        .map((n) => n.copyWith(isRead: true))
        .toList();

    state = state.copyWith(notices: optimisticAllRead, isMarkingAll: true);

    try {
      await _repo.markAllAsRead();
      state = state.copyWith(isMarkingAll: false);
    } catch (_) {
      state = state.copyWith(notices: previousNotices, isMarkingAll: false);
      onSaveFailed();
    }
  }
}

final noticesControllerProvider =
    StateNotifierProvider<NoticesController, NoticesUiState>((ref) {
      return NoticesController(ref.watch(noticesRepositoryProvider));
    });
