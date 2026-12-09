import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:programming_academy/main.dart';

void main() {
  testWidgets('Academy home screen opens', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const AcademyApp());
    await tester.pumpAndSettle();

    expect(find.text('أكاديمية البرمجة'), findsOneWidget);
    expect(find.text('مسارات الأكاديمية'), findsOneWidget);
    expect(find.text('المكتبة الصورية'), findsOneWidget);
  });

  testWidgets('Visual library opens from the home screen', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const AcademyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('المكتبة الصورية').first);
    await tester.pumpAndSettle();

    expect(find.text('افهم البرمجة بعينك'), findsOneWidget);
    expect(find.text('اختر المجال'), findsOneWidget);
  });
}
