import 'package:material_ui/material_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';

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

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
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
    await tester.enterText(find.byType(TextField).first, 'مراحل التعلم الآلي');
    await tester.pumpAndSettle();
    expect(find.text('مراحل التعلم الآلي'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
  });

  testWidgets('Main lab opens the multi-file workspace and preview-only screen', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المختبر'));
    await tester.pumpAndSettle();

    expect(find.text('المعاينة فقط'), findsOneWidget);
    expect(find.textContaining('ولا تنشئ ملفات APK'), findsOneWidget);
    expect(find.text('index.html'), findsWidgets);
    expect(find.text('إضافة ملف'), findsOneWidget);
  });


  testWidgets('Lesson code is revealed one step at a time', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الدورات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('لغة Python من الصفر'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('أول برنامج لك بلغة Python'));
    await tester.pumpAndSettle();

    expect(find.text('الخطوة 1 من 2'), findsOneWidget);
    expect(find.text('print("I will build useful apps")'), findsNothing);
    await tester.tap(find.text('الخطوة التالية'));
    await tester.pumpAndSettle();

    expect(find.text('الخطوة 2 من 2'), findsOneWidget);
    expect(find.text('print("I will build useful apps")'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) =>
        widget is SelectableText &&
        widget.data == 'I am learning Python\nI will build useful apps',
      ),
      findsOneWidget,
    );
    expect(find.text('اكتمل الكود'), findsOneWidget);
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

  testWidgets('Workspace projects and files are saved locally', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await openTools(tester);

    await scrollTo(tester, '4. ورشة صناعة التطبيقات');
    await tester.tap(find.text('4. ورشة صناعة التطبيقات'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('مشروع جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'مشروع تدريبي محفوظ');
    await tester.tap(find.text('إنشاء'));
    await tester.pumpAndSettle();

    expect(find.text('مشروع تدريبي محفوظ'), findsOneWidget);
    await tester.tap(find.text('إضافة ملف'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'notes.py');
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    expect(find.text('notes.py'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('academy_workspace_projects')!;
    expect(saved, isNotEmpty);
    expect(saved.first, contains('مشروع تدريبي محفوظ'));
    expect(saved.first, contains('notes.py'));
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

  testWidgets('Challenge centre explains answers and advances', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await openTools(tester);

    await scrollTo(tester, '8. الاختبارات والتحديات');
    await tester.tap(find.text('8. الاختبارات والتحديات'));
    await tester.pumpAndSettle();

    expect(find.text('مركز التحديات والاختبارات | Challenge Center'), findsOneWidget);
    await tester.tap(find.text('إطفاء الجهاز'));
    await tester.pump();
    await tester.tap(find.text('تحقق من الإجابة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('الإجابة الصحيحة: تخزين قيمة.'), findsOneWidget);
    await tester.tap(find.text('السؤال التالي'));
    await tester.pumpAndSettle();
    expect(find.text('2/30'), findsOneWidget);
  });

  testWidgets('Language preference changes without clearing saved learning data', (tester) async {
    const savedProject = '{"id":"keep-project","name":"Saved project","files":{"main.py":"print(1)"}}';
    SharedPreferences.setMockInitialValues(<String, Object>{
      'completed_lessons': <String>['python-01', 'dart-01'],
      'academy_workspace_projects': <String>[savedProject],
      'academy_toolbox_notes': <String>['ملاحظة محفوظة'],
    });
    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اللغة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('academy_language_english'), isTrue);
    expect(prefs.getStringList('completed_lessons'), <String>['python-01', 'dart-01']);
    expect(prefs.getStringList('academy_workspace_projects'), <String>[savedProject]);
    expect(prefs.getStringList('academy_toolbox_notes'), <String>['ملاحظة محفوظة']);
  });
  testWidgets('English locale translates tools and the challenge flow', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'academy_language_english': true,
    });
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tools'));
    await tester.pumpAndSettle();
    expect(find.text('Developer tools center'), findsOneWidget);
    expect(find.text('1. Professional code editor'), findsOneWidget);
    expect(find.text('2. Restricted code runner'), findsOneWidget);

    await tester.ensureVisible(find.text('8. Tests and challenges'));
    await tester.tap(find.text('8. Tests and challenges'));
    await tester.pumpAndSettle();
    expect(find.text('Challenges and quizzes'), findsOneWidget);
    expect(find.text('Best score: 0/30'), findsOneWidget);
    expect(find.text('What is the purpose of a variable?'), findsOneWidget);
    expect(find.text('ما وظيفة المتغير؟'), findsNothing);
  });

  testWidgets('Python source appears live inside the virtual phone and can switch to output', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(1000, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المختبر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة ملف'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'lesson.py');
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    final editor = find.descendant(
      of: find.byType(CodeField),
      matching: find.byType(EditableText),
    ).first;
    await tester.enterText(editor, 'print("Hello from Python")');
    await tester.pumpAndSettle();

    expect(find.text('الكود المباشر'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText &&
            widget.data == 'print("Hello from Python")',
      ),
      findsOneWidget,
    );
    expect(find.text('التشغيل والمعاينة'), findsOneWidget);

    final runModeControl = find.byKey(
      const ValueKey<String>('preview-mode-التشغيل والمعاينة'),
    );
    await tester.ensureVisible(runModeControl);
    final runModeButton = tester.widget<flutter.OutlinedButton>(runModeControl);
    expect(runModeButton.onPressed, isNotNull);
    runModeButton.onPressed!.call();
    await tester.pumpAndSettle();

    final selectedRunMode = tester.widget<flutter.FilledButton>(runModeControl);
    expect(selectedRunMode.onPressed, isNull);
    expect(find.byKey(const ValueKey<String>('python-run-button')), findsOneWidget);
  });


  testWidgets('Flutter UI code is automatically rendered in the virtual phone', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(1000, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المختبر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة ملف'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'lib/main.dart');
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    const flutterUi = '''
import 'package:flutter/material.dart';

class DemoLoginScreen extends StatelessWidget {
  const DemoLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: Text('واجهة تسجيل الدخول')),
      ),
    );
  }
}
''';
    await tester.enterText(
      find.descendant(
        of: find.byType(CodeField),
        matching: find.byType(EditableText),
      ).first,
      flutterUi,
    );
    await tester.pumpAndSettle();

    expect(find.text('معاينة Flutter المباشرة ضمن المكتبات المدعومة'), findsOneWidget);
    expect(find.text('واجهة تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('Universal app preview renders an interactive app.preview.json manifest', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(1000, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المختبر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قالب واجهة موحد'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Kivo'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('تم الضغط على: Create Account'), findsOneWidget);
  });

  testWidgets('Non-web files show a live source mirror without pretending to execute', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'academy_language_english': true,
    });
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add file'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'settings.json');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Source view only; this does not execute the language.'), findsOneWidget);
    expect(find.textContaining('settings.json'), findsAtLeastNWidgets(1));
  });


  testWidgets('English course and progress screens use the selected language correctly', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'academy_language_english': true,
      'completed_lessons': <String>['foundations-01'],
    });
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AcademyApp(useNativePreview: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Learning paths'), findsOneWidget);
    expect(find.text('Programming Foundations'), findsWidgets);
    expect(find.text('أساسيات البرمجة والتفكير المنطقي'), findsWidgets);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('My progress'), findsOneWidget);
    expect(find.text('Progress by learning path'), findsOneWidget);
    expect(find.textContaining('lessons completed'), findsOneWidget);
  });

}
