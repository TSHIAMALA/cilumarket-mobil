import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_footer.dart';
import 'orders_screen.dart';
import 'markets_screen.dart';
import 'profile_screen.dart';
import 'create_order_screen.dart';
import 'create_customer_screen.dart';
import 'customer_orders_screen.dart';

class PrescriptorHomeScreen extends StatefulWidget {
  const PrescriptorHomeScreen({super.key});

  @override
  State<PrescriptorHomeScreen> createState() => _PrescriptorHomeScreenState();
}

class _PrescriptorHomeScreenState extends State<PrescriptorHomeScreen> {
  int _currentIndex = 0;

  final List<_MenuItem> _menuItems = const [
    _MenuItem(
      icon: Icons.dashboard_rounded,
      iconOutlined: Icons.dashboard_outlined,
      label: 'Tableau de bord',
    ),
    _MenuItem(
      icon: Icons.people_rounded,
      iconOutlined: Icons.people_outline_rounded,
      label: 'Clients',
    ),
    _MenuItem(
      icon: Icons.storefront_rounded,
      iconOutlined: Icons.storefront_outlined,
      label: 'Marchés',
    ),
    _MenuItem(
      icon: Icons.receipt_long_rounded,
      iconOutlined: Icons.receipt_long_outlined,
      label: 'Commandes',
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
      data.loadDestinations(auth.email!, auth.password!);
      data.loadPrescriptorOrders(auth.email!, auth.password!);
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
        data.loadPrescriptorOrders(auth.email!, auth.password!);
      } else if (_currentIndex == 2) {
        data.loadMarkets(auth.email!, auth.password!);
      } else if (_currentIndex == 3) {
        data.loadPrescriptorOrders(auth.email!, auth.password!);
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
                  final primary = AppTheme.primaryColor;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive ? primary.withValues(alpha: 0.08) : Colors.transparent,
                      borderRadius: AppTheme.radiusMd,
                    ),
                    child: ListTile(
                      leading: Icon(
                        isActive ? item.icon : item.iconOutlined,
                        color: isActive ? primary : AppTheme.textSecondary,
                        size: 24,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                          color: isActive ? primary : AppTheme.textPrimary,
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
      // FAB global au besoin ? Seules les commandes ont le FAB normallement. 
      // On l'ajoute que si _currentIndex == 3
      floatingActionButton: _currentIndex == 3 && (user?.userType == 4 || user?.userType == 3)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final data = context.read<DataProvider>();
                if (data.destinations.isEmpty && auth.isAuthenticated) {
                  await data.loadDestinations(auth.email!, auth.password!);
                }
                if (context.mounted) {
                  final result = await Navigator.of(context).push(
                    SlideUpRoute(page: const CreateOrderScreen()),
                  );
                  if (result == true || result == null) {
                    _handleRefresh();
                  }
                }
              },
              backgroundColor: AppTheme.accentColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nouvelle commande', style: TextStyle(fontWeight: FontWeight.w600)),
            )
          : null,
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
        return const PrescriptorDashboardScreen(showScaffold: false);
      case 1:
        return const PrescriptorClientsScreen(showScaffold: false);
      case 2:
        return const MarketsScreen(showScaffold: false);
      case 3:
        return const OrdersScreen(showScaffold: false);
      case 4:
        return const ProfileScreen(showScaffold: false);
      default:
        return const PrescriptorDashboardScreen(showScaffold: false);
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

// ─── Dashboard Prescripteur ─────────────────────────────────

class PrescriptorDashboardScreen extends StatefulWidget {
  final bool showScaffold;
  const PrescriptorDashboardScreen({super.key, this.showScaffold = true});

  @override
  State<PrescriptorDashboardScreen> createState() => _PrescriptorDashboardScreenState();
}

class _PrescriptorDashboardScreenState extends State<PrescriptorDashboardScreen> {
  List<dynamic> _customers = [];
  bool _isLoadingCustomers = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCustomers();
    });
  }

  Future<void> _loadCustomers() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;

    setState(() => _isLoadingCustomers = true);

    final apiService = ApiService();
    final response = await apiService.getPrescriptorCustomers(
      auth.email!, auth.password!,
    );
    apiService.dispose();

    if (mounted) {
      setState(() {
        _isLoadingCustomers = false;
        if (response.isSuccess && response.data != null) {
          _customers = response.data as List;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    final bodyContent = Consumer<DataProvider>(
        builder: (context, data, _) {
          final orders = data.orders;

          // Compter les produits commandés par les clients
          final Map<String, int> productQuantities = {};
          for (final order in orders) {
            if (order.products != null) {
              for (final p in order.products!) {
                productQuantities[p.productLabel] =
                    (productQuantities[p.productLabel] ?? 0) + p.quantity;
              }
            }
          }

          return RefreshIndicator(
            color: AppTheme.primaryColor,
            onRefresh: () async {
              _loadCustomers();
              if (auth.isAuthenticated) {
                await data.loadPrescriptorOrders(auth.email!, auth.password!);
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
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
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
                                'Prescripteur',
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

                  // ─── Stats principales ─────────────────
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
                      _StatCard(
                        title: 'Mes clients',
                        count: _isLoadingCustomers ? -1 : _customers.length,
                        icon: Icons.people_rounded,
                        color: AppTheme.primaryColor,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const PrescriptorClientsScreen(showScaffold: true),
                            ),
                          );
                        },
                      ),
                      _StatCard(
                        title: 'Commandes',
                        count: orders.length,
                        icon: Icons.receipt_long_rounded,
                        color: AppTheme.statusValidated,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const OrdersScreen(showScaffold: true),
                            ),
                          );
                        },
                      ),
                      _StatCard(
                        title: 'Livrées',
                        count: orders.where((o) => o.status == 3).length,
                        icon: Icons.done_all_rounded,
                        color: AppTheme.statusDelivered,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const OrdersScreen(showScaffold: true, filterStatus: 3),
                            ),
                          );
                        },
                      ),
                      _StatCard(
                        title: 'En cours',
                        count: orders.where((o) => o.status == 2 || o.status == 1).length,
                        icon: Icons.pending_actions_rounded,
                        color: AppTheme.statusPending,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              // Redirecting to orders screen broadly
                              builder: (context) => const OrdersScreen(showScaffold: true),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ─── Produits commandés par clients ────
                  Text(
                    'Quantité par produit commandé',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (productQuantities.isEmpty)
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
                            'Aucune donnée produit disponible',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),

                  if (productQuantities.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: AppTheme.radiusMd,
                        boxShadow: AppTheme.shadowSm,
                      ),
                      child: Column(
                        children: productQuantities.entries.map((entry) {
                          final maxQty = productQuantities.values
                              .reduce((a, b) => a > b ? a : b);
                          final progress = maxQty > 0 ? entry.value / maxQty : 0.0;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.key,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(context).textTheme.bodyLarge?.color,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${entry.value}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 6,
                                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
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
          );
        },
      );

    return widget.showScaffold
        ? Scaffold(
            appBar: AppBar(
              title: const Text('Tableau de bord'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () {
                    _loadCustomers();
                    if (auth.isAuthenticated) {
                      context.read<DataProvider>().loadPrescriptorOrders(
                            auth.email!, auth.password!);
                    }
                  },
                ),
              ],
            ),
            body: bodyContent,
          )
        : Column(
            children: [
              Expanded(child: bodyContent),
            ],
          );
  }
}

// ─── Ã‰cran Clients du Prescripteur ──────────────────────────

class PrescriptorClientsScreen extends StatefulWidget {
  final bool showScaffold;
  const PrescriptorClientsScreen({super.key, this.showScaffold = true});

  @override
  State<PrescriptorClientsScreen> createState() => _PrescriptorClientsScreenState();
}

class _PrescriptorClientsScreenState extends State<PrescriptorClientsScreen> {
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;

    setState(() {
      _isLoading = true;
      _error = '';
    });

    final apiService = ApiService();
    final response = await apiService.getPrescriptorCustomers(
      auth.email!, auth.password!,
    );
    apiService.dispose();

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.isSuccess && response.data != null) {
          _customers = (response.data as List)
              .map((c) => Map<String, dynamic>.from(c))
              .toList();
        } else {
          _error = response.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(_error, style: TextStyle(color: Colors.grey.shade600)),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _loadCustomers,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : _customers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun client',
                            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ajoutez votre premier client',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final result = await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CreateCustomerScreen(),
                                ),
                              );
                              if (result == true) _loadCustomers();
                            },
                            icon: const Icon(Icons.person_add_rounded),
                            label: const Text('Ajouter un client'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppTheme.radiusMd,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppTheme.primaryColor,
                      onRefresh: _loadCustomers,
                      child: Column(
                        children: [
                          // En-tête compteur
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: AppTheme.radiusMd,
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
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.people_rounded, color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${_customers.length} client${_customers.length > 1 ? 's' : ''}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Liste des clients
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              itemCount: _customers.length,
                              itemBuilder: (context, index) {
                                final customer = _customers[index];
                                final name = customer['username']?.toString() ?? '';
                                final phone = customer['telephone']?.toString() ?? '';
                                final id = customer['id'];

                                // Initiales
                                String initials = '?';
                                final parts = name.trim().split(' ');
                                if (parts.length >= 2) {
                                  initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
                                } else if (name.isNotEmpty) {
                                  initials = name[0].toUpperCase();
                                }

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: AppTheme.radiusMd,
                                    boxShadow: AppTheme.shadowSm,
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: AppTheme.radiusMd,
                                    child: InkWell(
                                      borderRadius: AppTheme.radiusMd,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          SlideRightRoute(
                                            page: CustomerOrdersScreen(
                                              customerId: id,
                                              customerName: name,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Row(
                                          children: [
                                            // Avatar
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  initials,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppTheme.primaryColor,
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
                                                    name,
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w600,
                                                      color: Theme.of(context).textTheme.bodyLarge?.color,
                                                    ),
                                                  ),
                                                  if (phone.isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      children: [
                                                        Icon(Icons.phone_outlined,
                                                            size: 14, color: Colors.grey.shade500),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          phone,
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Colors.grey.shade600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            // Bouton commander
                                            InkWell(
                                              onTap: () {
                                                _orderForClient(context, id, name);
                                              },
                                              borderRadius: AppTheme.radiusSm,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.accentColor.withValues(alpha: 0.1),
                                                  borderRadius: AppTheme.radiusSm,
                                                ),
                                                child: const Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.shopping_cart_outlined,
                                                        size: 14, color: AppTheme.accentColor),
                                                    SizedBox(width: 4),
                                                    Text(
                                                      'Commander',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w600,
                                                        color: AppTheme.accentColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
    return widget.showScaffold
        ? Scaffold(
            appBar: AppBar(
              title: const Text('Mes Clients'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _loadCustomers,
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateCustomerScreen(),
                  ),
                );
                if (result == true) _loadCustomers();
              },
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Nouveau client', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            body: bodyContent,
          )
        : Stack(
            children: [
              Column(
                children: [
                  Expanded(child: bodyContent),
                ],
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: FloatingActionButton.extended(
                  heroTag: 'fab_clients',
                  onPressed: () async {
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CreateCustomerScreen(),
                      ),
                    );
                    if (result == true) _loadCustomers();
                  },
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.person_add_rounded),
                  label: const Text('Nouveau client', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          );
  }

  void _orderForClient(BuildContext context, dynamic clientId, String clientName) async {
    // Charger les destinations si nécessaire
    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();
    if (data.destinations.isEmpty && auth.isAuthenticated) {
      await data.loadDestinations(auth.email!, auth.password!);
    }
    if (context.mounted) {
      Navigator.of(context).push(
        SlideUpRoute(
          page: CreateOrderScreen(
            prescriptorCustomerId: int.tryParse(clientId.toString()),
            prescriptorCustomerName: clientName,
          ),
        ),
      );
    }
  }
}

// ─── StatCard réutilisable ──────────────────────────────────

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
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
                    count < 0
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: color,
                            ),
                          )
                        : Text(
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

