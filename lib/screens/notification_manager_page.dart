import 'dart:async';

import 'package:flutter/material.dart';

import '../services/notification_service.dart';

class NotificationManagerPage extends StatefulWidget {
  const NotificationManagerPage({super.key});

  @override
  State<NotificationManagerPage> createState() =>
      _NotificationManagerPageState();
}

class _NotificationManagerPageState extends State<NotificationManagerPage> {
  static const Color _primaryBlue = Color(0xFF2457D6);

  final _formKey = GlobalKey<FormState>();
  final _titleController =
      TextEditingController(text: 'Campus Connect Alert');
  final _messageController = TextEditingController(
    text: 'Exam timetable & student records updated for this semester.',
  );

  final List<NotificationLogEntry> _history = [];
  StreamSubscription<String>? _clickSub;

  bool _permissionGranted = false;
  bool _isSending = false;
  String _statusMessage = 'Ready to send Android notification';
  String? _lastClickedSummary;

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    await NotificationService.instance.initialize();
    _clickSub =
        NotificationService.instance.onNotificationClick.listen(_handleTap);
  }

  void _handleTap(String rawPayload) {
    if (!mounted) return;

    final parts = rawPayload.split('|');
    final tappedId = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final title = parts.length > 1 ? parts[1] : 'Campus Connect Notification';
    final message = parts.length > 2 ? parts[2] : rawPayload;
    final actionTag = parts.length > 3 ? parts[3] : 'campus_connect_alert';

    setState(() {
      _lastClickedSummary = 'Opened "$title" ($actionTag)';
      for (var i = 0; i < _history.length; i++) {
        if (_history[i].id == tappedId) {
          _history[i] = _history[i].copyWith(clicked: true);
        }
      }
    });

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.notifications_active, color: _primaryBlue),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Notification Clicked',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Title', title),
            _infoRow('Message', message),
            _infoRow('Channel', NotificationService.channelName),
            _infoRow('Action Payload', actionTag),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 98,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _clickSub?.cancel();
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _requestPermission() async {
    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return;
    setState(() {
      _permissionGranted = granted;
      _statusMessage = granted
          ? 'Notification permission granted (Android 13+ ready)'
          : 'Notification permission denied by user';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_statusMessage),
        backgroundColor: granted ? Colors.green.shade700 : Colors.orange.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);

    final granted = await NotificationService.instance.requestPermission();
    final entry = await NotificationService.instance.showNotification(
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
    );

    if (!mounted) return;
    setState(() {
      _permissionGranted = granted;
      _isSending = false;
      _history.insert(0, entry);
      _statusMessage =
          'Notification #${entry.id} displayed successfully at ${entry.timestamp}';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notification "${entry.title}" displayed successfully!'),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'OPEN',
          textColor: Colors.white,
          onPressed: () =>
              NotificationService.instance.triggerSimulatedTap(entry),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notification Manager',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC5D7FC)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: _primaryBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Channel: campus_connect_alerts (Android 8.0+)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF12346A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _statusMessage,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Create Campus Notification',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF12346A),
                              ),
                            ),
                          ),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: _permissionGranted
                                ? const Color(0xFFE8F5E9)
                                : const Color(0xFFFFF3E0),
                            label: Text(
                              _permissionGranted
                                  ? 'Permission Granted'
                                  : 'Android 13+ Ready',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _permissionGranted
                                    ? Colors.green.shade800
                                    : Colors.orange.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Notification Title',
                          prefixIcon: const Icon(
                            Icons.title_rounded,
                            color: _primaryBlue,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF3F6FC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter notification title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _messageController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Notification Message',
                          prefixIcon: const Icon(
                            Icons.message_outlined,
                            color: _primaryBlue,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF3F6FC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter notification message';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: _isSending ? null : _showNotification,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.notifications_rounded),
                                label: const Text(
                                  'Show Notification',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _requestPermission,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _primaryBlue,
                                side: const BorderSide(color: _primaryBlue),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.security_rounded),
                              label: const Text('Permission'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_lastClickedSummary != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.touch_app_rounded, color: Colors.green.shade800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Last Click Action: $_lastClickedSummary',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Sent Notifications (${_history.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF12346A),
              ),
            ),
            const SizedBox(height: 8),
            if (_history.isEmpty)
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'No notifications sent yet. Click "Show Notification" above.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  final item = _history[index];
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      onTap: () => NotificationService.instance
                          .triggerSimulatedTap(item),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFEAF1FF),
                        child: const Icon(
                          Icons.school_rounded,
                          color: _primaryBlue,
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(item.message),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                'ID #${item.id} • ${item.timestamp}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.clicked
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFEAF1FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.clicked ? 'Clicked / Opened' : 'Tap to Open',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: item.clicked
                                        ? Colors.green.shade800
                                        : _primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
