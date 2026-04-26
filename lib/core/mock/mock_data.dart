import '../models/client_user.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/status_history.dart';

const mockUser = ClientUser(
  id: 'u-001',
  name: 'Lubricentro Los Pinos',
  city: 'Lima, Perú',
  email: 'demo@lubricentro.pe',
);

final mockOrders = <Order>[
  // ── En camino ────────────────────────────────────────────────────────────
  Order(
    id: 'ord-001',
    shortId: 'S-2145',
    orderDate: DateTime.now().subtract(const Duration(days: 3)),
    advisorName: 'Carlos Quispe',
    advisorPhone: '+51 987 654 321',
    status: 'dispatched',
    statusLabel: 'En camino',
    statusDescription:
        'Tu pedido salió del almacén y está en camino a tu local.',
    total: 2832.00,
    subtotal: 2400.00,
    igv: 432.00,
    itemsCount: 3,
    sapOrderId: '4500012145',
    items: [
      OrderItem(
        productName: 'Mobil Super 1000 15W-40 × 4L',
        sku: 'MOB-S1000-15W40-4L',
        quantity: 12,
        unit: 'und',
        unitPriceWithIgv: 89.00,
        subtotalWithIgv: 1068.00,
      ),
      OrderItem(
        productName: 'Shell Helix HX3 20W-50 × 4L',
        sku: 'SHL-HX3-20W50-4L',
        quantity: 10,
        unit: 'und',
        unitPriceWithIgv: 76.40,
        subtotalWithIgv: 764.00,
      ),
      OrderItem(
        productName: 'Castrol GTX 10W-40 × 4L',
        sku: 'CAS-GTX-10W40-4L',
        quantity: 12,
        unit: 'und',
        unitPriceWithIgv: 83.33,
        subtotalWithIgv: 1000.00,
      ),
    ],
    statusHistory: [
      StatusHistory(
        status: 'synced',
        label: 'Recibido',
        timestamp: DateTime.now().subtract(const Duration(days: 3, hours: 5)),
      ),
      StatusHistory(
        status: 'in_sap',
        label: 'En preparación',
        timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
      ),
      StatusHistory(
        status: 'dispatched',
        label: 'En camino',
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      ),
    ],
  ),

  // ── En preparación ───────────────────────────────────────────────────────
  Order(
    id: 'ord-002',
    shortId: 'S-2139',
    orderDate: DateTime.now().subtract(const Duration(days: 5)),
    advisorName: 'Fabrizio Torres',
    advisorPhone: '+51 912 345 678',
    status: 'in_sap',
    statusLabel: 'En preparación',
    statusDescription: 'Tu pedido está siendo preparado en nuestro almacén.',
    total: 1180.40,
    subtotal: 1000.34,
    igv: 180.06,
    itemsCount: 2,
    sapOrderId: '4500012139',
    items: [
      OrderItem(
        productName: 'Mobil Delvac MX 15W-40 × 20L',
        sku: 'MOB-DELVAC-15W40-20L',
        quantity: 4,
        unit: 'gln',
        unitPriceWithIgv: 210.00,
        subtotalWithIgv: 840.00,
      ),
      OrderItem(
        productName: 'Grasa Mobilgrease XHP 222',
        sku: 'MOB-GREASE-XHP222',
        quantity: 8,
        unit: 'kg',
        unitPriceWithIgv: 42.55,
        subtotalWithIgv: 340.40,
      ),
    ],
    statusHistory: [
      StatusHistory(
        status: 'synced',
        label: 'Recibido',
        timestamp: DateTime.now().subtract(const Duration(days: 5, hours: 4)),
      ),
      StatusHistory(
        status: 'in_sap',
        label: 'En preparación',
        timestamp: DateTime.now().subtract(const Duration(days: 4, hours: 6)),
      ),
    ],
  ),

  // ── Recibido ─────────────────────────────────────────────────────────────
  Order(
    id: 'ord-003',
    shortId: 'S-2131',
    orderDate: DateTime.now().subtract(const Duration(days: 7)),
    advisorName: 'Carlos Quispe',
    advisorPhone: '+51 987 654 321',
    status: 'synced',
    statusLabel: 'Recibido',
    statusDescription: 'Recibimos tu pedido y lo estamos procesando.',
    total: 590.00,
    subtotal: 500.00,
    igv: 90.00,
    itemsCount: 1,
    items: [
      OrderItem(
        productName: 'Shell Rimula R4 15W-40 × 20L',
        sku: 'SHL-RIM-R4-15W40-20L',
        quantity: 5,
        unit: 'gln',
        unitPriceWithIgv: 118.00,
        subtotalWithIgv: 590.00,
      ),
    ],
    statusHistory: [
      StatusHistory(
        status: 'synced',
        label: 'Recibido',
        timestamp: DateTime.now().subtract(const Duration(days: 7, hours: 1)),
      ),
    ],
  ),

  // ── Entregado ─────────────────────────────────────────────────────────────
  Order(
    id: 'ord-004',
    shortId: 'S-2120',
    orderDate: DateTime.now().subtract(const Duration(days: 14)),
    advisorName: 'Fabrizio Torres',
    advisorPhone: '+51 912 345 678',
    status: 'delivered',
    statusLabel: 'Entregado',
    statusDescription: 'Tu pedido fue entregado. ¡Gracias por tu preferencia!',
    total: 3540.00,
    subtotal: 3000.00,
    igv: 540.00,
    itemsCount: 4,
    sapOrderId: '4500012120',
    clientSignatureName: 'Rosa Mendoza',
    notes: 'Entrega en puerta trasera del taller.',
    items: [
      OrderItem(
        productName: 'Mobil Super 1000 15W-40 × 4L',
        sku: 'MOB-S1000-15W40-4L',
        quantity: 24,
        unit: 'und',
        unitPriceWithIgv: 89.00,
        subtotalWithIgv: 2136.00,
      ),
      OrderItem(
        productName: 'Castrol GTX 10W-40 × 4L',
        sku: 'CAS-GTX-10W40-4L',
        quantity: 6,
        unit: 'und',
        unitPriceWithIgv: 83.33,
        subtotalWithIgv: 500.00,
      ),
      OrderItem(
        productName: 'Filtro de aceite Sakura C-1008',
        sku: 'SAK-C1008',
        quantity: 12,
        unit: 'und',
        unitPriceWithIgv: 14.00,
        subtotalWithIgv: 168.00,
      ),
      OrderItem(
        productName: 'Refrigerante Prestone 50/50 × 1gal',
        sku: 'PRE-REF-50-1G',
        quantity: 6,
        unit: 'gln',
        unitPriceWithIgv: 123.00,
        subtotalWithIgv: 736.00,
      ),
    ],
    statusHistory: [
      StatusHistory(
        status: 'synced',
        label: 'Recibido',
        timestamp: DateTime.now().subtract(const Duration(days: 14, hours: 6)),
      ),
      StatusHistory(
        status: 'in_sap',
        label: 'En preparación',
        timestamp: DateTime.now().subtract(const Duration(days: 13, hours: 4)),
      ),
      StatusHistory(
        status: 'dispatched',
        label: 'En camino',
        timestamp: DateTime.now().subtract(const Duration(days: 12, hours: 8)),
      ),
      StatusHistory(
        status: 'delivered',
        label: 'Entregado',
        timestamp: DateTime.now().subtract(const Duration(days: 11, hours: 10)),
      ),
    ],
  ),

  // ── Entregado (antiguo) ───────────────────────────────────────────────────
  Order(
    id: 'ord-005',
    shortId: 'S-2098',
    orderDate: DateTime.now().subtract(const Duration(days: 30)),
    advisorName: 'Carlos Quispe',
    advisorPhone: '+51 987 654 321',
    status: 'delivered',
    statusLabel: 'Entregado',
    statusDescription: 'Tu pedido fue entregado. ¡Gracias por tu preferencia!',
    total: 1534.80,
    subtotal: 1300.68,
    igv: 234.12,
    itemsCount: 2,
    sapOrderId: '4500012098',
    clientSignatureName: 'Rosa Mendoza',
    items: [
      OrderItem(
        productName: 'Shell Helix HX7 10W-40 × 4L',
        sku: 'SHL-HX7-10W40-4L',
        quantity: 10,
        unit: 'und',
        unitPriceWithIgv: 95.00,
        subtotalWithIgv: 950.00,
      ),
      OrderItem(
        productName: 'Mobil ATF 220 × 1L',
        sku: 'MOB-ATF220-1L',
        quantity: 12,
        unit: 'und',
        unitPriceWithIgv: 48.90,
        subtotalWithIgv: 586.80,
      ),
    ],
    statusHistory: [
      StatusHistory(
        status: 'synced',
        label: 'Recibido',
        timestamp: DateTime.now().subtract(const Duration(days: 30, hours: 3)),
      ),
      StatusHistory(
        status: 'in_sap',
        label: 'En preparación',
        timestamp: DateTime.now().subtract(const Duration(days: 29, hours: 5)),
      ),
      StatusHistory(
        status: 'dispatched',
        label: 'En camino',
        timestamp: DateTime.now().subtract(const Duration(days: 28, hours: 7)),
      ),
      StatusHistory(
        status: 'delivered',
        label: 'Entregado',
        timestamp: DateTime.now().subtract(const Duration(days: 27, hours: 4)),
      ),
    ],
  ),

  // ── Cancelado ─────────────────────────────────────────────────────────────
  Order(
    id: 'ord-006',
    shortId: 'S-2085',
    orderDate: DateTime.now().subtract(const Duration(days: 21)),
    advisorName: 'Fabrizio Torres',
    advisorPhone: '+51 912 345 678',
    status: 'cancelled',
    statusLabel: 'Cancelado',
    statusDescription:
        'Este pedido fue cancelado. Contacta a tu asesor si tienes dudas.',
    total: 720.00,
    subtotal: 610.17,
    igv: 109.83,
    itemsCount: 1,
    items: [
      OrderItem(
        productName: 'Castrol Edge 5W-40 × 4L',
        sku: 'CAS-EDGE-5W40-4L',
        quantity: 8,
        unit: 'und',
        unitPriceWithIgv: 90.00,
        subtotalWithIgv: 720.00,
      ),
    ],
    statusHistory: [
      StatusHistory(
        status: 'synced',
        label: 'Recibido',
        timestamp: DateTime.now().subtract(const Duration(days: 21, hours: 2)),
      ),
      StatusHistory(
        status: 'cancelled',
        label: 'Cancelado',
        timestamp: DateTime.now().subtract(const Duration(days: 20, hours: 8)),
      ),
    ],
  ),
];
