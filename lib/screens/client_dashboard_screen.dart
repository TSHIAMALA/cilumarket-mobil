import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'orders_screen.dart';

/// Body-only version pour HomeScreen (sans Scaffold)
class ClientDashboardBody extends StatelessWidget {
  const ClientDashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Consumer<DataProvider>(
      builder: (context, data, _) {
        final allOrders = data.orders;
        final draft = allOrders.where((o) => o.status == 0).length;
        final validated = allOrders.where((o) => o.status == 1).length;
        final inProgress = allOrders.where((o) => o.status == 2).length;
        final delivered = allOrders.where((o) => o.status == 3).length;
        final cancelled = allOrders.where((o) => o.status == -1).length;

        return Stack(
          children: [
            RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () async {
                if (auth.isAuthenticated) {
                  await data.loadCustomerOrders(auth.email!, auth.password!);
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ─── En-tête bienvenue ─────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: AppTheme.radiusLg,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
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
                            child: Center(
                              child: Text(
                                user?.initials ?? '?',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bonjour, ${user?.username ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${allOrders.length} commande${allOrders.length > 1 ? 's' : ''} au total',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Mes commandes par statut',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 12),

                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.5,
                      children: [
                        _StatCard(
                          title: 'Brouillon',
                          count: draft,
                          icon: Icons.edit_note_rounded,
                          color: AppTheme.statusPending,
                          onTap: () => _navigateToOrders(context, 0),
                        ),
                        _StatCard(
                          title: 'Validées',
                          count: validated,
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.statusValidated,
                          onTap: () => _navigateToOrders(context, 1),
                        ),
                        _StatCard(
                          title: 'En livraison',
                          count: inProgress,
                          icon: Icons.local_shipping_rounded,
                          color: AppTheme.statusInProgress,
                          onTap: () => _navigateToOrders(context, 2),
                        ),
                        _StatCard(
                          title: 'Livrées',
                          count: delivered,
                          icon: Icons.done_all_rounded,
                          color: AppTheme.statusDelivered,
                          onTap: () => _navigateToOrders(context, 3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _StatCard(
                      title: 'Annulées',
                      count: cancelled,
                      icon: Icons.cancel_outlined,
                      color: AppTheme.statusCancelled,
                      fullWidth: true,
                      onTap: () => _navigateToOrders(context, -1),
                    ),
                    const SizedBox(height: 24),

                    if (allOrders.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Dernières commandes',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                          Text(
                            '${allOrders.length} total',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...allOrders.take(5).map(
                          (order) => _RecentOrderTile(order: order)),
                    ],
                  ],
                ),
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
  }
}

/// Tableau de bord du Client (userType=4)
/// Affiche le nombre de commandes par statut
class ClientDashboardScreen extends StatelessWidget {
  const ClientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              if (auth.isAuthenticated) {
                context.read<DataProvider>().loadCustomerOrders(
                      auth.email!,
                      auth.password!,
                    );
              }
            },
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, data, _) {
          if (data.isLoadingOrders && data.orders.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          // Compter les commandes par statut
          final allOrders = data.orders;
          final draft = allOrders.where((o) => o.status == 0).length; // Brouillon / En attente
          final validated = allOrders.where((o) => o.status == 1).length; // En attente de validation → validée
          final inProgress = allOrders.where((o) => o.status == 2).length; // En cours de livraison
          final delivered = allOrders.where((o) => o.status == 3).length; // Livrée
          final cancelled = allOrders.where((o) => o.status == -1).length; // Annulée

          return RefreshIndicator(
            color: AppTheme.primaryColor,
            onRefresh: () async {
              if (auth.isAuthenticated) {
                await data.loadCustomerOrders(auth.email!, auth.password!);
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── En-tête bienvenue ─────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: AppTheme.radiusLg,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  user?.initials ?? '?',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bonjour, ${user?.username ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${allOrders.length} commande${allOrders.length > 1 ? 's' : ''} au total',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ─── Titre section ─────────────────────
                  Text(
                    'Mes commandes par statut',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ─── Grille de statistiques ─────────────
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _StatCard(
                        title: 'Brouillon',
                        count: draft,
                        icon: Icons.edit_note_rounded,
                        color: AppTheme.statusPending,
                        onTap: () => _navigateToOrders(context, 0),
                      ),
                      _StatCard(
                        title: 'Validées',
                        count: validated,
                        icon: Icons.check_circle_outline_rounded,
                        color: AppTheme.statusValidated,
                        onTap: () => _navigateToOrders(context, 1),
                      ),
                      _StatCard(
                        title: 'En livraison',
                        count: inProgress,
                        icon: Icons.local_shipping_rounded,
                        color: AppTheme.statusInProgress,
                        onTap: () => _navigateToOrders(context, 2),
                      ),
                      _StatCard(
                        title: 'Livrées',
                        count: delivered,
                        icon: Icons.done_all_rounded,
                        color: AppTheme.statusDelivered,
                        onTap: () => _navigateToOrders(context, 3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    title: 'Annulées',
                    count: cancelled,
                    icon: Icons.cancel_outlined,
                    color: AppTheme.statusCancelled,
                    fullWidth: true,
                    onTap: () => _navigateToOrders(context, -1),
                  ),
                  const SizedBox(height: 24),

                  // ─── Dernières commandes ────────────────
                  if (allOrders.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dernières commandes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Text(
                          '${allOrders.length} total',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...allOrders.take(5).map((order) => _RecentOrderTile(order: order)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool fullWidth;
  final VoidCallback? onTap;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    this.fullWidth = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppTheme.radiusLg,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppTheme.radiusLg,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppTheme.radiusLg,
          child: Stack(
            children: [
          // Background soft gradient
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppTheme.radiusLg,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      color.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          // Large faded icon in corner
          Positioned(
            right: -15,
            bottom: -15,
            child: Icon(
              icon,
              size: 80,
              color: color.withValues(alpha: 0.1),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 22),
                    ),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: color,
                        height: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
          ),
        ),
      );
  }
}

  void _navigateToOrders(BuildContext context, int status) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OrdersScreen(showScaffold: true, filterStatus: status),
      ),
    );
  }

class _RecentOrderTile extends StatelessWidget {
  final dynamic order;

  const _RecentOrderTile({required this.order});

  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    try {
      final date = DateTime.parse(isoString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return isoString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.getStatusColor(order.status);
    final statusLabel = AppTheme.getStatusLabel(order.status);
    final formattedDate = _formatDate(order.dateCreate);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppTheme.radiusMd,
        boxShadow: AppTheme.shadowSm,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: AppTheme.radiusSm,
            ),
            child: Icon(
              AppTheme.getStatusIcon(order.status),
              color: statusColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.number,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order.market?.label ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
                if (formattedDate.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    formattedDate,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: AppTheme.radiusSm,
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
