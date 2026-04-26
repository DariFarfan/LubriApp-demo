import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/order.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/status_timeline.dart';
import '../orders_notifier.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del pedido'),
        leading: const BackButton(),
      ),
      body: orderAsync.when(
        data: (order) => _OrderDetailContent(order: order),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.textDisabled),
              const SizedBox(height: 12),
              Text('No se pudo cargar el pedido.',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    ref.refresh(orderDetailProvider(orderId).future),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderDetailContent extends StatelessWidget {
  const _OrderDetailContent({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat("d 'de' MMMM yyyy, HH:mm", 'es_PE');
    final currencyFormatter =
        NumberFormat.currency(locale: 'es_PE', symbol: 'S/. ', decimalDigits: 2);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Header card ──────────────────────────────────────────────────────
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pedido #${order.shortId}',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            dateFormatter.format(order.orderDate),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    StatusChip(
                        status: order.status,
                        label: order.statusLabel,
                        large: true),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor(order.status).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 16, color: statusColor(order.status)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.statusDescription,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: statusColor(order.status),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.person_outline,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Asesor: ${order.advisorName}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (order.advisorPhone != null)
                      IconButton.outlined(
                        icon: const Icon(Icons.phone, size: 18),
                        tooltip: 'Llamar al asesor',
                        onPressed: () =>
                            launchUrl(Uri.parse('tel:${order.advisorPhone}')),
                        style: IconButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.all(6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                  ],
                ),
                if (order.sapOrderId != null) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onLongPress: () {
                      Clipboard.setData(
                          ClipboardData(text: order.sapOrderId!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('N° SAP copiado al portapapeles')),
                      );
                    },
                    child: Row(
                      children: [
                        const Icon(Icons.tag,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'N° SAP: ${order.sapOrderId}',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ── Timeline ─────────────────────────────────────────────────────────
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estado del pedido',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                StatusTimeline(
                  history: order.statusHistory,
                  currentStatus: order.status,
                  allSteps: const [],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ── Products ─────────────────────────────────────────────────────────
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Productos',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                ...order.items.asMap().entries.map((entry) {
                  final i = entry.key;
                  final item = entry.value;
                  return Column(
                    children: [
                      if (i > 0) const Divider(height: 1),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    '${item.quantity.toStringAsFixed(item.quantity.truncateToDouble() == item.quantity ? 0 : 1)} ${item.unit}  ·  ${currencyFormatter.format(item.unitPriceWithIgv)} c/u',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              currencyFormatter
                                  .format(item.subtotalWithIgv),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
                const Divider(),
                const SizedBox(height: 4),
                _TotalRow(
                    label: 'Subtotal',
                    value: order.subtotal,
                    formatter: currencyFormatter),
                const SizedBox(height: 4),
                _TotalRow(
                    label: 'IGV (18%)',
                    value: order.igv,
                    formatter: currencyFormatter),
                const Divider(),
                _TotalRow(
                  label: 'Total',
                  value: order.total,
                  formatter: currencyFormatter,
                  bold: true,
                ),
              ],
            ),
          ),
        ),

        // ── Notes ────────────────────────────────────────────────────────────
        if (order.notes != null && order.notes!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notas del pedido',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(order.notes!,
                      style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ),
        ],

        // ── Conformidad (firma) — placeholder en modo demo ────────────────────
        if (order.clientSignatureName != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Conformidad registrada',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Firmado por ${order.clientSignatureName}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Firma disponible en producción',
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(color: AppColors.textDisabled),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    required this.formatter,
    this.bold = false,
  });
  final String label;
  final double value;
  final NumberFormat formatter;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(formatter.format(value), style: style),
      ],
    );
  }
}
