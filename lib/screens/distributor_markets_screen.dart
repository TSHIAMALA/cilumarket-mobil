import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'distributor_market_orders_screen.dart';

/// Onglet Marchés du distributeur
class DistributorMarketsScreen extends StatelessWidget {
  final bool showScaffold;
  const DistributorMarketsScreen({super.key, this.showScaffold = true});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final bodyContent = Consumer<DataProvider>(
        builder: (context, data, _) {



          return Stack(
            children: [
              RefreshIndicator(
                color: AppTheme.primaryColor,
            onRefresh: () async {
              if (auth.isAuthenticated) {
                await context.read<DataProvider>().initializeData(
                      auth.email!,
                      auth.password!,
                    );
              }
            },
            child: Builder(
              builder: (context) {
                if (data.markets.isEmpty && (!data.isLoadingInitData && !data.isLoadingMarketCounts)) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.7,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.storefront_outlined,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun marché affecté',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Contactez l\'administrateur',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            onPressed: () {
                              if (auth.isAuthenticated) {
                                context.read<DataProvider>().initializeData(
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
                    ),
                  );
                }

                final activeMarkets = data.markets.where((m) => (data.marketOrderCounts[m.id] ?? 0) > 0).toList();
                
                if (activeMarkets.isEmpty && (!data.isLoadingInitData && !data.isLoadingMarketCounts)) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune commande active',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Vos marchés n\'ont pas de commande pour le moment',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: activeMarkets.length,
                  itemBuilder: (context, index) {
                    final market = activeMarkets[index];
                    final count = data.marketOrderCounts[market.id] ?? 0;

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
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DistributorMarketOrdersScreen(
                              marketId: market.id,
                              marketLabel: market.label,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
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
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: count > 0
                                    ? AppTheme.accentColor.withValues(alpha: 0.1)
                                    : Colors.grey.shade100,
                                borderRadius: AppTheme.radiusSm,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: count > 0 ? AppTheme.accentColor : Colors.grey.shade500,
                                    ),
                                  ),
                                  Text(
                                    'cmd',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: count > 0 ? AppTheme.accentColor : Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
        if (data.isLoadingInitData || data.isLoadingMarketCounts)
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
              title: const Text('Mes Marchés'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () {
                    if (auth.isAuthenticated) {
                      context.read<DataProvider>().initializeData(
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
