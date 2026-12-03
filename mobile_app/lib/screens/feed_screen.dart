import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_state.dart';
import '../widgets/article_card.dart';
import 'reader_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;

    return Column(
      children: [
        if (state.isOffline)
          Container(
            width: double.infinity,
            color: Colors.amber.shade100,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              AppStrings.offlineBanner(lang),
              style: TextStyle(
                fontFamily: AppStrings.fontFamilyFor(lang),
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: state.refreshFeed,
            child: state.articles.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      Center(
                        child: Text(
                          AppStrings.emptyFeed(lang),
                          style: TextStyle(
                            fontFamily: AppStrings.fontFamilyFor(lang),
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    itemCount: state.articles.length,
                    itemBuilder: (context, index) {
                      final article = state.articles[index];
                      return ArticleCard(
                        article: article,
                        language: lang,
                        fontSize: state.fontSize,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(article: article),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
