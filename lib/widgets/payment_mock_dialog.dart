import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../services/api_service.dart';

/// Dialogue de paiement Makuta (Consumer to Business — Mobile Money)
///
/// Affiché en bas de l'écran lorsqu'un utilisateur souhaite payer une commande.
/// Orchestre l'appel au backend Symfony qui gère OAuth2, signature RSA et CTOB.
///
/// Usage :
/// ```dart
/// PaymentDialog.show(
///   context,
///   amount:    commande.totalAmount,
///   currency:  'USD',
///   orderedId: commande.id,
///   login:     auth.login,
///   password:  auth.password,
///   onSuccess: () => Navigator.pop(context),
/// );
/// ```
class PaymentDialog extends StatefulWidget {
  final double   amount;
  final String   currency;
  final int      orderedId;
  final String   login;
  final String   password;
  final VoidCallback? onSuccess;

  const PaymentDialog({
    super.key,
    required this.amount,
    required this.currency,
    required this.orderedId,
    required this.login,
    required this.password,
    this.onSuccess,
  });

  /// Affiche le dialogue de paiement en bottom sheet.
  static void show(
    BuildContext context, {
    required double   amount,
    required String   currency,
    required int      orderedId,
    required String   login,
    required String   password,
    VoidCallback?     onSuccess,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaymentDialog(
        amount:    amount,
        currency:  currency,
        orderedId: orderedId,
        login:     login,
        password:  password,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  // ─── État du formulaire ────────────────────────────────────────────────────
  String _selectedOperator = 'mpesa';
  bool   _isLoading        = false;
  String _statusMessage    = '';
  bool   _isSuccess        = false;

  final TextEditingController _phoneController = TextEditingController();
  final ApiService            _apiService      = ApiService();

  // Opérateurs Mobile Money disponibles
  final List<Map<String, String>> _operators = [
    {'id': 'mpesa',    'name': 'M-Pesa',    'logo': 'assets/images/logo_mpesa.png'},
    {'id': 'airtel',   'name': 'Airtel',    'logo': 'assets/images/logo_airtel.png'},
    {'id': 'orange',   'name': 'Orange',    'logo': 'assets/images/logo_orange.png'},
    {'id': 'africell', 'name': 'Afrimoney', 'logo': 'assets/images/logo_afrimoney.png'},
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  // ─── Validation et envoi ───────────────────────────────────────────────────
  Future<void> _handlePayment() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      _showError('Veuillez entrer votre numéro de téléphone.');
      return;
    }

    // Formater le numéro : s'assurer qu'il commence par +243
    final formattedPhone = _formatPhone(phone);
    if (formattedPhone == null) {
      _showError('Numéro invalide. Format attendu : 08XXXXXXXX ou +24308XXXXXXXX');
      return;
    }

    setState(() {
      _isLoading     = true;
      _statusMessage = 'Connexion à Makuta…';
      _isSuccess     = false;
    });

    try {
      final response = await _apiService.initiateMakutaPayment(
        login:     widget.login,
        password:  widget.password,
        orderedId: widget.orderedId,
        amount:    widget.amount,
        currency:  widget.currency,
        phone:     formattedPhone,
        operator:  _selectedOperator,
      );

      if (!mounted) return;

      if (response.isSuccess) {
        setState(() {
          _isLoading     = false;
          _isSuccess     = true;
          _statusMessage = response.message;
        });

        // Succès : ferme après 2 secondes et notifie l'écran parent
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.of(context).pop();
          widget.onSuccess?.call();
        });
      } else {
        setState(() {
          _isLoading     = false;
          _statusMessage = response.message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading     = false;
        _statusMessage = 'Erreur inattendue : ${e.toString()}';
      });
    }
  }

  /// Normalise le numéro de téléphone au format +243XXXXXXXXX
  String? _formatPhone(String phone) {
    // Supprimer espaces et tirets
    phone = phone.replaceAll(RegExp(r'[\s\-]'), '');

    if (phone.startsWith('+243') && phone.length == 13) return phone;
    if (phone.startsWith('0') && phone.length == 10) {
      return '+243${phone.substring(1)}';
    }
    if (phone.startsWith('243') && phone.length == 12) {
      return '+$phone';
    }
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
    ));
  }

  // ─── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft:  Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Barre de drag ────────────────────────────────────────────
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── En-tête ──────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Paiement Mobile Money',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // ── Montant ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.12),
                    AppTheme.primaryColor.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total à payer',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Text(
                    '${widget.amount.toStringAsFixed(2)} ${widget.currency}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Sélection opérateur ──────────────────────────────────────
            const Text(
              'Opérateur Mobile Money',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _operators.map((op) => _buildOperatorLogo(op)).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // ── Numéro de téléphone ──────────────────────────────────────
            const Text(
              'Numéro de téléphone Mobile Money',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              enabled: !_isLoading && !_isSuccess,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s\-]'))],
              decoration: InputDecoration(
                hintText: 'Ex: 0812345678',
                prefixIcon: const Icon(Icons.phone_android),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Formats acceptés : 08XXXXXXXX · +24308XXXXXXXX',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 20),

            // ── Message de statut ────────────────────────────────────────
            if (_statusMessage.isNotEmpty)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isSuccess
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isSuccess
                        ? Colors.green.shade200
                        : Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isSuccess ? Icons.check_circle_outline : Icons.info_outline,
                      color: _isSuccess ? Colors.green.shade700 : Colors.orange.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage,
                        style: TextStyle(
                          fontSize: 13,
                          color: _isSuccess
                              ? Colors.green.shade800
                              : Colors.orange.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_statusMessage.isNotEmpty) const SizedBox(height: 16),

            // ── Bouton Payer ─────────────────────────────────────────────
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: (_isLoading || _isSuccess) ? null : _handlePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSuccess
                      ? Colors.green.shade600
                      : AppTheme.primaryColor,
                  disabledBackgroundColor: _isSuccess
                      ? Colors.green.shade400
                      : AppTheme.primaryColor.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _statusMessage.isNotEmpty ? _statusMessage : 'Traitement…',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isSuccess ? Icons.check : Icons.lock_outline,
                            color: Colors.white, size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _isSuccess ? 'Paiement initié !' : 'Payer maintenant',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Sécurité ─────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.security, size: 14, color: Colors.grey.shade400),
                const SizedBox(width: 6),
                Text(
                  'Paiement sécurisé par Makuta · Cryptage RSA',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Widget logo opérateur ──────────────────────────────────────────────────
  Widget _buildOperatorLogo(Map<String, String> op) {
    final isSelected = _selectedOperator == op['id'];
    return GestureDetector(
      onTap: _isLoading ? null : () => setState(() => _selectedOperator = op['id']!),
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? AppTheme.primaryColor.withOpacity(0.35)
                        : Colors.grey.withOpacity(0.15),
                    blurRadius: isSelected ? 10 : 4,
                    spreadRadius: isSelected ? 2 : 1,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: ClipOval(
                child: Image.asset(
                  op['logo']!,
                  width: 46, height: 46, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.account_balance_wallet,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              op['name']!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppTheme.primaryColor : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// ALIAS — Conserve la compatibilité avec l'ancien nom PaymentMockDialog
// Les écrans qui utilisaient PaymentMockDialog.show(...) continuent de fonctionner.
// =============================================================================
class PaymentMockDialog extends PaymentDialog {
  const PaymentMockDialog({
    super.key,
    required super.amount,
    required super.currency,
    super.orderedId = 0,
    super.login = '',
    super.password = '',
    super.onSuccess,
  });

  /// Compatibilité avec l'ancien appel — sans orderedId/login/password.
  /// À migrer vers PaymentDialog.show() avec les paramètres complets.
  static void show(
    BuildContext context, {
    required double amount,
    required String currency,
    int             orderedId = 0,
    String          login     = '',
    String          password  = '',
    VoidCallback?   onSuccess,
  }) {
    PaymentDialog.show(
      context,
      amount:    amount,
      currency:  currency,
      orderedId: orderedId,
      login:     login,
      password:  password,
      onSuccess: onSuccess,
    );
  }
}
