import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/order_card.dart';
import '../orders_notifier.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _scrollControllers = [
    ScrollController(),
    ScrollController(),
    ScrollController(),
  ];

  static const _tabs = [
    (label: 'Activos', status: 'active'),
    (label: 'Entregados', status: 'delivered'),
    (label: 'Todos', status: 'all'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);

    for (int i = 0; i < _tabs.length; i++) {
      _scrollControllers[i].addListener(() {
        final sc = _scrollControllers[i];
        if (sc.position.pixels >= sc.position.maxScrollExtent - 200) {
          ref
              .read(paginatedOrdersProvider(_tabs[i].status).notifier)
              .loadMore();
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final sc in _scrollControllers) { sc.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          for (int i = 0; i < _tabs.length; i++)
            _OrderTab(
              status: _tabs[i].status,
              emptyLabel: _emptyLabel(_tabs[i].status),
              scrollController: _scrollControllers[i],
            ),
        ],
      ),
    );
  }

  String _emptyLabel(String status) => switch (status) {
        'active' =>
          'No tienes pedidos en curso.\nTu asesor Soltrak registrará el próximo en tu visita.',
        'delivered' => 'Aún no tienes entregas registradas.',
        _ => 'No tienes pedidos registrados.',
      };
}

class _OrderTab extends ConsumerWidget {
  const _OrderTab({
    required this.status,
    required this.emptyLabel,
    required this.scrollController,
  });

  final String status;
  final String emptyLabel;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(paginatedOrdersProvider(status));

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(paginatedOrdersProvider(status).notifier).refresh(),
      child: asyncState.when(
        data: (state) {
          if (state.orders.isEmpty) {
            return _EmptyState(label: emptyLabel);
          }
          return ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.orders.length + (state.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              if (i == state.orders.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return OrderCard(order: state.orders[i]);
            },
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, __) => const OrderCardSkeleton(),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_outlined,
                  size: 48, color: AppColors.textDisabled),
              const SizedBox(height: 12),
              Text(
                e.toString().contains('Sin conexión')
                    ? 'Sin conexión. Conecta a internet para ver tus pedidos.'
                    : 'No se pudo cargar la información.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    ref.refresh(paginatedOrdersProvider(status).future),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 56, color: AppColors.textDisabled),
            const SizedBox(height: 16),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
