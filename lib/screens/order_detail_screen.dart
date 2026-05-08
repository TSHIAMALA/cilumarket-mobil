import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../models/order_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../providers/order_provider.dart';
import 'add_product_to_order_screen.dart';
import '../widgets/payment_mock_dialog.dart';

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _detailedOrder;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();

    if (auth.isAuthenticated) {
      final detail = await data.getOrderDetail(
        auth.email!,
        auth.password!,
        widget.order.id.toString(),
      );
      if (mounted) {
        setState(() {
          _detailedOrder = detail ?? widget.order;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _detailedOrder ?? widget.order;
    final statusColor = AppTheme.getStatusColor(order.status);
    final statusLabel = AppTheme.getStatusLabel(order.status);
    final statusIcon = AppTheme.getStatusIcon(order.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(order.number),
        actions: [
          if (order.status == 0)
            PopupMenuButton<String>(
              onSelected: (val) => _handleAction(val, order),
              itemBuilder: (ctx) => [
                if (order.products != null && order.products!.isNotEmpty)
                  const PopupMenuItem(
                    value: 'validate',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: AppTheme.success, size: 20),
                        SizedBox(width: 8),
                        Text('Valider la commande'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(Icons.cancel_outlined, color: AppTheme.error, size: 20),
                      SizedBox(width: 8),
                      Text('Annuler la commande'),
                    ],
                  ),
                ),
              ],
            ),
          if (order.status == 1)
            PopupMenuButton<String>(
              onSelected: (val) => _handleAction(val, order),
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'pay',
                  child: Row(
                    children: [
                      Icon(Icons.payment_outlined, color: AppTheme.primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text('Payer la commande'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: _loadDetail,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ─── Badge statut ────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.08),
                        borderRadius: AppTheme.radiusMd,
                        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(statusIcon, color: statusColor, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Statut de la commande',
                                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ─── Informations ────────────────
                    _DetailSection(
                      title: 'Informations',
                      children: [
                        _DetailRow(label: 'Numéro', value: order.number),
                        if (order.dateCreate != null)
                          _DetailRow(
                            label: 'Date de création',
                            value: order.dateCreate!.substring(0, 10),
                          ),
                        if (order.market != null)
                          _DetailRow(label: 'Marché', value: order.market!.label),
                        if (order.destination != null)
                          _DetailRow(label: 'Destination', value: order.destination!.label),
                        if (order.products != null && order.products!.isNotEmpty)
                          _DetailRow(
                            label: 'Quantité',
                            value: '${order.products!.fold<int>(0, (sum, p) => sum + p.quantity)}',
                          ),
                        _DetailRow(
                          label: 'Livraison',
                          value: order.isDeliver ? 'Oui' : 'Non',
                        ),
                        if (order.isDeliver && order.dateDelivery != null)
                          _DetailRow(
                            label: 'Date livraison',
                            value: order.dateDelivery!.substring(0, 10),
                          ),
                        if (order.comment != null && order.comment!.isNotEmpty)
                          _DetailRow(label: 'Commentaire', value: order.comment!),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ─── Personnes ───────────────────
                    if (order.customer != null || order.prescriptor != null)
                      _DetailSection(
                        title: 'Personnes',
                        children: [
                          if (order.customer != null) ...[
                            _DetailRow(label: 'Client', value: order.customer!.username),
                            if (order.customer!.telephone != null && order.customer!.telephone!.isNotEmpty)
                              _DetailRow(label: 'Téléphone', value: order.customer!.telephone!),
                            if (order.customer!.email != null && order.customer!.email!.isNotEmpty)
                              _DetailRow(label: 'Email', value: order.customer!.email!),
                          ],
                          if (order.prescriptor != null) ...[
                            if (order.customer != null)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Divider(height: 1),
                              ),
                            _DetailRow(label: 'Prescripteur', value: order.prescriptor!.username),
                            if (order.prescriptor!.telephone != null && order.prescriptor!.telephone!.isNotEmpty)
                              _DetailRow(label: 'Téléphone', value: order.prescriptor!.telephone!),
                            if (order.prescriptor!.email != null && order.prescriptor!.email!.isNotEmpty)
                              _DetailRow(label: 'Email', value: order.prescriptor!.email!),
                          ],
                        ],
                      ),
                    const SizedBox(height: 16),

                    // ─── Produits ────────────────────
                    if (order.products != null && order.products!.isNotEmpty) ...[
                      _DetailSection(
                        title: 'Produits (${order.products!.length})',
                        children: [
                          ...order.products!.map((p) => _ProductDetailTile(
                            product: p,
                            orderStatus: order.status,
                            onRefresh: _loadDetail,
                          )),
                          if (order.status == 0 && order.market?.id != null) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final result = await Navigator.of(context).push(
                                    SlideRightRoute(
                                      page: AddProductToOrderScreen(
                                        orderId: order.id.toString(),
                                        marketId: order.market!.id.toString(),
                                      ),
                                    ),
                                  );
                                  if (result == true && context.mounted) {
                                    // Rafraîchir l'écran actuel
                                    _loadDetail();
                                  }
                                },
                                icon: const Icon(Icons.add_shopping_cart_rounded),
                                label: const Text('Ajouter un produit'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primaryColor,
                                  side: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
                                  shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                    ] else if (order.status == 0 && order.market?.id != null) ...[
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final result = await Navigator.of(context).push(
                              SlideRightRoute(
                                page: AddProductToOrderScreen(
                                  orderId: order.id.toString(),
                                  marketId: order.market!.id.toString(),
                                ),
                              ),
                            );
                            if (result == true && context.mounted) {
                              // Rafraîchir l'écran actuel
                              _loadDetail();
                            }
                          },
                          icon: const Icon(Icons.add_shopping_cart_rounded),
                          label: const Text('Ajouter un produit (Panier vide)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                            side: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ─── Montants ────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: AppTheme.radiusMd,
                        boxShadow: AppTheme.shadowSm,
                        border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        children: [
                          if (order.totalRegularAmount != null)
                            _AmountRow(
                              label: 'Montant produits',
                              amount: order.totalRegularAmount!,
                              currency: order.regularAmountCurrency?.acronym ?? '',
                              color: AppTheme.textPrimary,
                              labelColor: AppTheme.textSecondary,
                            ),
                          if (order.globalItineraryCost != null && order.globalItineraryCost! > 0)
                            _AmountRow(
                              label: 'Coût transport',
                              amount: order.globalItineraryCost!,
                              currency: order.itineraryCurrency?.acronym ?? '',
                              color: AppTheme.accentColor,
                              labelColor: AppTheme.textSecondary,
                            ),
                          if (order.totalCustomerAmount != null && order.totalCustomerAmount! > 0)
                            _AmountRow(
                              label: 'Montant client',
                              amount: order.totalCustomerAmount!,
                              currency: order.customerAmountCurrency?.acronym ?? '',
                              color: AppTheme.success,
                              labelColor: AppTheme.textSecondary,
                            ),
                          
                          if (order.totalRegularAmount != null) ...[
                            const SizedBox(height: 12),
                            Divider(color: Colors.grey.shade200),
                            const SizedBox(height: 12),
                            
                            // Total Standard
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'TOTAL (Produits + Transp.)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                Text(
                                  '${((order.totalRegularAmount ?? 0) + (order.globalItineraryCost ?? 0)).toStringAsFixed(2)} ${order.regularAmountCurrency?.acronym ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          if (order.totalCustomerAmount != null && order.totalCustomerAmount! > 0) ...[
                            const SizedBox(height: 12),
                            // Total Client
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: AppTheme.radiusSm,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'TOTAL CLIENT',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '${((order.totalCustomerAmount ?? 0) + (order.globalItineraryCost ?? 0)).toStringAsFixed(2)} ${order.customerAmountCurrency?.acronym ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 18, // Plus grand pour se démarquer
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (order.status == 1) ...[
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: () => _handleAction('pay', order),
                          icon: const Icon(Icons.payment, size: 24),
                          label: const Text(
                            'PAYER LA COMMANDE',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.success, // Changé en vert
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppTheme.radiusMd,
                            ),
                            elevation: 4,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  void _handleAction(String action, OrderModel order) async {
    if (action == 'pay') {
      final totalAmount = (order.totalCustomerAmount != null && order.totalCustomerAmount! > 0 
          ? order.totalCustomerAmount! 
          : (order.totalRegularAmount ?? 0.0)) + (order.globalItineraryCost ?? 0.0);
      final currency = (order.totalCustomerAmount != null && order.totalCustomerAmount! > 0)
          ? (order.customerAmountCurrency?.acronym ?? '')
          : (order.regularAmountCurrency?.acronym ?? '');
          
      final auth = context.read<AuthProvider>();
      PaymentMockDialog.show(
        context, 
        amount: totalAmount, 
        currency: currency.isEmpty ? 'USD' : currency,
        orderedId: order.id,
        login: auth.email ?? '',
        password: auth.password ?? '',
        onSuccess: () => _loadDetail(),
      );
    } else if (action == 'cancel') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Annuler la commande'),
          content: Text('Voulez-vous vraiment annuler ${order.number} ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Non'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
              child: const Text('Oui, annuler'),
            ),
          ],
        ),
      );

      if (confirm == true && mounted) {
        final auth = context.read<AuthProvider>();
        final orderProv = context.read<OrderProvider>();
        final success = await orderProv.cancelOrder(
          auth.email!,
          auth.password!,
          order.id.toString(),
        );
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Commande annulée avec succès'),
              backgroundColor: AppTheme.success,
            ),
          );
          Navigator.of(context).pop(true); // Retourner avec indicateur de refresh
        }
      }
    } else if (action == 'validate') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Valider la commande'),
          content: Text('Voulez-vous vraiment valider ${order.number} ? Vous ne pourrez plus la modifier ensuite.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Non'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
              child: const Text('Oui, valider'),
            ),
          ],
        ),
      );

      if (confirm == true && mounted) {
        final auth = context.read<AuthProvider>();
        final orderProv = context.read<OrderProvider>();
        final success = await orderProv.validateExistingOrder(
          auth.email!,
          auth.password!,
          order.id.toString(),
        );
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Commande validée avec succès'),
              backgroundColor: AppTheme.success,
            ),
          );
          Navigator.of(context).pop(true); // Retourner avec indicateur de refresh
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(orderProv.errorMessage.isNotEmpty ? orderProv.errorMessage : 'Erreur de validation'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      }
    }
  }
}

// ─── Composants ─────────────────────────────────────────

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: AppTheme.radiusMd,
            boxShadow: AppTheme.shadowSm,
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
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
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductDetailTile extends StatelessWidget {
  final OrderedProductModel product;
  final int orderStatus;
  final VoidCallback? onRefresh;

  const _ProductDetailTile({required this.product, required this.orderStatus, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppTheme.radiusSm,
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.productLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (orderStatus == 0)
                InkWell(
                  onTap: () {
                    // Supprimer le produit
                    _confirmDeleteProduct(context, product);
                  },
                  child: const Icon(Icons.close_rounded, size: 18, color: AppTheme.error),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Prix Unitaire: ${product.unitPrice.toStringAsFixed(2)} ${product.unitPriceCurrency}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              Text(
                'Qté: ${product.quantity}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: ${product.regularAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (product.customerAmount != null)
                Text(
                  'Prix Client: ${product.customerAmount!.toStringAsFixed(2)} ${product.customerAmountCurrencyLabel ?? ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.success,
                  ),
                ),
            ],
          ),
          if (product.totalProductItineraryCost != null && product.totalProductItineraryCost! > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Transport: ${product.totalProductItineraryCost!.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmDeleteProduct(BuildContext context, OrderedProductModel product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retirer le produit'),
        content: Text('Retirer "${product.productLabel}" de la commande ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Non'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final auth = context.read<AuthProvider>();
      final orderProv = context.read<OrderProvider>();
      final success = await orderProv.deleteProductFromOrder(
        auth.email!,
        auth.password!,
        product.id.toString(),
      );
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit retiré'),
            backgroundColor: AppTheme.success,
          ),
        );
        onRefresh?.call();
      }
    }
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final double amount;
  final String currency;
  final Color? color;
  final Color? labelColor;

  const _AmountRow({
    required this.label,
    required this.amount,
    required this.currency,
    this.color,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: labelColor ?? Colors.white.withValues(alpha: 0.8),
            ),
          ),
          Text(
            '${amount.toStringAsFixed(2)} $currency',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
