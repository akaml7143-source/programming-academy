import 'package:flutter_test/flutter_test.dart';
import 'package:programming_academy/services/judge0_runtime_service.dart';

void main() {
  group('Judge0 file runtime mapping', () {
    test('maps common compiled and interpreted languages', () {
      expect(Judge0RuntimeService.supportsFile('main.py'), isTrue);
      expect(Judge0RuntimeService.supportsFile('src/main.cpp'), isTrue);
      expect(Judge0RuntimeService.supportsFile('Main.java'), isTrue);
      expect(Judge0RuntimeService.supportsFile('main.rs'), isTrue);
      expect(Judge0RuntimeService.supportsFile('app.ts'), isTrue);
      expect(Judge0RuntimeService.supportsFile('client.tsx'), isTrue);
      expect(Judge0RuntimeService.supportsFile('Program.cs'), isTrue);
      expect(Judge0RuntimeService.supportsFile('script.lua'), isTrue);
      expect(Judge0RuntimeService.supportsFile('schema.sql'), isTrue);
    });
    test('does not pretend arbitrary files have an engine', () {
      expect(Judge0RuntimeService.supportsFile('app.preview.json'), isFalse);
      expect(Judge0RuntimeService.supportsFile('README.md'), isFalse);
      expect(Judge0RuntimeService.supportsFile('image.png'), isFalse);
    });
    test('selects a runtime family from source extension', () {
      expect(Judge0RuntimeService.runtimeFamilyFor('src/main.cpp'), 'C++ (');
      expect(Judge0RuntimeService.runtimeFamilyFor('script.py'), 'Python (');
    });
  });
  group('Judge0 result parsing', () {
    test('reports accepted execution and captures stdout', () {
      final result = Judge0RuntimeService.resultFromResponse(
        {
          'status': {'id': 3, 'description': 'Accepted'},
          'exit_code': 0,
          'stdout': '42\n',
          'stderr': '',
          'compile_output': null,
          'time': '0.01',
          'memory': 1024,
        },
        languageName: 'Python (3.14.0)',
      );
      expect(result.success, isTrue);
      expect(result.language, 'Python');
      expect(result.version, '3.14.0');
      expect(result.output, contains('42'));
    });
    test('reports compiler errors as unsuccessful', () {
      final result = Judge0RuntimeService.resultFromResponse(
        {
          'status': {'id': 6, 'description': 'Compilation Error'},
          'exit_code': 1,
          'stdout': '',
          'stderr': '',
          'compile_output': 'syntax error',
        },
        languageName: 'C++ (GCC 14.1.0)',
      );
      expect(result.success, isFalse);
      expect(result.output, contains('syntax error'));
    });
  });
}
