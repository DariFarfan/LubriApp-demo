import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.orderId,
    required this.receivedAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String orderId;
  final DateTime receivedAt;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        orderId: orderId,
        receivedAt: receivedAt,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'orderId': orderId,
        'receivedAt': receivedAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        orderId: json['orderId'] as String,
        receivedAt: DateTime.parse(json['receivedAt'] as String),
        isRead: json['isRead'] as bool? ?? false,
      );
}

// ─── Mock seed data ───────────────────────────────────────────────────────────

final _mockNotifications = [
  AppNotification(
    id: 'notif-001',
    title: 'Pedido en camino',
    body: 'Tu pedido S-2145 salió del almacén y está en camino a tu local.',
    orderId: 'ord-001',
    receivedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    isRead: false,
  ),
  AppNotification(
    id: 'notif-002',
    title: 'Pedido en preparación',
    body: 'Tu pedido S-2139 está siendo preparado en nuestro almacén.',
    orderId: 'ord-002',
    receivedAt: DateTime.now().subtract(const Duration(days: 4, hours: 6)),
    isRead: false,
  ),
  AppNotification(
    id: 'notif-003',
    title: 'Pedido entregado',
    body: 'Tu pedido S-2120 fue entregado correctamente. ¡Gracias!',
    orderId: 'ord-004',
    receivedAt: DateTime.now().subtract(const Duration(days: 11, hours: 10)),
    isRead: true,
  ),
];

// ─── Notifier ─────────────────────────────────────────────────────────────────

const _kNotificationsKey = 'app_notifications';

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async {
    final loaded = await _loadFromPrefs();
    if (loaded.isEmpty) {
      // Seed mock notifications on first load
      await _saveToPrefs(_mockNotifications);
      return _mockNotifications;
    }
    return loaded;
  }

  Future<List<AppNotification>> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kNotificationsKey) ?? [];
    return raw
        .map((s) => AppNotification.fromJson(
            jsonDecode(s) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
  }

  Future<void> addNotification(AppNotification notification) async {
    final current = state.valueOrNull ?? [];
    final updated = [notification, ...current];
    state = AsyncData(updated);
    await _saveToPrefs(updated);
  }

  Future<void> markAsRead(String id) async {
    final current = state.valueOrNull ?? [];
    final updated =
        current.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
    state = AsyncData(updated);
    await _saveToPrefs(updated);
  }

  Future<void> markAllAsRead() async {
    final current = state.valueOrNull ?? [];
    final updated = current.map((n) => n.copyWith(isRead: true)).toList();
    state = AsyncData(updated);
    await _saveToPrefs(updated);
  }

  Future<void> dismiss(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((n) => n.id != id).toList();
    state = AsyncData(updated);
    await _saveToPrefs(updated);
  }

  Future<void> _saveToPrefs(List<AppNotification> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kNotificationsKey,
      notifications.take(100).map((n) => jsonEncode(n.toJson())).toList(),
    );
  }
}

final notificationsNotifierProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

final unreadCountProvider = Provider<int>((ref) {
  final notifications =
      ref.watch(notificationsNotifierProvider).valueOrNull ?? [];
  return notifications.where((n) => !n.isRead).length;
});

// ─── Screen ───────────────────────────────────────────────────────────────────

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          notificationsAsync.whenOrNull(
                data: (notifications) {
                  final hasUnread = notifications.any((n) => !n.isRead);
                  if (!hasUnread) return null;
                  return TextButton(
                    onPressed: () => ref
                        .read(notificationsNotifierProvider.notifier)
                        .markAllAsRead(),
                    child: const Text('Marcar todas'),
                  );
                },
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none_outlined,
                      size: 56, color: AppColors.textDisabled),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes notificaciones aún.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final n = notifications[i];
              return _NotificationItem(
                notification: n,
                onTap: () {
                  ref
                      .read(notificationsNotifierProvider.notifier)
                      .markAsRead(n.id);
                  // In mock mode just mark as read; no navigation to order detail
                  // to avoid needing GoRouter context here
                },
                onDismiss: () => ref
                    .read(notificationsNotifierProvider.notifier)
                    .dismiss(n.id),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(
            child: Text('No se pudieron cargar las notificaciones.')),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    final timeAgo = _timeAgo(notification.receivedAt);

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error.withValues(alpha: 0.1),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      onDismissed: (_) => onDismiss(),
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: isUnread
              ? AppColors.primaryLight.withValues(alpha: 0.5)
              : Colors.transparent,
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6, right: 12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isUnread ? AppColors.primary : Colors.transparent,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style:
                          Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification.body,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeAgo,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textDisabled),
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Ahora mismo';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'hace ${diff.inHours} h';
    if (diff.inDays == 1) return 'ayer';
    if (diff.inDays < 7) return 'hace ${diff.inDays} días';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
