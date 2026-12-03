import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/article.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  final String language;
  final double fontSize;
  final VoidCallback onTap;

  const ArticleCard({
    super.key,
    required this.article,
    required this.language,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fontFamily = AppStrings.fontFamilyFor(language);
    final lineHeight = AppStrings.lineHeightFor(language);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      article.sourceName,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  Text(
                    article.date,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                article.titleFor(language),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: fontSize + 2,
                  height: lineHeight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                article.summaryFor(language),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: fontSize - 2,
                  height: lineHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
