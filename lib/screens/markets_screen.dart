import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/market_model.dart';
import 'market_products_screen.dart';
import 'create_order_screen.dart';

class MarketsScreen extends StatelessWidget {
  final bool showScaffold;
  const MarketsScreen({super.key, this.showScaffold = true});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final bodyContent = Consumer<DataProvider>(
      builder: (context, data, _) {


          if (data.markets.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun marché disponible',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () {
                      if (auth.isAuthenticated) {
                        context.read<DataProvider>().loadMarkets(
                              auth.email!,
                              auth.password!,
                            );
                      }
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Rafraîchir'),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              RefreshIndicator(
                color: AppTheme.primaryColor,
            onRefresh: () async {
              if (auth.isAuthenticated) {
                await context.read<DataProvider>().loadMarkets(
                      auth.email!,
                      auth.password!,
                    );
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: data.markets.length,
              itemBuilder: (context, index) {
                return _MarketCard(market: data.markets[index]);
              },
            ),
          ),
          if (data.isLoadingInitData || data.isLoadingMarkets)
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

    return showScaffold
        ? Scaffold(
            appBar: AppBar(
              title: const Text('Marchés'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () {
                    if (auth.isAuthenticated) {
                      context.read<DataProvider>().loadMarkets(
                            auth.email!,
                            auth.password!,
                          );
                    }
                  },
                ),
              ],
            ),
            body: bodyContent,
          )
        : bodyContent;
  }
}

class _MarketCard extends StatelessWidget {
  final MarketModel market;

  const _MarketCard({required this.market});

  @override
  Widget build(BuildContext context) {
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
          onTap: () {
            Navigator.of(context).push(
              SlideRightRoute(page: MarketProductsScreen(market: market)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icône du marché
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: AppTheme.radiusMd,
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // Infos du marché
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        market.label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              market.pcodeLabel,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (market.pcodeCategoryLabel != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: AppTheme.radiusSm,
                          ),
                          child: Text(
                            market.pcodeCategoryLabel!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      // Bouton commander
                      SizedBox(
                        height: 30,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            // Charger les destinations si nécessaire
                            final auth = context.read<AuthProvider>();
                            final data = context.read<DataProvider>();
                            if (data.destinations.isEmpty && auth.isAuthenticated) {
                              await data.loadDestinations(auth.email!, auth.password!);
                            }
                            if (context.mounted) {
                              Navigator.of(context).push(
                                SlideUpRoute(
                                  page: CreateOrderScreen(preselectedMarket: market),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.shopping_cart_outlined, size: 14),
                          label: const Text('Commander', style: TextStyle(fontSize: 11)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.accentColor,
                            side: const BorderSide(color: AppTheme.accentColor),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Nombre de commandes (si disponible)
                if (market.orderedsNumber != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withValues(alpha: 0.1),
                      borderRadius: AppTheme.radiusSm,
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${market.orderedsNumber}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.accentColor,
                          ),
                        ),
                        const Text(
                          'cmd',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
