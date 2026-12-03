import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader_app/models/article.dart';
import 'package:news_reader_app/widgets/article_card.dart';

void main() {
  test('Required font files exist in assets/fonts/', () {
    const fonts = {
      'assets/fonts/JameelNooriNastaleeq-Regular.ttf':
          'https://urdufonts.net/fonts/jameel-noori-nastaleeq-regular',
      'assets/fonts/MBBhittai-Regular.ttf':
          'https://bhurgri.com/bhurgri/amar/wp-content/download/fonts/MBBhittai.zip',
    };

    for (final entry in fonts.entries) {
      final file = File(entry.key);
      expect(
        file.existsSync(),
        isTrue,
        reason:
            'Missing required font file: ${entry.key}. Download it from ${entry.value}',
      );
    }
  });

  testWidgets('Urdu and Sindhi cards render at Large size (22) without overflow',
      (WidgetTester tester) async {
    const sample = Article(
      id: 'a1b2c3d4e5f6',
      date: '2026-12-03',
      sourceName: 'Daily Dawn',
      sourceUrl: 'https://www.dawn.com',
      category: 'National',
      titleUr: 'ملکی معیشت میں بہتری کے نئے آثار اور برآمدات میں اضافے کا امکان',
      summaryUr: 'وفاقی حکومت نے نئے معاشی منصوبوں کا اعلان کیا ہے۔ ماہرین کے مطابق اس سے روزگار کے مواقع بڑھیں گے۔',
      bodyUr: 'تفصیل',
      titleSd: 'ملڪي معيشت ۾ بهتري جا نوان آثار ۽ برآمدات ۾ اضافي جو امڪان',
      summarySd: 'وفاقي حڪومت نون معاشي منصوبن جو اعلان ڪيو آهي. ماهرن موجب ان سان روزگار جا موقعا وڌندا.',
      bodySd: 'تفصيل',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  ArticleCard(
                    article: sample,
                    language: 'ur',
                    fontSize: 22.0,
                    onTap: () {},
                  ),
                  ArticleCard(
                    article: sample,
                    language: 'sd',
                    fontSize: 22.0,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
