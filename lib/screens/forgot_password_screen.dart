import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../services/api_service.dart';
import '../utils/country_data.dart';
import '../widgets/app_footer.dart';
import '../widgets/country_picker_dialog.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final ApiService _apiService = ApiService();
  String _selectedMode = 'Mail';
  bool _isLoading = false;
  
  CountryData _selectedCountry = const CountryData(
    name: 'Congo, République Démocratique du Congo',
    code: '243',
    flag: '🇨🇩',
  );

  @override
  void dispose() {
    _emailController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final String contact;
    final String verificationMode;

    if (_selectedMode == 'SMS') {
      contact = '+${_selectedCountry.code}${_emailController.text.trim()}';
      verificationMode = 'sms';
    } else {
      contact = _emailController.text.trim();
      verificationMode = 'mail';
    }

    final response = await _apiService.forgotPassword(
      contact: contact,
      verificationMode: verificationMode,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.isSuccess) {
      final data = response.data;
      final userId = data is Map ? (data['id'] ?? '').toString() : '';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

      Navigator.of(context).pushNamed('/otp', arguments: {
        'userId': userId,
        'verificationMode': verificationMode,
        'email': contact,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: size.height,
          child: Column(
            children: [
              // ─── En-tête ──────────────────────────────
              Container(
                 height: size.height * 0.38,
                 width: double.infinity,
                 decoration: const BoxDecoration(
                   gradient: AppTheme.primaryGradient,
                   borderRadius: BorderRadius.only(
                     bottomLeft: Radius.circular(40),
                     bottomRight: Radius.circular(40),
                   ),
                 ),
                 child: SafeArea(
                   child: Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       ClipRRect(
                         borderRadius: BorderRadius.circular(20),
                         child: Image.asset(
                           'assets/images/app_icon.png',
                           width: 90,
                           height: 90,
                           fit: BoxFit.cover,
                         ),
                       ),
                       const SizedBox(height: 16),
                       const Text(
                         'Récupération',
                         style: TextStyle(
                           fontSize: 28,
                           fontWeight: FontWeight.w700,
                           color: Colors.white,
                           letterSpacing: 1.2,
                         ),
                       ),
                       const SizedBox(height: 6),
                       Text(
                         'Réinitialisez votre mot de passe',
                         style: TextStyle(
                           fontSize: 14,
                           color: Colors.white.withValues(alpha: 0.8),
                         ),
                       ),
                     ],
                   ),
                 ),
              ),

              // ─── Formulaire ───────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Entrez le mail ou le numéro de téléphone pour y recevoir le code de réinitialisation.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Mode d'envoi (gardé optionnel mais harmonisé)
                        DropdownButtonFormField<String>(
                          value: _selectedMode,
                          decoration: const InputDecoration(
                            labelText: "Mode d'envoi du code",
                            prefixIcon: Icon(Icons.send_rounded),
                          ),
                          items: ['Mail', 'SMS'].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedMode = newValue;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Saisie E-mail ou Téléphone
                        TextFormField(
                          controller: _emailController,
                          keyboardType: _selectedMode == 'SMS' 
                              ? TextInputType.phone 
                              : TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          inputFormatters: _selectedMode == 'SMS'
                              ? [FilteringTextInputFormatter.digitsOnly]
                              : [],
                          decoration: InputDecoration(
                            labelText: _selectedMode == 'SMS' 
                                ? 'Numéro de téléphone' 
                                : 'Adresse e-mail',
                            hintText: _selectedMode == 'SMS' 
                                ? 'Entrer le numéro...' 
                                : 'votre@email.com',
                            prefixIcon: _selectedMode == 'SMS' 
                                ? InkWell(
                                    onTap: () {
                                      CountryPickerDialog.show(
                                        context,
                                        initialCountry: _selectedCountry,
                                        onCountrySelected: (country) {
                                          setState(() {
                                            _selectedCountry = country;
                                          });
                                        },
                                      );
                                    },
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      bottomLeft: Radius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const SizedBox(width: 12),
                                        Text(
                                          '${_selectedCountry.flag} +${_selectedCountry.code}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 20),
                                        const SizedBox(width: 4),
                                        Container(width: 1, height: 20, color: Colors.grey.shade400),
                                        const SizedBox(width: 12),
                                      ],
                                    ),
                                  )
                                : const Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return _selectedMode == 'SMS'
                                  ? 'Veuillez entrer votre numéro de téléphone'
                                  : 'Veuillez entrer votre adresse e-mail';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),

                        // Boutons
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleSend,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppTheme.radiusMd,
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'ENVOYER',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primaryColor,
                              side: const BorderSide(color: AppTheme.primaryColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppTheme.radiusMd,
                              ),
                            ),
                            child: const Text(
                              'RETOUR À LA CONNEXION',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const AppFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
