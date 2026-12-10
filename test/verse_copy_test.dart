import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/quran/domain/quran_models.dart';
import 'package:alokpath/features/quran/domain/verse_share.dart';
import 'package:alokpath/features/quran/presentation/reader_screen.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/daily_ayah_strings.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('কপির লেখা: আরবি, অনুবাদ, তারপর সূত্র', () {
    const Verse v = Verse(key: '2:255', arabic: 'আরবি', translation: 'অনুবাদ');
    final String text = formatVerseForCopy(verse: v, chapterName: 'আল-বাকারা');
    expect(text, startsWith('আরবি\n\nঅনুবাদ\n\n— '));
    expect(text, contains('${AppStrings.surah} আল-বাকারা, ${AppStrings.ayah} ২৫৫'));
    expect(text, contains('(২:২৫৫)'));
  });

  testWidgets('রিডারে আয়াতের "কপি" চাপলে ক্লিপবোর্ডে যায় ও বার্তা আসে',
      (WidgetTester tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppServices services = makeServices();
    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) =>
            AppScope(services: services, child: child!),
        home: const ReaderScreen(
          chapter: Chapter(number: 1, nameBn: 'আল-ফাতিহা', versesCount: 7),
        ),
      ),
    );
    await settle(tester);

    expect(find.byTooltip(DailyAyahStrings.copy), findsNWidgets(7));
    await tester.tap(find.byTooltip(DailyAyahStrings.copy).first);
    await settle(tester);

    expect(copied, isNotNull);
    expect(copied!.contains('নমুনা অনুবাদ'), isTrue);
    expect(copied!.contains('আল-ফাতিহা'), isTrue);
    expect(find.text(DailyAyahStrings.copied), findsOneWidget);
  });
}