import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../services/api_service.dart';
import 'order_detail_screen.dart';

/// Écran listant les commandes prises en charge par le distributeur
/// Avec possibilité de relâcher (remettre sur le marché)
class DistributorDeliveriesScreen extends StatefulWidget {
  final bool showScaffold;
  final int initialIndex;
  const DistributorDeliveriesScreen({super.key, this.showScaffold = true, this.initialIndex = 0});

  @override
  State<DistributorDeliveriesScreen> createState() => _DistributorDeliveriesScreenState();
}

class _DistributorDeliveriesScreenState extends State<DistributorDeliveriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() {
    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();
    if (auth.isAuthenticated) {
      data.loadDistributorNotDelivered(auth.email!, auth.password!);
      data.loadDistributorDelivered(auth.email!, auth.password!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = TabBarView(
      controller: _tabController,
      children: [
        _OrdersTab(
          ordersSelector: (data) => data.distributorNotDelivered,
          isLoadingSelector: (data) => data.isLoadingDistributorOrders,
          emptyMessage: 'Aucune commande en cours',
          emptySubMessage: 'Prenez en charge des commandes depuis les marchés',
          showUnsupport: true,
          onRefresh: _refresh,
        ),
        _OrdersTab(
          ordersSelector: (data) => data.distributorDelivered,
          isLoadingSelector: (data) => data.isLoadingDistributorOrders,
          emptyMessage: 'Aucune commande livrée',
          emptySubMessage: 'Vos commandes livrées apparaîtront ici',
          showUnsupport: false,
          onRefresh: _refresh,
        ),
      ],
    );

    return widget.showScaffold
        ? Scaffold(
            appBar: AppBar(
              title: const Text('Mes Livraisons'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _refresh,
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(text: 'En cours', icon: Icon(Icons.pending_actions_rounded, size: 20)),
                  Tab(text: 'Livrées', icon: Icon(Icons.done_all_rounded, size: 20)),
                ],
              ),
            ),
            body: bodyContent,
          )
        : Column(
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: AppTheme.primaryColor,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: Colors.grey.shade500,
                tabs: const [
                  Tab(text: 'En cours', icon: Icon(Icons.pending_actions_rounded, size: 20)),
                  Tab(text: 'Livrées', icon: Icon(Icons.done_all_rounded, size: 20)),
                ],
              ),
              Expanded(child: bodyContent),
            ],
          );
  }
}

class _OrdersTab extends StatelessWidget {
  final List<OrderModel> Function(DataProvider) ordersSelector;
  final bool Function(DataProvider) isLoadingSelector;
  final String emptyMessage;
  final String emptySubMessage;
  final bool showUnsupport;
  final VoidCallback onRefresh;

  const _OrdersTab({
    required this.ordersSelector,
    required this.isLoadingSelector,
    required this.emptyMessage,
    required this.emptySubMessage,
    required this.showUnsupport,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, data, _) {
        final orders = ordersSelector(data);
        final isLoading = isLoadingSelector(data);

        if (isLoading && orders.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_shipping_outlined,
                    size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  emptyMessage,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  emptySubMessage,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Rafraîchir'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppTheme.primaryColor,
          onRefresh: () async => onRefresh(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _DeliveryCard(
                order: orders[index],
                showUnsupport: showUnsupport,
                onRefresh: onRefresh,
              );
            },
          ),
        );
      },
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  final OrderModel order;
  final bool showUnsupport;
  final VoidCallback onRefresh;

  const _DeliveryCard({
    required this.order,
    required this.showUnsupport,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.getStatusColor(order.status);
    final statusLabel = AppTheme.getStatusLabel(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppTheme.radiusMd,
        boxShadow: AppTheme.shadowSm,
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppTheme.radiusMd,
        child: InkWell(
          borderRadius: AppTheme.radiusMd,
          onTap: () async {
            final result = await Navigator.of(context).push(
              FadeScaleRoute(page: OrderDetailScreen(order: order)),
            );
            if (result == true) onRefresh();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        order.number,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: AppTheme.radiusSm,
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Infos
                if (order.market != null)
                  _InfoRow(icon: Icons.storefront_outlined, label: 'Marché', value: order.market!.label),

                if (order.customer != null) ...[
                  _InfoRow(icon: Icons.person_outline_rounded, label: 'Client', value: order.customer!.username),
                  if (order.customer!.telephone != null && order.customer!.telephone!.isNotEmpty)
                    _InfoRow(icon: Icons.phone_outlined, label: 'Tél', value: order.customer!.telephone!),
                  if (order.customer!.email != null && order.customer!.email!.isNotEmpty)
                    _InfoRow(icon: Icons.email_outlined, label: 'Email', value: order.customer!.email!),
                ],

                if (order.destination != null)
                  _InfoRow(icon: Icons.place_outlined, label: 'Destination', value: order.destination!.label),

                if (order.dateCreate != null)
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date',
                    value: order.dateCreate!.length >= 10
                        ? order.dateCreate!.substring(0, 10)
                        : order.dateCreate!,
                  ),

                if (order.products != null && order.products!.isNotEmpty)
                  _InfoRow(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Quantité',
                    value: '${order.products!.fold<int>(0, (sum, p) => sum + p.quantity)}',
                  ),

                // Montant
                if (order.totalRegularAmount != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.05),
                      borderRadius: AppTheme.radiusSm,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Montant total',
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                        Text(
                          '${order.totalRegularAmount!.toStringAsFixed(2)} ${order.regularAmountCurrency?.acronym ?? ''}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Bouton relâcher
                if (showUnsupport) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => _unsupportOrder(context, order),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: const Text(
                        'Remettre sur le marché',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentColor,
                        side: const BorderSide(color: AppTheme.accentColor),
                        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _unsupportOrder(BuildContext context, OrderModel order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remettre sur le marché'),
        content: Text(
          'Voulez-vous remettre la commande ${order.number} sur le marché ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.undo_rounded, size: 18),
            label: const Text('Confirmer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    // Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(color: AppTheme.primaryColor),
            SizedBox(width: 20),
            Text('Remise sur le marché...'),
          ],
        ),
      ),
    );

    final auth = context.read<AuthProvider>();
    final apiService = ApiService();
    final response = await apiService.unsupportOrder(
      auth.email!,
      auth.password!,
      order.id.toString(),
    );
    apiService.dispose();

    if (context.mounted) Navigator.of(context).pop(); // fermer le loading

    if (context.mounted) {
      if (response.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Commande ${order.number} remise sur le marché'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
          ),
        );
        onRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${response.message}'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
          ),
        );
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.grey.shade500),
          const SizedBox(width: 6),
          Text('$label: ', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
