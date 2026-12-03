import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader_app/main.dart';
import 'package:news_reader_app/models/article.dart';
import 'package:news_reader_app/providers/app_state.dart';

void main() {
  testWidgets('Feed renders cached fixture in RTL', (WidgetTester tester) async {
    const sample = Article(
      id: 'a1b2c3d4e5f6',
      date: '2026-12-03',
      sourceName: 'Daily Dawn',
      sourceUrl: 'https://www.dawn.com',
      category: 'National',
      titleUr: 'ملکی معیشت میں بہتری کے نئے آثار',
      summaryUr: 'وفاقی حکومت نے نئے معاشی منصوبوں کا اعلان کیا ہے۔ ماہرین کے مطابق اس سے روزگار کے مواقع بڑھیں گے۔',
      bodyUr: 'حکومت نے آج ایک اہم اجلاس میں معاشی اصلاحات کی منظوری دی ہے۔',
      titleSd: 'ملڪي معيشت ۾ بهتري جا نوان آثار',
      summarySd: 'وفاقي حڪومت نون معاشي منصوبن جو اعلان ڪيو آهي. ماهرن موجب ان سان روزگار جا موقعا وڌندا.',
      bodySd: 'حڪومت اڄ هڪ اهم اجلاس ۾ معاشي سڌارن جي منظوري ڏني آهي.',
    );

    final state = AppState(initialArticles: [sample], initialLanguage: 'ur');
    await tester.pumpWidget(NewsReaderApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('ملکی معیشت میں بہتری کے نئے آثار'), findsOneWidget);
    expect(find.text('Daily Dawn'), findsOneWidget);

    final dir = tester.widget<Directionality>(find.byType(Directionality).first);
    expect(dir.textDirection, TextDirection.rtl);
  });
}
