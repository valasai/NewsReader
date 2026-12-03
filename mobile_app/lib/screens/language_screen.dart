import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_state.dart';
import 'home_screen.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  Future<void> _selectAndOpen(
    BuildContext context,
    AppState state,
    String lang,
  ) async {
    await state.setLanguage(lang);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.appTitle(lang)),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.chooseLanguage(lang),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 28),
              _LanguageButton(
                label: 'سنڌي (Sindhi)',
                fontFamily: 'MBBhittai',
                onTap: () => _selectAndOpen(context, state, 'sd'),
              ),
              const SizedBox(height: 16),
              _LanguageButton(
                label: 'اردو (Urdu)',
                fontFamily: 'JameelNoori',
                onTap: () => _selectAndOpen(context, state, 'ur'),
              ),
              const SizedBox(height: 16),
              _LanguageButton(
                label: 'English',
                fontFamily: null,
                onTap: () => _selectAndOpen(context, state, 'en'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String label;
  final String? fontFamily;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.label,
    required this.fontFamily,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
