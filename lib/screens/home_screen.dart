import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../widgets/app_footer.dart';
import 'markets_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'client_dashboard_screen.dart';
import 'create_order_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      data.loadCustomerOrders(auth.email!, auth.password!);
    }
  }

  void _onMenuTap(int index) {
    setState(() => _currentIndex = index);
    Navigator.of(context).pop(); // Fermer le drawer
  }

  void _handleRefresh() {
    final auth = context.read<AuthProvider>();
    final data = context.read<DataProvider>();
    if (auth.isAuthenticated) {
      data.initializeData(auth.email!, auth.password!);
      data.loadCustomerOrders(auth.email!, auth.password!);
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
            // ─── En-tête du Drawer ──────────────────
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

            // ─── Items du menu ──────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isActive = _currentIndex == index;

                  return Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.primaryColor.withValues(alpha: 0.08)
                          : Colors.transparent,
                      borderRadius: AppTheme.radiusMd,
                    ),
                    child: ListTile(
                      leading: Icon(
                        isActive ? item.icon : item.iconOutlined,
                        color: isActive
                            ? AppTheme.primaryColor
                            : AppTheme.textSecondary,
                        size: 24,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w500,
                          color: isActive
                              ? AppTheme.primaryColor
                              : AppTheme.textPrimary,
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

            // ─── Déconnexion ────────────────────────
            const Divider(height: 1),
            Container(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.error,
                  size: 24,
                ),
                title: const Text(
                  'Se déconnecter',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.error,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: AppTheme.radiusMd,
                ),
                onTap: () async {
                  Navigator.of(context).pop();
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Déconnexion'),
                      content: const Text(
                          'Êtes-vous sûr de vouloir vous déconnecter ?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Annuler'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.error,
                          ),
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

            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: DrawerFooter(),
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 2 && (user?.userType == 4 || user?.userType == 3)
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
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _buildBody(),
        ),
      ),
    );
  }

  /// Retourne le contenu (body) de chaque écran SANS leur propre Scaffold
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const ClientDashboardBody();
      case 1:
        return const MarketsScreen(showScaffold: false);
      case 2:
        return const OrdersScreen(showScaffold: false);
      case 3:
        return const ProfileScreen(showScaffold: false);
      default:
        return const ClientDashboardBody();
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
