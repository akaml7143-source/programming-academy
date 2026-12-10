import 'package:flutter_test/flutter_test.dart';
import 'package:programming_academy/services/code_execution_service.dart';

void main() {
  test('Dart interpreter returns a result from main', () {
    final result = executeDartProgram('int main() => 20 + 22;');
    expect(result.success, isTrue);
    expect(result.output, contains('42'));
  });

  test('Empty Dart source returns an Arabic validation message', () {
    final result = executeDartProgram('   ');
    expect(result.success, isFalse);
    expect(result.output, contains('اكتب كود Dart أولاً'));
  });

  test('Dart print output is captured for the console', () {
    final result = executeDartProgram('void main() { print("Hello Academy"); }');
    expect(result.success, isTrue);
    expect(result.output, contains('Hello Academy'));
  });

  test('Dart filesystem imports are denied before execution', () {
    final result = executeDartProgram("import 'dart:io'; void main() {}");
    expect(result.success, isFalse);
    expect(result.output, contains('لا يسمح'));
  });
}
