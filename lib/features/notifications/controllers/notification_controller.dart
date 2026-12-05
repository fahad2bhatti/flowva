import 'package:flowva/data/repositories/notification_repository.dart';

class NotificationController {
  static final NotificationController instance =
      NotificationController._internal();
  NotificationController._internal();

  final NotificationRepository _repository = NotificationRepository.instance;

  Stream<List<Map<String, dynamic>>> get notifications =>
      _repository.getNotifications();

  Stream<int> get unreadCount => _repository.getUnreadCount();

  Future<void> markAsRead(String id) => _repository.markAsRead(id);

  Future<void> markAllAsRead() => _repository.markAllAsRead();

  Future<void> deleteNotification(String id) =>
      _repository.deleteNotification(id);
}
