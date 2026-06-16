import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ufc_app/app/theme/app_theme.dart';
import 'package:ufc_app/data/models/content_models.dart';
import 'package:ufc_app/widgets/ufc_widgets.dart';

void main() {
  testWidgets('story card renders UFC article content', (tester) async {
    final article = NewsArticle(
      slug: 'doorstep-of-greatness',
      title: 'Doorstep Of Greatness',
      subtitle: 'Carlos Ulberg feature',
      category: 'Athletes',
      publishedAt: DateTime(2026, 4, 10),
      summary: 'A sample summary used for widget testing.',
      sourceUrl: 'https://www.ufc.com/news/sample',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: UfcTheme.light(AppAccent.red),
        home: Scaffold(
          body: StoryCard(
            article: article,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('DOORSTEP OF GREATNESS'), findsOneWidget);
    expect(find.textContaining('sample summary'), findsOneWidget);
  });
}
