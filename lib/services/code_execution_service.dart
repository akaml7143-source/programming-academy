import 'package:d4rt/d4rt.dart';
import 'academy_locale.dart';

class CodeExecutionResult {
  const CodeExecutionResult({required this.success, required this.output});
  final bool success;
  final String output;
}

/// Runs a restricted Dart interpreter without filesystem or network permissions.
CodeExecutionResult executeDartProgram(String source) {
  if (source.trim().isEmpty) {
    return CodeExecutionResult(success: false, output: academyUi('اكتب كود Dart أولاً.'));
  }
  if (source.length > 20000) {
    return CodeExecutionResult(success: false, output: academyUi('الكود أطول من الحد المسموح (20000 حرف).'));
  }
  final output = StringBuffer();
  var outputLength = 0;
  void capture(String line) {
    if (outputLength >= 50000) return;
    final remaining = 50000 - outputLength;
    final value = line.length > remaining ? line.substring(0, remaining) : line;
    output.write(value);
    outputLength += value.length;
  }
  final forbidden = RegExp(
    r'''^\s*(?:import|export)\s+['"](?:dart:(?:io|isolate|ffi|html|js|js_interop|mirrors|developer)|package:)''',
    multiLine: true,
  );
  if (forbidden.hasMatch(source) ||
      RegExp(r'^\s*(?:part|part\s+of)\b', multiLine: true).hasMatch(source)) {
    return CodeExecutionResult(
      success: false,
      output: academyUi('لا يسمح باستيراد هذه المكتبات أو ملفات المشروع الخارجية في مختبر Dart.'),
    );
  }
  try {
    final interpreter = D4rt(onPrint: capture);
    final result = interpreter.execute(
      source: source,
      allowFileSystemImports: false,
      maxSteps: 30000,
      timeout: const Duration(seconds: 3),
      onPrint: capture,
    );
    final printed = output.toString().trimRight();
    final returned = result == null ? '' : academyEnglish.value ? 'main() returned: $result' : 'قيمة main(): $result';
    final combined = [printed, returned].where((part) => part.isNotEmpty).join('\n');
    return CodeExecutionResult(
      success: true,
      output: combined.isEmpty ? academyUi('اكتمل التنفيذ. لم يطبع البرنامج أي مخرجات.') : combined,
    );
  } on ExecutionLimitException {
    return CodeExecutionResult(success: false, output: academyUi('أوقف المختبر البرنامج لأنه تجاوز حد خطوات التنفيذ.'));
  } on ExecutionTimeoutException {
    return CodeExecutionResult(success: false, output: academyUi('انتهى الوقت المسموح. افحص الحلقات والعمليات الطويلة.'));
  } catch (error) {
    return CodeExecutionResult(success: false, output: '${academyUi('تعذّر تشغيل الكود:')}\n$error');
  }
}
