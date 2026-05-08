import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../providers/data_provider.dart';
import '../providers/order_provider.dart';
import '../models/market_model.dart';
import '../models/destination_model.dart';
import 'create_order_products_screen.dart';

class CreateOrderScreen extends StatefulWidget {
  final MarketModel? preselectedMarket;
  final int? prescriptorCustomerId;
  final String? prescriptorCustomerName;

  const CreateOrderScreen({
    super.key,
    this.preselectedMarket,
    this.prescriptorCustomerId,
    this.prescriptorCustomerName,
  });

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Réinitialiser le provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderProv = context.read<OrderProvider>();
      orderProv.reset();
      if (widget.preselectedMarket != null) {
        orderProv.selectMarket(widget.preselectedMarket!);
      }
      if (widget.prescriptorCustomerId != null) {
        orderProv.setPrescriptorCustomerId(widget.prescriptorCustomerId);
      }
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Commande'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            _confirmExit(context);
          },
        ),
      ),
      body: Consumer2<OrderProvider, DataProvider>(
        builder: (context, orderProv, dataProv, _) {
          return Column(
            children: [
              // ─── Indicateur d'étapes ──────────────
              _StepIndicator(currentStep: 0, totalSteps: 3),
              const SizedBox(height: 8),

              // ─── Contenu ──────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Client prescripteur ────────
                      if (widget.prescriptorCustomerName != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.08),
                            borderRadius: AppTheme.radiusMd,
                            border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.person_rounded, color: AppTheme.primaryColor, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Commande pour : ${widget.prescriptorCustomerName}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // ── Section Marché ────────────
                      _SectionTitle(
                        icon: Icons.storefront_rounded,
                        title: 'Marché',
                      ),
                      const SizedBox(height: 8),
                      _MarketSelector(
                        markets: dataProv.markets,
                        selected: orderProv.selectedMarket,
                        onSelect: (market) {
                          orderProv.selectMarket(market);
                        },
                      ),
                      const SizedBox(height: 24),

                      // ── Section Destination ──────
                      _SectionTitle(
                        icon: Icons.location_on_rounded,
                        title: 'Destination',
                      ),
                      const SizedBox(height: 8),
                      _DestinationSelector(
                        destinations: dataProv.destinations,
                        selected: orderProv.selectedDestination,
                        onSelect: (dest) {
                          orderProv.selectDestination(dest);
                        },
                      ),
                      const SizedBox(height: 24),

                      // ── Section Livraison ────────
                      _SectionTitle(
                        icon: Icons.local_shipping_rounded,
                        title: 'Options de livraison',
                      ),
                      const SizedBox(height: 8),
                      _DeliveryOptions(
                        isDeliver: orderProv.isDeliver,
                        dateDelivery: orderProv.dateDelivery,
                        onDeliverChanged: (val) => orderProv.setIsDeliver(val),
                        onDateSelected: (date) => orderProv.setDateDelivery(date),
                      ),
                      const SizedBox(height: 24),

                      // ── Section Commentaire ──────
                      _SectionTitle(
                        icon: Icons.comment_rounded,
                        title: 'Commentaire (optionnel)',
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _commentController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Notes ou instructions pour la commande...',
                          border: OutlineInputBorder(
                            borderRadius: AppTheme.radiusMd,
                          ),
                        ),
                        onChanged: (val) => orderProv.setComment(val),
                      ),

                      // Message d'erreur
                      if (orderProv.errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.error.withValues(alpha: 0.1),
                            borderRadius: AppTheme.radiusMd,
                            border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: AppTheme.error, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  orderProv.errorMessage,
                                  style: const TextStyle(fontSize: 13, color: AppTheme.error),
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

              // ─── Bouton Suivant ───────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _canProceed(orderProv) ? () => _goToProducts(context) : null,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text(
                      'Sélectionner les produits',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMd),
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _canProceed(OrderProvider prov) {
    return prov.selectedMarket != null &&
        prov.selectedDestination != null &&
        (!prov.isDeliver || prov.dateDelivery != null);
  }

  void _goToProducts(BuildContext context) {
    Navigator.of(context).push(
      SlideRightRoute(page: const CreateOrderProductsScreen()),
    );
  }

  void _confirmExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abandonner la commande ?'),
        content: const Text('Toutes les sélections seront perdues.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Continuer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Abandonner'),
          ),
        ],
      ),
    );
  }
}

// ─── Composants réutilisables ────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _StepIndicator({required this.currentStep, required this.totalSteps});

  @override
  Widget build(BuildContext context) {
    final labels = ['Informations', 'Produits', 'Confirmation'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppTheme.primaryColor.withValues(alpha: 0.05),
      child: Row(
        children: List.generate(totalSteps, (i) {
          final isActive = i == currentStep;
          final isDone = i < currentStep;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone
                        ? AppTheme.success
                        : isActive
                            ? AppTheme.primaryColor
                            : Colors.grey.shade300,
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isActive ? Colors.white : Colors.grey.shade600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive ? AppTheme.primaryColor : Colors.grey.shade500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (i < totalSteps - 1) ...[
                  const SizedBox(width: 4),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: isDone ? AppTheme.success : Colors.grey.shade300,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}

class _MarketSelector extends StatelessWidget {
  final List<MarketModel> markets;
  final MarketModel? selected;
  final ValueChanged<MarketModel> onSelect;

  const _MarketSelector({
    required this.markets,
    this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: selected != null ? AppTheme.primaryColor : Colors.grey.shade300,
          width: selected != null ? 2 : 1,
        ),
        borderRadius: AppTheme.radiusMd,
      ),
      child: DropdownButtonFormField<int>(
        initialValue: selected?.id,
        isExpanded: true,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: InputBorder.none,
          hintText: 'Sélectionner un marché',
        ),
        items: markets
            .map((m) => DropdownMenuItem<int>(
                  value: m.id,
                  child: Text(
                    m.label,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ))
            .toList(),
        onChanged: (id) {
          final market = markets.firstWhere((m) => m.id == id);
          onSelect(market);
        },
      ),
    );
  }
}

class _DestinationSelector extends StatelessWidget {
  final List<DestinationModel> destinations;
  final DestinationModel? selected;
  final ValueChanged<DestinationModel> onSelect;

  const _DestinationSelector({
    required this.destinations,
    this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: selected != null ? AppTheme.primaryColor : Colors.grey.shade300,
          width: selected != null ? 2 : 1,
        ),
        borderRadius: AppTheme.radiusMd,
      ),
      child: DropdownButtonFormField<int>(
        initialValue: selected?.id,
        isExpanded: true,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: InputBorder.none,
          hintText: 'Sélectionner une destination',
        ),
        items: destinations
            .map((d) => DropdownMenuItem<int>(
                  value: d.id,
                  child: Text(
                    d.label,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ))
            .toList(),
        onChanged: (id) {
          final dest = destinations.firstWhere((d) => d.id == id);
          onSelect(dest);
        },
      ),
    );
  }
}

class _DeliveryOptions extends StatelessWidget {
  final bool isDeliver;
  final DateTime? dateDelivery;
  final ValueChanged<bool> onDeliverChanged;
  final ValueChanged<DateTime> onDateSelected;

  const _DeliveryOptions({
    required this.isDeliver,
    this.dateDelivery,
    required this.onDeliverChanged,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: AppTheme.radiusMd,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.local_shipping_outlined, size: 20, color: AppTheme.primaryColor),
                  SizedBox(width: 8),
                  Text(
                    'Livraison à domicile',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              Switch(
                value: isDeliver,
                onChanged: onDeliverChanged,
                activeThumbColor: AppTheme.primaryColor,
              ),
            ],
          ),
          if (isDeliver) ...[
            const Divider(),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: dateDelivery ?? DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  onDateSelected(date);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppTheme.radiusSm,
                  border: Border.all(
                    color: dateDelivery != null ? AppTheme.primaryColor : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppTheme.primaryColor),
                    const SizedBox(width: 10),
                    Text(
                      dateDelivery != null
                          ? DateFormat('dd/MM/yyyy').format(dateDelivery!)
                          : 'Choisir la date de livraison',
                      style: TextStyle(
                        fontSize: 14,
                        color: dateDelivery != null ? AppTheme.textPrimary : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
