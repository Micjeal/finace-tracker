import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('Notifications Coming Soon!', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            const Text('Smart alerts and notifications will be available soon'),
          ],
        ),
      ),
    );
  }
}