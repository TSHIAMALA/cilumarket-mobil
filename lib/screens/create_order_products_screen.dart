import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/page_transitions.dart';
import '../models/product_model.dart';
import '../models/currency_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../providers/order_provider.dart';
import 'order_summary_screen.dart';

class CreateOrderProductsScreen extends StatefulWidget {
  const CreateOrderProductsScreen({super.key});

  @override
  State<CreateOrderProductsScreen> createState() => _CreateOrderProductsScreenState();
}

class _CreateOrderProductsScreenState extends State<CreateOrderProductsScreen> {
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    final auth = context.read<AuthProvider>();
    final orderProv = context.read<OrderProvider>();

    if (auth.isAuthenticated && orderProv.selectedMarket != null) {
      context.read<DataProvider>().loadProductsByMarket(
            auth.email!,
            auth.password!,
            orderProv.selectedMarket!.id.toString(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter des produits'),
      ),
      body: Consumer2<DataProvider, OrderProvider>(
        builder: (context, dataProv, orderProv, _) {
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

          return Column(
            children: [
              // ─── Indicateur étape 2 ───────────────
              _StepBar(),
              
              // ─── Liste produits ───────────────────
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dataProv.products.length,
                  itemBuilder: (context, index) {
                    final product = dataProv.products[index];
                    final cartItem = orderProv.cartItems
                        .where((item) => item.product.id == product.id)
                        .toList();
                    final isInCart = cartItem.isNotEmpty;
                    final qty = isInCart ? cartItem.first.quantity : 0;

                    return _ProductOrderCard(
                      product: product,
                      isInCart: isInCart,
                      quantity: qty,
                      currencies: dataProv.currencies,
                      onAdd: () {
                        _showAddDialog(context, product, dataProv.currencies, orderProv);
                      },
                      onIncrement: () {
                        orderProv.updateCartItemQuantity(product.id, qty + 1);
                      },
                      onDecrement: () {
                        orderProv.updateCartItemQuantity(product.id, qty - 1);
                      },
                      onRemove: () {
                        orderProv.removeFromCart(product.id);
                      },
                    );
                  },
                ),
              ),

              // ─── Barre du panier ──────────────────
              if (orderProv.hasItems) _CartBar(orderProv: orderProv),
            ],
          );
        },
      ),
    );
  }

  void _showAddDialog(
    BuildContext context,
    ProductModel product,
    List<CurrencyModel> currencies,
    OrderProvider orderProv,
  ) {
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

                  // Montant client (optionnel)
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

                  // Bouton ajouter
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        orderProv.addToCart(
                          product,
                          qty: qty,
                          customerAmt: custAmount,
                          currency: selectedCurrency,
                        );
                        Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                      label: Text(
                        'Ajouter au panier ($qty)',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMd),
                      ),
                    ),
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

// ─── Composants ─────────────────────────────────────────

class _StepBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.primaryColor.withValues(alpha: 0.05),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.success),
            child: const Icon(Icons.check, size: 16, color: Colors.white),
          ),
          Expanded(child: Container(height: 2, color: AppTheme.success)),
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.primaryColor),
            child: const Center(
              child: Text('2', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
          Expanded(child: Container(height: 2, color: Colors.grey.shade300)),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade300),
            child: Center(
              child: Text('3', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey.shade600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductOrderCard extends StatelessWidget {
  final ProductModel product;
  final bool isInCart;
  final int quantity;
  final List<CurrencyModel> currencies;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _ProductOrderCard({
    required this.product,
    required this.isInCart,
    required this.quantity,
    required this.currencies,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppTheme.radiusMd,
        boxShadow: AppTheme.shadowSm,
        border: Border.all(
          color: isInCart ? AppTheme.primaryColor.withValues(alpha: 0.3) : Theme.of(context).dividerColor.withValues(alpha: 0.1),
          width: isInCart ? 1.5 : 1,
        ),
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
                color: isInCart
                    ? AppTheme.primaryColor.withValues(alpha: 0.1)
                    : Colors.grey.shade100,
                borderRadius: AppTheme.radiusSm,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: isInCart ? AppTheme.primaryColor : Colors.grey.shade500,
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

            // Actions
            if (isInCart)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QtyButton(icon: Icons.remove, onTap: onDecrement, small: true),
                  Container(
                    width: 36,
                    alignment: Alignment.center,
                    child: Text(
                      '$quantity',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  _QtyButton(icon: Icons.add, onTap: onIncrement, small: true),
                ],
              )
            else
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
  final bool small;

  const _QtyButton({required this.icon, required this.onTap, this.small = false});

  @override
  Widget build(BuildContext context) {
    final size = small ? 30.0 : 38.0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
        ),
        child: Icon(icon, size: small ? 16 : 20, color: AppTheme.primaryColor),
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  final OrderProvider orderProv;

  const _CartBar({required this.orderProv});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Info panier
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: AppTheme.radiusSm,
              ),
              child: Text(
                '${orderProv.cartItemCount} article${orderProv.cartItemCount > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Total: ${orderProv.cartTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),

            // Bouton continuer
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  SlideRightRoute(page: const OrderSummaryScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusSm),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Confirmer', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
