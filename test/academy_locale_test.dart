import 'package:flutter_test/flutter_test.dart';
import 'package:programming_academy/services/academy_locale.dart';

void main() {
  final previousLanguage = academyEnglish.value;

  setUp(() {
    academyEnglish.value = true;
  });

  tearDown(() {
    academyEnglish.value = previousLanguage;
  });

  test('translates static Python runner diagnostics', () {
    expect(
      academyUi('تجاوز البرنامج الحد المسموح من خطوات التنفيذ.'),
      'The program exceeded the allowed execution-step limit.',
    );
    expect(
      academyUi('حلقة range كبيرة جداً؛ الحد الأقصى 10000 عنصر.'),
      'The range is too large; the limit is 10,000 items.',
    );
    expect(
      academyUi('اكتمل تنفيذ البرنامج.'),
      'Program execution completed.',
    );
    expect(
      academyUi('الكود أطول من الحد المسموح (20000 حرف).'),
      'The code exceeds the 20,000-character limit.',
    );
  });

  test('translates dynamic Python interpreter diagnostics and keeps details', () {
    expect(
      academyUi('خطأ صياغة في السطر 4: invalid syntax'),
      'Syntax error on line 4: invalid syntax',
    );
    expect(
      academyUi('المتغير غير معرّف: total'),
      'Undefined variable: total',
    );
    expect(
      academyUi('هذه التعليمة غير متاحة: Import'),
      'This statement is not supported: Import',
    );
  });

  test('translates Dart runner and live preview errors', () {
    expect(academyUi('اكتب كود Dart أولاً.'), 'Enter Dart code first.');
    expect(
      '${academyUi('تعذّر تشغيل الكود:')}\nRuntime error',
      'Could not run code:\nRuntime error',
    );
    expect(
      academyUi('تعذّر تشغيل الكود:'),
      'Could not run code:',
    );
  });

  test('keeps the original Arabic message in Arabic mode', () {
    academyEnglish.value = false;
    expect(
      academyUi('تجاوز البرنامج الحد المسموح من خطوات التنفيذ.'),
      'تجاوز البرنامج الحد المسموح من خطوات التنفيذ.',
    );
  });
}
