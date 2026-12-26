// Renders the app's screens against the mock server and saves them as PNGs:
//   flutter test test_screenshots --update-goldens
// Output: test_screenshots/shots/*.png
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField, TextFormField;
import 'package:shura_app_v1/app/shura_app.dart';
import 'package:shura_app_v1/features/shell/me_sheet.dart';
import 'package:shura_mock_server/shura_mock_server.dart';

import '../test/support/harness.dart';

Future<void> shot(WidgetTester t, String name) async {
  await expectLater(find.byType(ShuraApp), matchesGoldenFile('shots/$name.png'));
}

Finder vis(String text) => find.text(text).hitTestable();

Future<void> tapText(WidgetTester t, String text, {int ms = 1500}) async {
  final f = vis(text);
  expect(f, findsWidgets, reason: 'visible "$text"');
  await t.tap(f.first);
  await settle(t, ms);
}

Future<void> back(WidgetTester t) async {
  final nav = t.state<NavigatorState>(find.byType(Navigator).last);
  nav.pop();
  await settle(t, 1100);
}

Future<void> signIn(WidgetTester t, {bool shotLogin = false, String prefix = ''}) async {
  await t.pumpWidget(const ShuraApp(showSplash: false));
  await settle(t, 1800);
  if (shotLogin) await shot(t, '${prefix}01_login');
  await t.enterText(find.byType(TextFormField).at(0), demoEmail);
  await t.enterText(find.byType(TextFormField).at(1), demoPassword);
  await t.testTextInput.receiveAction(TextInputAction.done);
  await settle(t, 2400);
}

Future<void> finish(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadFonts);

  testWidgets('arabic light tour', (t) async {
    phone(t);
    await bootApp(lang: 'ar');
    await signIn(t, shotLogin: true);
    await shot(t, '02_dashboard_new');

    await tapText(t, 'إشارات');
    await shot(t, '03_dashboard_mentions');
    await tapText(t, 'مفتوحة');
    await shot(t, '04_dashboard_open');

    await tapText(t, 'جديدة');
    await t.tap(find.textContaining('الوضع الليلي').hitTestable().first);
    await settle(t, 1800);
    await shot(t, '05_replies');
    await back(t);

    await tapText(t, 'الملفات');
    await shot(t, '06_files_root');
    await tapText(t, 'خطة 2027');
    await shot(t, '07_folder');
    await tapText(t, 'رؤية المنتج لعام 2027', ms: 2200);
    await shot(t, '08_page_viewer');
    await t.drag(find.byType(CustomScrollView).hitTestable().first, const Offset(0, -900));
    await settle(t, 1200);
    await shot(t, '09_page_viewer_scrolled');

    await tapText(t, 'نقاشات الصفحة', ms: 2000);
    await shot(t, '10_page_discussions');
    await back(t);
    await back(t);
    await back(t);

    await t.enterText(find.byType(TextField).hitTestable().first, 'خطة');
    await settle(t, 1800);
    await shot(t, '11_search');
    await t.enterText(find.byType(TextField).hitTestable().first, '');
    await settle(t, 800);

    await tapText(t, 'النشاط');
    await shot(t, '12_activity');

    await tapText(t, 'المحفوظات');
    await shot(t, '13_saved_bookmarks');
    await tapText(t, 'الأخيرة');
    await shot(t, '14_saved_recent');
    await tapText(t, 'ميزانية الربع الأول.xlsx', ms: 2000);
    await shot(t, '15_file_page');
    await back(t);

    await t.tap(find.byType(MeButton).hitTestable().first);
    await settle(t, 1400);
    await shot(t, '16_me_sheet');
    await tapText(t, 'إعدادات الحساب', ms: 1800);
    await shot(t, '17_profile');
    await finish(t);
  });

  testWidgets('page info sheet', (t) async {
    phone(t);
    await bootApp(lang: 'ar');
    await signIn(t);
    await tapText(t, 'المحفوظات');
    await tapText(t, 'رؤية المنتج لعام 2027', ms: 2200);
    await t.tap(find.byTooltip('المزيد').hitTestable().first);
    await settle(t, 1200);
    await shot(t, '18_page_actions');
    await tapText(t, 'معلومات الصفحة', ms: 1800);
    await shot(t, '19_page_info');
    await finish(t);
  });

  testWidgets('dark mode', (t) async {
    phone(t);
    await bootApp(lang: 'ar', theme: 'dark');
    await signIn(t, shotLogin: true, prefix: 'dark_');
    await shot(t, 'dark_02_dashboard');
    await tapText(t, 'المحفوظات');
    await tapText(t, 'أهداف الربع الأول', ms: 400);
    await settle(t, 2000);
    await shot(t, 'dark_03_page_viewer');
    await finish(t);
  });

  testWidgets('english tour', (t) async {
    phone(t);
    await bootApp(lang: 'en');
    await signIn(t, shotLogin: true, prefix: 'en_');
    await t.tap(find.byType(MeButton).hitTestable().first);
    await settle(t, 1400);
    await tapText(t, 'Shura Product Team', ms: 2600);
    await shot(t, 'en_02_dashboard');
    await tapText(t, 'Files');
    await tapText(t, 'Roadmap');
    await tapText(t, '2027 Roadmap', ms: 2200);
    await shot(t, 'en_03_page_viewer');
    await tapText(t, 'Page Discussions', ms: 1800);
    await t.tap(find.textContaining('offline reading').hitTestable().first);
    await settle(t, 1800);
    await shot(t, 'en_04_replies');
    await finish(t);
  });
}
