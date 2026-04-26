import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/order.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/auth_notifier.dart';
import '../../shared/widgets/order_card.dart';
import '../../shared/widgets/status_chip.dart';
import '../orders/orders_notifier.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).valueOrNull?.user;
    final activeOrdersAsync = ref.watch(activeOrdersProvider);
    final recentDeliveredAsync = ref.watch(recentDeliveredOrdersProvider);
    final isOffline = ref.watch(isOfflineProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user?.name ?? 'Mi Cuenta',
                style: Theme.of(context).textTheme.titleMedium),
            if (user?.city != null)
              Text(user!.city,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              final confirmed = await _confirmLogout(context);
              if (confirmed && context.mounted) {
                ref.read(authNotifierProvider.notifier).logout();
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(activeOrdersProvider.future),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (isOffline)
              SliverToBoxAdapter(child: _OfflineBanner()),
            // Status summary chips
            SliverToBoxAdapter(
              child: activeOrdersAsync.when(
                data: (orders) => _StatusSummary(orders: orders),
                loading: () => const SizedBox(height: 56),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            // Active orders section
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pedidos activos',
                        style: Theme.of(context).textTheme.titleMedium),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.orders),
                      child: const Text('Ver todos'),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: activeOrdersAsync.when(
                data: (orders) => orders.isEmpty
                    ? SliverToBoxAdapter(child: _EmptyActiveOrders())
                    : SliverList.separated(
                        itemCount: orders.take(5).length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => OrderCard(order: orders[i]),
                      ),
                loading: () => SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, __) => const OrderCardSkeleton(),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: _ErrorCard(onRetry: () => ref.refresh(activeOrdersProvider.future)),
                ),
              ),
            ),
            // Recent deliveries
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Text('Últimas entregas',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: recentDeliveredAsync.when(
                data: (orders) => orders.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text('Sin entregas recientes.',
                              style: Theme.of(context).textTheme.bodyMedium),
                        ),
                      )
                    : SliverList.separated(
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => OrderCard(order: orders[i]),
                      ),
                loading: () => SliverList.separated(
                  itemCount: 2,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, __) => const OrderCardSkeleton(),
                ),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmLogout(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Cerrar sesión'),
            content: const Text('¿Seguro que deseas salir?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancelar')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Salir',
                      style: TextStyle(color: AppColors.error))),
            ],
          ),
        ) ??
        false;
  }
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.orders});
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final o in orders) {
      counts[o.status] = (counts[o.status] ?? 0) + 1;
    }

    final chips = counts.entries
        .map((e) => (status: e.key, count: e.value))
        .toList();

    if (chips.isEmpty) return const SizedBox(height: 8);

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final chip = chips[i];
          return StatusChip(
            status: chip.status,
            label: '${chip.count} ${_labelFor(chip.status, chip.count)}',
          );
        },
      ),
    );
  }

  String _labelFor(String status, int count) => switch (status) {
        'dispatched' => count == 1 ? 'en camino' : 'en camino',
        'in_sap' => 'en preparación',
        _ => 'recibido${count > 1 ? 's' : ''}',
      };
}

class _OfflineBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.offline,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 16, color: AppColors.warning),
          const SizedBox(width: 8),
          Text(
            'Sin conexión — mostrando última información guardada.',
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }
}

class _EmptyActiveOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: AppColors.textDisabled),
          const SizedBox(height: 12),
          Text(
            'No tienes pedidos activos.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Tu asesor Soltrak registrará el próximo en tu visita.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 40, color: AppColors.textDisabled),
            const SizedBox(height: 8),
            Text('No se pudo cargar la información.',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
