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
  });
}
