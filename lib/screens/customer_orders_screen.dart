import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'order_detail_screen.dart';
import 'create_order_screen.dart';

class CustomerOrdersScreen extends StatefulWidget {
  final dynamic customerId;
  final String customerName;

  const CustomerOrdersScreen({
    super.key,
    required this.customerId,
    required this.customerName,
  });

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOrders());
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();

    if (auth.isAuthenticated) {
      await data.loadPrescriptorOrders(auth.email!, auth.password!);
    }

    if (mounted) {
      setState(() {
        // Filtrer les commandes pour ce client
        _orders = data.orders.where((o) {
          return o.customer?.id.toString() == widget.customerId.toString();
        }).toList();
        _orders.sort((a, b) => (b.dateCreate ?? '').compareTo(a.dateCreate ?? ''));
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Commandes du client', style: TextStyle(fontSize: 16)),
            Text(
              widget.customerName,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadOrders,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final data = context.read<DataProvider>();
          final auth = context.read<AuthProvider>();
          if (data.destinations.isEmpty && auth.isAuthenticated) {
            await data.loadDestinations(auth.email!, auth.password!);
          }
          if (context.mounted) {
            final result = await Navigator.of(context).push(
              SlideUpRoute(
                page: CreateOrderScreen(
                  prescriptorCustomerId: int.tryParse(widget.customerId.toString()),
                  prescriptorCustomerName: widget.customerName,
                ),
              ),
            );
            if (result == true) _loadOrders();
          }
        },
        backgroundColor: AppTheme.accentColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('Nouvelle commande', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'Aucune commande',
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ce client n\'a pas encore de commandes',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppTheme.primaryColor,
                  onRefresh: _loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      return _OrderCard(order: order);
                    },
                  ),
                ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.getStatusColor(order.status);
    final statusLabel = AppTheme.getStatusLabel(order.status);
    final statusIcon = AppTheme.getStatusIcon(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppTheme.radiusMd,
        boxShadow: AppTheme.shadowSm,
        border: Border.all(color: statusColor.withOpacity(0.15)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppTheme.radiusMd,
        child: InkWell(
          borderRadius: AppTheme.radiusMd,
          onTap: () {
            Navigator.of(context).push(
              SlideRightRoute(page: OrderDetailScreen(order: order)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.number,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 12, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (order.dateCreate != null) ...[
                      Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(
                        order.dateCreate!.substring(0, 10),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (order.market != null) ...[
                      Icon(Icons.storefront_outlined, size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          order.market!.label,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                if (order.products != null && order.products!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${order.products!.length} produit${order.products!.length > 1 ? 's' : ''}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      if (order.totalRegularAmount != null)
                        Text(
                          '${order.totalRegularAmount!.toStringAsFixed(2)} ${order.regularAmountCurrency?.acronym ?? ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
