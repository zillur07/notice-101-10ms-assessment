import 'package:notice_101/features/notices/data/datasources/notices_mock_api.dart';
import 'package:notice_101/features/notices/data/repositories/notices_repository_impl.dart';

import '../../../../core/storage/local_read_storage.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._api, this._storage);

  final NoticesMockApi _api;
  final LocalReadStorage _storage;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final rawList = await _api.getNotices(unreadOnly: unreadOnly);
    final savedReadIds = await _storage.loadReadIds();

    return rawList.map((map) {
      final id = map['id'] as String;
      final isRead =
          (map['is_read'] as bool? ?? false) || savedReadIds.contains(id);
      return Notice(
        id: id,
        category: _parseCategory(map['category'] as String?),
        titleEn: map['title_en'] as String? ?? '',
        titleBn: map['title_bn'] as String? ?? '',
        bodyEn: map['body_en'] as String? ?? '',
        bodyBn: map['body_bn'] as String? ?? '',
        publishedAt: map['published_at'] as String? ?? '',
        isRead: isRead,
      );
    }).toList();
  }

  @override
  Future<void> markAsRead(String id) async {
    await _api.markAsRead(id);
    final ids = await _storage.loadReadIds();
    ids.add(id);
    await _storage.saveReadIds(ids);
  }

  @override
  Future<void> markAllAsRead() async {
    await _api.markAllAsRead();
    final all = await _api.getNotices();
    final ids = all.map((e) => e['id'] as String).toSet();
    await _storage.saveReadIds(ids);
  }

  NoticeCategory _parseCategory(String? raw) {
    switch (raw) {
      case 'classes':
        return NoticeCategory.classes;
      case 'exams':
        return NoticeCategory.exams;
      default:
        return NoticeCategory.general;
    }
  }
}
