import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../widgets/app_footer.dart';
import 'distributor_markets_screen.dart';
import 'distributor_deliveries_screen.dart';
import 'profile_screen.dart';

class DistributorHomeScreen extends StatefulWidget {
  const DistributorHomeScreen({super.key});

  @override
  State<DistributorHomeScreen> createState() => _DistributorHomeScreenState();
}

class _DistributorHomeScreenState extends State<DistributorHomeScreen> {
  int _currentIndex = 0;

  final List<_MenuItem> _menuItems = const [
    _MenuItem(
      icon: Icons.dashboard_rounded,
      iconOutlined: Icons.dashboard_outlined,
      label: 'Tableau de bord',
    ),
    _MenuItem(
      icon: Icons.storefront_rounded,
      iconOutlined: Icons.storefront_outlined,
      label: 'Marchés',
    ),
    _MenuItem(
      icon: Icons.local_shipping_rounded,
      iconOutlined: Icons.local_shipping_outlined,
      label: 'Livraisons',
    ),
    _MenuItem(
      icon: Icons.person_rounded,
      iconOutlined: Icons.person_outline_rounded,
      label: 'Profil',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();

    if (auth.isAuthenticated) {
      data.initializeData(auth.email!, auth.password!);
      data.loadDistributorNotDelivered(auth.email!, auth.password!);
      data.loadDistributorDelivered(auth.email!, auth.password!);
    }
  }

  void _onMenuTap(int index) {
    setState(() => _currentIndex = index);
    Navigator.of(context).pop();
  }

  void _handleRefresh() {
    final auth = context.read<AuthProvider>();
    if (auth.isAuthenticated) {
      final data = context.read<DataProvider>();
      if (_currentIndex == 0) {
        data.initializeData(auth.email!, auth.password!);
        data.loadDistributorNotDelivered(auth.email!, auth.password!);
        data.loadDistributorDelivered(auth.email!, auth.password!);
      } else if (_currentIndex == 1) {
        data.initializeData(auth.email!, auth.password!);
      } else if (_currentIndex == 2) {
        data.loadDistributorNotDelivered(auth.email!, auth.password!);
        data.loadDistributorDelivered(auth.email!, auth.password!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(_menuItems[_currentIndex].label),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _handleRefresh,
          ),
        ],
      ),
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 24,
                bottom: 24,
                left: 20,
                right: 20,
              ),
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        user?.initials ?? '?',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.username ?? 'Utilisateur',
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
                    user?.mail ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isActive = _currentIndex == index;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.primaryColor.withValues(alpha: 0.08)
                          : Colors.transparent,
                      borderRadius: AppTheme.radiusMd,
                    ),
                    child: ListTile(
                      leading: Icon(
                        isActive ? item.icon : item.iconOutlined,
                        color: isActive ? AppTheme.primaryColor : AppTheme.textSecondary,
                        size: 24,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                          color: isActive ? AppTheme.primaryColor : AppTheme.textPrimary,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppTheme.radiusMd,
                      ),
                      onTap: () => _onMenuTap(index),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Container(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 24),
                title: const Text('Se déconnecter', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.error)),
                shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMd),
                onTap: () async {
                  Navigator.of(context).pop();
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Déconnexion'),
                      content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
                        ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                          child: const Text('Déconnexion'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await context.read<AuthProvider>().logout();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/login');
                    }
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: const DrawerFooter(),
            ),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const DistributorDashboardBody();
      case 1:
        return const DistributorMarketsScreen(showScaffold: false);
      case 2:
        return const DistributorDeliveriesScreen(showScaffold: false);
      case 3:
        return const ProfileScreen(showScaffold: false);
      default:
        return const DistributorDashboardBody();
    }
  }
}

class _MenuItem {
  final IconData icon;
  final IconData iconOutlined;
  final String label;

  const _MenuItem({
    required this.icon,
    required this.iconOutlined,
    required this.label,
  });
}

class DistributorDashboardBody extends StatelessWidget {
  const DistributorDashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Consumer<DataProvider>(
      builder: (context, data, _) {
        final notDelivered = data.distributorNotDelivered;
        final delivered = data.distributorDelivered;
        final totalTaken = notDelivered.length + delivered.length;

        // Compter les produits livrés par produit
        final Map<String, int> deliveredByProduct = {};
        for (final order in delivered) {
          if (order.products != null) {
            for (final p in order.products!) {
              deliveredByProduct[p.productLabel] =
                  (deliveredByProduct[p.productLabel] ?? 0) + p.quantity;
            }
          }
        }

        // Compter les commandes réservées dans les marchés (orderedsNumber)
        int totalAvailable = 0;
        for (final m in data.markets) {
          totalAvailable += m.orderedsNumber ?? 0;
        }

        return Stack(
          children: [
            RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () async {
                if (auth.isAuthenticated) {
                  await Future.wait([
                    data.initializeData(auth.email!, auth.password!),
                    data.loadDistributorNotDelivered(auth.email!, auth.password!),
                    data.loadDistributorDelivered(auth.email!, auth.password!),
                  ]);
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
                              'Distributeur • ${data.markets.length} marché${data.markets.length > 1 ? 's' : ''}',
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

                // ─── Statistiques principales ──────────
                Text(
                  'Vue d\'ensemble',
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
                    _DashCard(
                      title: 'Disponibles',
                      count: totalAvailable,
                      icon: Icons.assignment_outlined,
                      color: AppTheme.primaryColor,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const DistributorMarketsScreen(showScaffold: true),
                          ),
                        );
                      },
                    ),
                    _DashCard(
                      title: 'Prises en charge',
                      count: totalTaken,
                      icon: Icons.local_shipping_outlined,
                      color: AppTheme.statusInProgress,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const DistributorDeliveriesScreen(showScaffold: true, initialIndex: 0),
                          ),
                        );
                      },
                    ),
                    _DashCard(
                      title: 'Livrées',
                      count: delivered.length,
                      icon: Icons.done_all_rounded,
                      color: AppTheme.statusDelivered,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const DistributorDeliveriesScreen(showScaffold: true, initialIndex: 1),
                          ),
                        );
                      },
                    ),
                    _DashCard(
                      title: 'En cours',
                      count: notDelivered.length,
                      icon: Icons.pending_actions_rounded,
                      color: AppTheme.warning,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const DistributorDeliveriesScreen(showScaffold: true, initialIndex: 0),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ─── Produits livrés ───────────────────
                Text(
                  'Articles livrés',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 12),

                if (deliveredByProduct.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: AppTheme.radiusMd,
                      boxShadow: AppTheme.shadowSm,
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'Aucun article livré pour le moment',
                          style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),

                if (deliveredByProduct.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: AppTheme.radiusMd,
                      boxShadow: AppTheme.shadowSm,
                    ),
                    child: Column(
                      children: deliveredByProduct.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppTheme.statusDelivered.withValues(alpha: 0.1),
                                        borderRadius: AppTheme.radiusSm,
                                      ),
                                      child: const Icon(Icons.check_circle_outline, size: 16, color: AppTheme.statusDelivered),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        entry.key,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(context).textTheme.bodyLarge?.color,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: AppTheme.radiusSm,
                                ),
                                child: Text(
                                  'x ${entry.value}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (data.isLoadingInitData || data.isLoadingDistributorOrders)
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

/// Tableau de bord distributeur
class DistributorDashboardScreen extends StatelessWidget {
  const DistributorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              final auth = context.read<AuthProvider>();
              if (auth.isAuthenticated) {
                final data = context.read<DataProvider>();
                data.initializeData(auth.email!, auth.password!);
                data.loadDistributorNotDelivered(auth.email!, auth.password!);
                data.loadDistributorDelivered(auth.email!, auth.password!);
              }
            },
          ),
        ],
      ),
      body: const DistributorDashboardBody(),
    );
  }
}

class _DashCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _DashCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
