import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppNotification {
  final String id;
  final String title;
  final String? message;
  final bool persistDismissal;

  const AppNotification({
    required this.id,
    required this.title,
    this.message,
    this.persistDismissal = false,
  });
}

class NotificationCenter extends StatefulWidget {
  final List<AppNotification> notifications;
  final ValueChanged<AppNotification>? onDeleteNotification;

  const NotificationCenter({
    super.key,
    this.notifications = const [],
    this.onDeleteNotification,
  });

  @override
  State<NotificationCenter> createState() => _NotificationCenterState();
}

class _NotificationCenterState extends State<NotificationCenter> {
  late final List<AppNotification> _notifications =
      List<AppNotification>.from(widget.notifications);

  void _deleteNotification(AppNotification notification) {
    setState(() {
      _notifications.removeWhere((item) => item.id == notification.id);
    });
    widget.onDeleteNotification?.call(notification);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.6,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceBorder,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
              child: Row(
                children: [
                  Text('Notifications', style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close notifications',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _notifications.isEmpty
                  ? const _EmptyNotifications()
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _notifications.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _notifications[index];
                        final body = (item.message ?? '').trim();
                        return Dismissible(
                          key: ValueKey<String>(item.id),
                          background: Container(
                            color: Colors.redAccent,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: const Icon(Icons.delete_rounded, color: Colors.white),
                          ),
                          secondaryBackground: Container(
                            color: Colors.redAccent,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: const Icon(Icons.delete_rounded, color: Colors.white),
                          ),
                          onDismissed: (_) => _deleteNotification(item),
                          child: Material(
                            color: AppColors.surface,
                            child: ListTile(
                              leading: const Icon(Icons.notifications_outlined),
                              title: Text(item.title),
                              subtitle: body.isEmpty ? null : Text(body),
                              isThreeLine: body.contains('\n'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                tooltip: 'Delete notification',
                                onPressed: () => _deleteNotification(item),
                              ),
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.primaryDark,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text('No notifications yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'You are all caught up.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
