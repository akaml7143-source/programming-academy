import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:programming_academy/main.dart';

void main() {
  Future<void> scrollTo(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      find.text(label),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTools(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('الأدوات'));
    await tester.pumpAndSettle();
  }

  testWidgets('Academy home screen opens', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const AcademyApp());
    await tester.pumpAndSettle();

    expect(find.text('أكاديمية البرمجة'), findsOneWidget);
  });

  testWidgets('Visual library opens from the home screen', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const AcademyApp());
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('المكتبة الصورية'));
    await tester.pumpAndSettle();

    expect(find.text('المكتبة الصورية'), findsOneWidget);
    await tester.tap(find.text('المكتبة الصورية').first);
    await tester.pumpAndSettle();

    expect(find.text('افهم البرمجة بعينك'), findsOneWidget);
    expect(find.text('اختر المجال'), findsOneWidget);
  });

  testWidgets('Code studio opens with editor and phone preview', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('المختبر'));
    await tester.pumpAndSettle();

    expect(find.text('استوديو صناعة التطبيقات'), findsOneWidget);
    expect(find.text('معاينة الهاتف'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      '<h1>My live preview</h1><p>It updates as I type.</p>',
    );
    await tester.pump();

    expect(find.text('My live preview'), findsOneWidget);
    expect(find.text('It updates as I type.'), findsOneWidget);
  });

  testWidgets('Notes can be created, edited, and persisted', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await openTools(tester);

    await scrollTo(tester, '9. دفتر الملاحظات');
    await tester.tap(find.text('9. دفتر الملاحظات'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'مراجعة المتغيرات');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('مراجعة المتغيرات'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('academy_toolbox_notes'), contains('مراجعة المتغيرات'));

    await scrollTo(tester, 'مراجعة المتغيرات');
    await tester.tap(find.text('مراجعة المتغيرات'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'مراجعة المتغيرات والدوال');
    await tester.tap(find.text('حفظ التعديل'));
    await tester.pumpAndSettle();

    expect(find.text('مراجعة المتغيرات والدوال'), findsOneWidget);
  });

  testWidgets('Training projects can be saved, reopened, and edited', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await openTools(tester);

    await scrollTo(tester, '4. ورشة صناعة التطبيقات');
    await tester.tap(find.text('4. ورشة صناعة التطبيقات'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'مشروع الاختبار');
    await tester.enterText(find.byType(TextField).at(1), '<h1>النسخة الأولى</h1>');
    await tester.tap(find.text('حفظ المشروع'));
    await tester.pumpAndSettle();

    await scrollTo(tester, 'مشروع الاختبار');
    expect(find.text('مشروع الاختبار'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getStringList('academy_toolbox_projects')!.first,
      contains('مشروع الاختبار'),
    );

    await tester.tap(find.text('مشروع الاختبار'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '<h1>النسخة الثانية</h1>');
    await tester.tap(find.text('حفظ المشروع'));
    await tester.pumpAndSettle();

    expect(
      (await SharedPreferences.getInstance())
          .getStringList('academy_toolbox_projects')!
          .first,
      contains('النسخة الثانية'),
    );
  });

  testWidgets('Error tutor explains a common unmatched brace', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await openTools(tester);

    await scrollTo(tester, '3. مدرس الأخطاء');
    await tester.tap(find.text('3. مدرس الأخطاء'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'void main() {');
    await tester.tap(find.text('افحص الكود'));
    await tester.pumpAndSettle();

    expect(find.textContaining('قوس فتح'), findsOneWidget);
  });

  testWidgets('Challenge permits retry after an incorrect answer', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await openTools(tester);

    await scrollTo(tester, '8. الاختبارات والتحديات');
    await tester.tap(find.text('8. الاختبارات والتحديات'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('challenge-option-1')));
    await tester.pump();
    await tester.tap(find.text('تحقق'));
    await tester.pumpAndSettle();
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('challenge-option-0')));
    await tester.pump();
    await tester.tap(find.text('تحقق'));
    await tester.pumpAndSettle();

    expect(find.text('أحسنت! المتغير يخزن قيمة.'), findsOneWidget);
  });
}
