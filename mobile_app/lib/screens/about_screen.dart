import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../l10n/app_strings.dart';
import '../providers/app_state.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;
    final fontFamily = AppStrings.fontFamilyFor(lang);

    final Map<String, String> uniqueSources = {};
    for (final article in state.articles) {
      uniqueSources.putIfAbsent(article.sourceName, () => article.sourceUrl);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          AppStrings.editorialPolicyTitle(lang),
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.editorialPolicyBody(lang),
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            height: AppStrings.lineHeightFor(lang),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Corrections: ${AppConfig.correctionEmail}'),
        const Text('Address: ${AppConfig.publisherPostalAddress}'),
        const Divider(height: 28),
        Text(
          AppStrings.sourcesTitle(lang),
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (uniqueSources.isEmpty)
          const Text('Daily Dawn — https://www.dawn.com\nDaily Kawish — https://www.thekawish.com')
        else
          ...uniqueSources.entries.map(
            (entry) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(entry.key),
              subtitle: Text(entry.value),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => launchUrl(
                Uri.parse(entry.value),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
        const Divider(height: 28),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(
            AppStrings.privacyPolicy(lang),
            style: TextStyle(fontFamily: fontFamily),
          ),
          onTap: () => launchUrl(
            Uri.parse(AppConfig.privacyPolicyUrl),
            mode: LaunchMode.externalApplication,
          ),
        ),
      ],
    );
  }
}
