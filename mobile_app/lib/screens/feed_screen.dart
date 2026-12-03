import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_state.dart';
import '../widgets/article_card.dart';
import 'reader_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String _selectedCategory = 'All';

  static String _categoryLabel(String cat, String lang) {
    const urMap = {
      'All': 'سب',
      'World': 'دنیا',
      'Politics': 'سیاست',
      'Economy': 'معیشت',
      'Tech': 'ٹیکنالوجی',
      'Cricket': 'کرکٹ',
      'Climate': 'ماحولیات',
      'Health': 'صحت',
      'Culture': 'ثقافت',
    };
    const sdMap = {
      'All': 'سڀ',
      'World': 'دنيا',
      'Politics': 'سياست',
      'Economy': 'معيشت',
      'Tech': 'ٽيڪنالاجي',
      'Cricket': 'ڪرڪيٽ',
      'Climate': 'موسميات',
      'Health': 'صحت',
      'Culture': 'ثقافت',
    };
    if (lang == 'ur') return urMap[cat] ?? cat;
    if (lang == 'sd') return sdMap[cat] ?? cat;
    return cat;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.language;
    final categories = <String>{
      'All',
      ...state.articles.map((a) => a.category).where((c) => c.isNotEmpty),
    }.toList();
    final filtered = _selectedCategory == 'All'
        ? state.articles
        : state.articles
            .where((a) => a.category == _selectedCategory)
            .toList();

    return Column(
      children: [
        if (categories.length > 1)
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(
                    _categoryLabel(cat, lang),
                    style: TextStyle(fontFamily: AppStrings.fontFamilyFor(lang)),
                  ),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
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
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final article = filtered[index];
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
