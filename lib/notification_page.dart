import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() =>
      _NotificationPageState();
}

class _NotificationPageState
    extends State<NotificationPage> {
  final TextEditingController messageController =
      TextEditingController();

  String status = 'Ready to send travel reminders';
  String lastAlert = 'No alerts received yet';

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  void showInAppAlert(
    String title,
    String message,
  ) {
    if (!mounted) return;

    setState(() {
      status = message;
      lastAlert = message;
    });

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1565C0),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  Future<void> showTravelNotification(
    String title,
    String message,
  ) async {
    showInAppAlert(title, message);

    try {
      String permission =
          web.Notification.permission;

      if (permission == 'default') {
        final result = await web.Notification
            .requestPermission()
            .toDart;

        permission = result.toDart;
      }

      if (!mounted) return;

      if (permission == 'granted') {
        web.Notification(
          title,
          web.NotificationOptions(
            body: message,
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Chrome notification error: $e',
      );
    }
  }

  // EXPERIMENT 7 - RECEIVE TRAVEL ALERT

  Future<void> sendCustomAlert() async {
    final message =
        messageController.text.trim();

    if (message.isEmpty) {
      showInAppAlert(
        'Message Required',
        'Please enter a travel alert message.',
      );
      return;
    }

    setState(() {
      lastAlert = message;
      status = 'Alert received successfully';
    });

    // Display alert popup inside application.

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.notifications_active,
            size: 60,
            color: Color(0xFF1565C0),
          ),
          title: const Text(
            'Travel Alert Received!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF1565C0),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
            ),
          ),
          actionsAlignment:
              MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );

    // Send Chrome desktop notification.

    if (!mounted) return;

    try {
      String permission =
          web.Notification.permission;

      if (permission == 'default') {
        final result = await web.Notification
            .requestPermission()
            .toDart;

        permission = result.toDart;
      }

      if (permission == 'granted') {
        web.Notification(
          'Travel Alert',
          web.NotificationOptions(
            body: message,
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Chrome notification error: $e',
      );
    }
  }

  Future<void> testReminder() async {
    showInAppAlert(
      'Reminder Started',
      'Your alert will appear in 10 seconds.',
    );

    await Future.delayed(
      const Duration(seconds: 10),
    );

    if (!mounted) return;

    await showTravelNotification(
      'Trip Organizer ✈️',
      'Your travel reminder is working successfully!',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF1F6FF),
      appBar: AppBar(
        title: const Text(
          'Travel Notifications',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor:
            const Color(0xFF1565C0),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF42A5F5),
                  ],
                ),
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.notifications_active,
                    size: 65,
                    color: Colors.white,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Never Miss Your Trip!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Stay updated with your travel reminders.',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // CUSTOM TRAVEL ALERT

            const Text(
              'Send Travel Alert',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: messageController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Alert Message',
                      hintText:
                          'Your Kerala trip starts tomorrow.',
                      prefixIcon:
                          const Icon(Icons.message),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: sendCustomAlert,
                      icon: const Icon(
                        Icons.notifications_active,
                      ),
                      label: const Text('Send Alert'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // LAST RECEIVED ALERT

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border.all(
                  color: const Color(0xFF1565C0),
                ),
                borderRadius:
                    BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.mark_email_read,
                        color: Color(0xFF1565C0),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Last Received Alert',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    lastAlert,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Travel Reminders',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),

            const SizedBox(height: 15),

            reminderCard(
              Icons.flight_takeoff,
              'Upcoming Trip',
              'Your Ooty trip is ready!',
              Colors.blue,
              () => showTravelNotification(
                'Upcoming Trip ✈️',
                'Your Ooty trip is ready!',
              ),
            ),

            reminderCard(
              Icons.luggage,
              'Pack Your Bags',
              'Remember your travel essentials.',
              Colors.orange,
              () => showTravelNotification(
                'Packing Reminder 🧳',
                'Remember your travel essentials.',
              ),
            ),

            reminderCard(
              Icons.calendar_month,
              'Travel Date',
              'Check your planned travel date.',
              Colors.green,
              () => showTravelNotification(
                'Travel Date 📅',
                'Check your trip schedule.',
              ),
            ),

            reminderCard(
              Icons.hotel,
              'Hotel Reminder',
              'Check your hotel booking.',
              Colors.purple,
              () => showTravelNotification(
                'Hotel Reminder 🏨',
                'Check your hotel booking details.',
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: testReminder,
                icon: const Icon(Icons.timer),
                label: const Text(
                  'Test Notification in 10 Seconds',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 32,
                    color: Color(0xFF1565C0),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Notification Status',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    status,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget reminderCard(
    IconData icon,
    String title,
    String description,
    Color color,
    VoidCallback onPressed,
  ) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.all(15),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor:
              color.withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(description),
        trailing: IconButton(
          onPressed: onPressed,
          icon: const Icon(
            Icons.notifications_active,
            color: Color(0xFF1565C0),
          ),
        ),
      ),
    );
  }

}
