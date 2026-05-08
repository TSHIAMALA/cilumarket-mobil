import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/product_model.dart';
import '../models/currency_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../providers/order_provider.dart';

class AddProductToOrderScreen extends StatefulWidget {
  final String orderId;
  final String marketId;

  const AddProductToOrderScreen({
    super.key,
    required this.orderId,
    required this.marketId,
  });

  @override
  State<AddProductToOrderScreen> createState() => _AddProductToOrderScreenState();
}

class _AddProductToOrderScreenState extends State<AddProductToOrderScreen> {
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    final auth = context.read<AuthProvider>();

    if (auth.isAuthenticated) {
      context.read<DataProvider>().loadProductsByMarket(
            auth.email!,
            auth.password!,
            widget.marketId,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sélectionner un produit'),
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProv, _) {
          if (dataProv.isLoadingProducts) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          if (dataProv.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun produit disponible',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dataProv.products.length,
            itemBuilder: (context, index) {
              final product = dataProv.products[index];
              return _ProductItemCard(
                product: product,
                onAdd: () {
                  _showAddDialog(context, product, dataProv.currencies);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDialog(BuildContext context, ProductModel product, List<CurrencyModel> currencies) {
    int qty = 1;
    double custAmount = 0;
    CurrencyModel? selectedCurrency = currencies.isNotEmpty ? currencies.first : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Titre
                  Text(
                    product.label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (product.price != null)
                    Text(
                      'Prix unitaire: ${product.price!.toStringAsFixed(2)} ${product.currency?.acronym ?? ''}',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    ),
                  const SizedBox(height: 20),

                  // Quantité
                  const Text('Quantité', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _QtyButton(
                        icon: Icons.remove,
                        onTap: () {
                          if (qty > 1) setModalState(() => qty--);
                        },
                      ),
                      Container(
                        width: 60,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        child: Text(
                          '$qty',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                      ),
                      _QtyButton(
                        icon: Icons.add,
                        onTap: () => setModalState(() => qty++),
                      ),
                      const Spacer(),
                      if (product.price != null)
                        Text(
                          'Total: ${(product.price! * qty).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Montant client
                  const Text('Montant client (optionnel)', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '0.00',
                            border: OutlineInputBorder(borderRadius: AppTheme.radiusSm),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          onChanged: (val) {
                            custAmount = double.tryParse(val) ?? 0;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<int>(
                          initialValue: selectedCurrency?.id,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: AppTheme.radiusSm),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                          ),
                          items: currencies
                              .map((c) => DropdownMenuItem<int>(
                                    value: c.id,
                                    child: Text(c.acronym, style: const TextStyle(fontSize: 13)),
                                  ))
                              .toList(),
                          onChanged: (id) {
                            setModalState(() {
                              selectedCurrency = currencies.firstWhere((c) => c.id == id);
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Actions
                  Consumer<OrderProvider>(
                    builder: (context, orderProv, _) {
                      return SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: orderProv.isLoading
                              ? null
                              : () async {
                                  final auth = context.read<AuthProvider>();
                                  final success = await orderProv.addSingleProductToOrder(
                                    auth.email!,
                                    auth.password!,
                                    widget.orderId,
                                    product,
                                    qty,
                                    custAmount,
                                    selectedCurrency,
                                  );

                                  if (success && ctx.mounted) {
                                    Navigator.of(ctx).pop(); // Fermer le dialog
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${product.label} ajouté(e) avec succès'),
                                        backgroundColor: AppTheme.success,
                                      ),
                                    );
                                    Navigator.of(context).pop(true); // Retourner true à la page détail
                                  } else if (ctx.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(orderProv.errorMessage),
                                        backgroundColor: AppTheme.error,
                                      ),
                                    );
                                  }
                                },
                          icon: orderProv.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.add_shopping_cart_rounded),
                          label: Text(
                            orderProv.isLoading ? 'Ajout en cours...' : 'Ajouter à la commande',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMd),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ProductItemCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onAdd;

  const _ProductItemCard({
    required this.product,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppTheme.radiusMd,
        boxShadow: AppTheme.shadowSm,
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Icône
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: AppTheme.radiusSm,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: Colors.grey.shade500,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  if (product.price != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${product.price!.toStringAsFixed(2)} ${product.currency?.acronym ?? ''}/u',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ],
              ),
            ),

            // Action
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
                ),
                child: const Text(
                  'Ajouter',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
        ),
        child: Icon(icon, size: 20, color: AppTheme.primaryColor),
      ),
    );
  }
}
