import 'package:notice_101/features/notices/domain/entities/notice.dart';

abstract class NoticesRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
}
