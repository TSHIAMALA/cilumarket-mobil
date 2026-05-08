import 'package:flutter/material.dart';
import '../utils/country_data.dart';
import '../config/app_theme.dart';

class CountryPickerDialog extends StatefulWidget {
  final CountryData initialCountry;
  final ValueChanged<CountryData> onCountrySelected;

  const CountryPickerDialog({
    super.key,
    required this.initialCountry,
    required this.onCountrySelected,
  });

  /// Helper to show this as a bottom sheet
  static Future<void> show(
    BuildContext context, {
    required CountryData initialCountry,
    required ValueChanged<CountryData> onCountrySelected,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CountryPickerDialog(
        initialCountry: initialCountry,
        onCountrySelected: onCountrySelected,
      ),
    );
  }

  @override
  State<CountryPickerDialog> createState() => _CountryPickerDialogState();
}

class _CountryPickerDialogState extends State<CountryPickerDialog> {
  late CountryData _selectedCountry;
  List<CountryData> _filteredCountries = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCountry = widget.initialCountry;
    _filteredCountries = List.from(countryList);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredCountries = List.from(countryList);
      });
      return;
    }
    
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredCountries = countryList.where((c) {
        return c.name.toLowerCase().contains(lowerQuery) ||
            c.code.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Determine bottom padding for safe area / keyboard
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // ─── Header ──────────────────────────────────────────
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Center(
              child: Text(
                'Sélectionner votre pays',
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  color: Color(0xFF6B6B6B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // ─── Search Bar ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterCountries,
              decoration: InputDecoration(
                hintText: 'Rechercher du pays',
                hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF757575)),
                filled: true,
                fillColor: const Color(0xFFF8F9FA),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppTheme.radiusMd,
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppTheme.radiusMd,
                  borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.only(bottom: bottomInset + 16),
              children: [
                // ─── Pays Sélectionné ────────────────────────────
                if (_searchController.text.isEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Pays sélectionné',
                      style: TextStyle(
                        color: Color(0xFF757575),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  _buildCountryItem(_selectedCountry, isSelected: true),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(color: Color(0xFFEEEEEE)),
                  ),
                ],

                // ─── Liste des pays ──────────────────────────────
                if (_searchController.text.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Liste des pays',
                      style: TextStyle(
                        color: Color(0xFF757575),
                        fontSize: 14,
                      ),
                    ),
                  ),
                
                ..._filteredCountries.map((country) {
                  return _buildCountryItem(country, isSelected: false);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryItem(CountryData country, {required bool isSelected}) {
    // To match the design: horizontal padding, flag, country name taking space, and (+code) flush right.
    return InkWell(
      onTap: () {
        widget.onCountrySelected(country);
        Navigator.of(context).pop();
      },
      child: Container(
        color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(
              country.flag,
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                country.name,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF424242),
                ),
              ),
            ),
            Text(
              '(+${country.code})',
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF757575),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
