import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';
import '../providers/app_state.dart';

class ReaderScreen extends StatelessWidget {
  final Article article;

  const ReaderScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;
    final fontFamily = AppStrings.fontFamilyFor(lang);
    final lineHeight = AppStrings.lineHeightFor(lang);
    final bookmarked = state.isBookmarked(article.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(article.sourceName),
        actions: [
          IconButton(
            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => state.toggleBookmark(article),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              final text =
                  '${article.titleFor(lang)}\n\n${article.summaryFor(lang)}\n\n${article.sourceUrl}';
              Share.share(text);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(label: Text(article.sourceName)),
                Text(article.date),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${AppStrings.fontSizeLabel(lang)}: ',
                  style: TextStyle(fontFamily: fontFamily, fontSize: 14),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(AppStrings.sizeSmall(lang)),
                  selected: state.fontSize == 16.0,
                  onSelected: (_) => state.setFontSize(16.0),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text(AppStrings.sizeMedium(lang)),
                  selected: state.fontSize == 19.0,
                  onSelected: (_) => state.setFontSize(19.0),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text(AppStrings.sizeLarge(lang)),
                  selected: state.fontSize == 22.0,
                  onSelected: (_) => state.setFontSize(22.0),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              article.titleFor(lang),
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: state.fontSize + 4,
                height: lineHeight,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              article.bodyFor(lang),
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: state.fontSize,
                height: lineHeight,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text(
                  AppStrings.openOriginal(lang),
                  style: TextStyle(fontFamily: fontFamily, fontSize: 16),
                ),
                onPressed: () async {
                  final uri = Uri.parse(article.sourceUrl);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
