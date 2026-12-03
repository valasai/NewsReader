import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_state.dart';
import '../widgets/article_card.dart';
import 'reader_screen.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;

    if (state.bookmarks.isEmpty) {
      return Center(
        child: Text(
          AppStrings.emptyBookmarks(lang),
          style: TextStyle(
            fontFamily: AppStrings.fontFamilyFor(lang),
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: state.bookmarks.length,
      itemBuilder: (context, index) {
        final article = state.bookmarks[index];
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
    );
  }
}
