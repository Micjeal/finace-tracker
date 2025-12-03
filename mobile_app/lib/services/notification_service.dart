import 'package:flutter/material.dart';
import 'settings_service.dart';

class NotificationService {
  static Future<void> scheduleNotification({
    required String title,
    required String body,
    DateTime? scheduledDate,
  }) async {
    final notificationsEnabled = await SettingsService.getNotifications();
    if (!notificationsEnabled) return;

    // In a real app, you would use flutter_local_notifications
    // For now, we'll just simulate the functionality
    debugPrint('Notification scheduled: $title - $body');
  }

  static Future<void> showBudgetAlert(String category, double amount) async {
    await scheduleNotification(
      title: 'Budget Alert',
      body: 'You\'ve exceeded your $category budget by \$${amount.toStringAsFixed(2)}',
    );
  }

  static Future<void> showBillReminder(String billName, DateTime dueDate) async {
    await scheduleNotification(
      title: 'Bill Reminder',
      body: '$billName is due on ${dueDate.day}/${dueDate.month}',
      scheduledDate: dueDate.subtract(const Duration(days: 1)),
    );
  }

  static Future<void> showWeeklyReport() async {
    await scheduleNotification(
      title: 'Weekly Financial Report',
      body: 'Your weekly spending summary is ready to view',
    );
  }
}