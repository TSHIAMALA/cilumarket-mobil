import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'order_detail_screen.dart';
import 'create_order_screen.dart';

class OrdersScreen extends StatefulWidget {
  final bool showScaffold;
  final int? filterStatus;
  
  const OrdersScreen({
    super.key, 
    this.showScaffold = true,
    this.filterStatus,
  });

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _loadOrders();
  }

  void _loadOrders() {
    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();

    if (auth.isAuthenticated) {
      final userType = auth.user!.userType;
      if (userType == 3) {
        // Prescripteur
        data.loadPrescriptorOrders(auth.email!, auth.password!);
      } else if (userType == 2) {
        // Commercial
        data.loadCommercialOrders(auth.email!, auth.password!);
      } else {
        // Client (4) ou autres
        data.loadCustomerOrders(auth.email!, auth.password!);
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final floatingBtn = Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final userType = auth.user?.userType ?? 4;
          // Afficher le FAB pour clients (4) et prescripteurs (3)
          if (userType == 4 || userType == 3) {
            return FloatingActionButton.extended(
              onPressed: () async {
                // Charger les destinations si nécessaire
                final data = context.read<DataProvider>();
                if (data.destinations.isEmpty && auth.isAuthenticated) {
                  await data.loadDestinations(auth.email!, auth.password!);
                }
                if (context.mounted) {
                  final result = await Navigator.of(context).push(
                    SlideUpRoute(page: const CreateOrderScreen()),
                  );
                  // Recharger les commandes après retour
                  if (result == true || result == null) {
                    _loadOrders();
                  }
                }
              },
              backgroundColor: AppTheme.accentColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Nouvelle commande',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      );

    final bodyContent = Consumer<DataProvider>(
        builder: (context, data, _) {


          final displayedOrders = widget.filterStatus != null
              ? data.orders.where((o) => o.status == widget.filterStatus).toList()
              : data.orders;

          if (displayedOrders.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune commande',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vos commandes apparaîtront ici',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }

          if (displayedOrders.isNotEmpty && _animController.status == AnimationStatus.dismissed) {
             _animController.forward();
          }

          return Stack(
            children: [
              RefreshIndicator(
                color: AppTheme.primaryColor,
            onRefresh: () async {
              _loadOrders();
              _animController.reset();
              _animController.forward();
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: displayedOrders.length,
              itemBuilder: (context, index) {
                final order = displayedOrders[index];
                
                final Animation<double> animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _animController,
                    curve: Interval(
                      (index / (displayedOrders.length > 10 ? 10 : displayedOrders.length)).clamp(0.0, 1.0),
                      ((index + 1) / (displayedOrders.length > 10 ? 10 : displayedOrders.length)).clamp(0.0, 1.0),
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                );

                return AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: Transform.translate(
                        offset: Offset(0, 50 * (1.0 - animation.value)),
                        child: child,
                      ),
                    );
                  },
                  child: _OrderCard(
                    order: order,
                    onTap: () => _openDetail(order),
                  ),
                );
              },
            ),
          ),
          if (data.isLoadingOrders)
            Positioned.fill(
              child: Container(
                color: Colors.white.withValues(alpha: 0.6),
                child: const Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryColor),
                ),
              ),
            ),
        ],
      );
        },
      );

    final title = widget.filterStatus != null 
        ? 'Commandes ${AppTheme.getStatusLabel(widget.filterStatus!)}'
        : 'Mes Commandes';

    return widget.showScaffold
        ? Scaffold(
            appBar: AppBar(
              title: Text(title),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _loadOrders,
                ),
              ],
            ),
            floatingActionButton: floatingBtn,
            body: bodyContent,
          )
        : Column(
            children: [
              Expanded(child: bodyContent),
            ],
          );
  }

  void _openDetail(OrderModel order) async {
    final result = await Navigator.of(context).push(
      FadeScaleRoute(page: OrderDetailScreen(order: order)),
    );
    if (result == true) {
      _loadOrders();
    }
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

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
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppTheme.radiusMd,
        child: InkWell(
          borderRadius: AppTheme.radiusMd,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header : Numéro + Status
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: AppTheme.radiusSm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 14, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Informations
                if (order.market != null)
                  _InfoRow(
                    icon: Icons.storefront_outlined,
                    label: 'Marché',
                    value: order.market!.label,
                  ),

                if (order.customer != null) ...[
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Client',
                    value: order.customer!.username,
                  ),
                  if (order.customer!.telephone != null && order.customer!.telephone!.isNotEmpty)
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Tél',
                      value: order.customer!.telephone!,
                    ),
                  if (order.customer!.email != null && order.customer!.email!.isNotEmpty)
                    _InfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: order.customer!.email!,
                    ),
                ],

                if (order.dateCreate != null)
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date',
                    value: order.dateCreate!.substring(0, 10),
                  ),

                if (order.products != null && order.products!.isNotEmpty)
                  _InfoRow(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Quantité',
                    value: '${order.products!.fold<int>(0, (sum, p) => sum + p.quantity)}',
                  ),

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
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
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
