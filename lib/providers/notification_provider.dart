import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum NotificationType {
  expenseAdded,
  expenseDeleted,
  budgetWarning,
  budgetExceeded,
  info,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'type': type.index,
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        type: NotificationType.values[(json['type'] as int?) ?? 4],
        isRead: (json['isRead'] as bool?) ?? false,
      );
}

class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  String? _currentUserId;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get hasUnread => unreadCount > 0;

  void setUserId(String? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _notifications = [];
      notifyListeners();
      if (userId != null && userId.isNotEmpty) {
        // Fire asynchronously to avoid blocking callers
        loadNotifications();
      }
    }
  }

  String get _storageKey => 'user_notifications_${_currentUserId ?? "anonymous"}';

  Future<void> loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        _notifications = list
            .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _notifications = [];
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    }
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_notifications.map((n) => n.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Error saving notifications: $e');
    }
  }

  Future<void> addNotification({
    required String title,
    required String message,
    required NotificationType type,
  }) async {
    final notification = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
      type: type,
      isRead: false,
    );

    _notifications.insert(0, notification);
    if (_notifications.length > 30) {
      _notifications = _notifications.sublist(0, 30);
    }
    notifyListeners();
    await _saveNotifications();
  }

  Future<void> markAllAsRead() async {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
    await _saveNotifications();
  }

  Future<void> clearAll() async {
    _notifications.clear();
    notifyListeners();
    await _saveNotifications();
  }
}
