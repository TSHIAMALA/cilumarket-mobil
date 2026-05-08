import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'order_detail_screen.dart';

/// Écran affichant les commandes réservées (validées) pour un marché donné
/// Le distributeur peut prendre en charge ou relâcher une commande
class DistributorMarketOrdersScreen extends StatefulWidget {
  final int marketId;
  final String marketLabel;

  const DistributorMarketOrdersScreen({
    super.key,
    required this.marketId,
    required this.marketLabel,
  });

  @override
  State<DistributorMarketOrdersScreen> createState() =>
      _DistributorMarketOrdersScreenState();
}

class _DistributorMarketOrdersScreenState
    extends State<DistributorMarketOrdersScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  List<OrderModel> _orders = [];
  bool _isLoading = true;
  String _errorMessage = '';
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _loadOrders();
  }

  @override
  void dispose() {
    _animController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    // Charger les commandes du marché avec statut "validée" (1) = réservée
    final response = await _apiService.getMarketOrdersByStatus(
      auth.email!,
      auth.password!,
      widget.marketId.toString(),
      '1', // statut validée = disponible pour prise en charge
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.isSuccess && response.data != null) {
          _orders = (response.data as List)
              .map((o) => OrderModel.fromJson(o))
              .toList();
          _animController.reset();
          _animController.forward();
        } else {
          _errorMessage = response.message;
        }
      });
    }
  }

  Future<void> _supportOrder(OrderModel order) async {
    final commentController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Prendre en charge'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Voulez-vous prendre en charge la commande ${order.number} ?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Commentaire',
                hintText: 'Ajoutez un commentaire...',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.local_shipping_rounded, size: 18),
            label: const Text('Prendre en charge'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final comment = commentController.text.trim().isEmpty
        ? 'Prise en charge'
        : commentController.text.trim();

    // Afficher un indicateur de chargement
    _showLoadingDialog('Prise en charge en cours...');

    final auth = context.read<AuthProvider>();
    final response = await _apiService.supportOrder(
      auth.email!,
      auth.password!,
      order.id.toString(),
      comment: comment,
    );

    if (mounted) Navigator.of(context).pop(); // Fermer le dialog de chargement

    if (mounted) {
      if (response.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Commande ${order.number} prise en charge !'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
        _loadOrders(); // Rafraîchir la liste
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${response.message}'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    }
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(color: AppTheme.primaryColor),
            const SizedBox(width: 20),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.marketLabel),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadOrders,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppTheme.primaryColor),
                  SizedBox(height: 16),
                  Text(
                    'Chargement des commandes...',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage,
                        style: TextStyle(color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _loadOrders,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : _orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'Aucune commande disponible',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Les commandes validées apparaîtront ici',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            onPressed: _loadOrders,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Rafraîchir'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppTheme.primaryColor,
                      onRefresh: _loadOrders,
                      child: Column(
                        children: [
                          // En-tête récapitulatif
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.assignment_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_orders.length} commande${_orders.length > 1 ? 's' : ''}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'disponible${_orders.length > 1 ? 's' : ''} pour prise en charge',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Liste des commandes
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              itemCount: _orders.length,
                              itemBuilder: (context, index) {
                                final order = _orders[index];

                                final Animation<double> animation =
                                    Tween<double>(begin: 0.0, end: 1.0).animate(
                                  CurvedAnimation(
                                    parent: _animController,
                                    curve: Interval(
                                      (index / (_orders.length > 10 ? 10 : _orders.length))
                                          .clamp(0.0, 1.0),
                                      ((index + 1) / (_orders.length > 10 ? 10 : _orders.length))
                                          .clamp(0.0, 1.0),
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                                );

                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.1),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: _DistributorOrderCard(
                                      order: order,
                                      onSupport: () => _supportOrder(order),
                                      onTap: () => _openDetail(order),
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

  void _openDetail(OrderModel order) async {
    final result = await Navigator.of(context).push(
      FadeScaleRoute(page: OrderDetailScreen(order: order)),
    );
    if (result == true) {
      _loadOrders();
    }
  }
}

class _DistributorOrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onSupport;
  final VoidCallback onTap;

  const _DistributorOrderCard({
    required this.order,
    required this.onSupport,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.getStatusColor(order.status);
    final statusLabel = AppTheme.getStatusLabel(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSm,
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête : Numéro + Statut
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
                        borderRadius: BorderRadius.circular(8),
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

                // Client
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

                // Destination
                if (order.destination != null)
                  _InfoRow(
                    icon: Icons.place_outlined,
                    label: 'Destination',
                    value: order.destination!.label,
                  ),

                // Date
                if (order.dateCreate != null)
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Date',
                    value: order.dateCreate!.length >= 10
                        ? order.dateCreate!.substring(0, 10)
                        : order.dateCreate!,
                  ),

                // Livraison demandée
                if (order.isDeliver)
                  _InfoRow(
                    icon: Icons.local_shipping_outlined,
                    label: 'Livraison',
                    value: order.dateDelivery != null && order.dateDelivery!.length >= 10
                        ? 'Oui — ${order.dateDelivery!.substring(0, 10)}'
                        : 'Oui',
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
                      borderRadius: BorderRadius.circular(8),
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

                const SizedBox(height: 12),

                // Bouton Prendre en charge
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onSupport,
                    icon: const Icon(Icons.local_shipping_rounded, size: 18),
                    label: const Text(
                      'Prendre en charge',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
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
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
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
