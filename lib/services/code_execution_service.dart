import 'package:d4rt/d4rt.dart';

class CodeExecutionResult {
  const CodeExecutionResult({required this.success, required this.output});

  final bool success;
  final String output;
}

/// Dart interpreter configured without filesystem, network, process or isolate
/// permissions. Execution is also limited by steps and wall-clock time.
CodeExecutionResult executeDartProgram(String source) {
  if (source.trim().isEmpty) {
    return const CodeExecutionResult(
      success: false,
      output: 'اكتب كود Dart أولاً.',
    );
  }

  final lowered = source.toLowerCase();
  if (lowered.contains("import 'dart:io'") ||
      lowered.contains('import "dart:io"') ||
      lowered.contains("import 'dart:isolate'") ||
      lowered.contains('import "dart:isolate"')) {
    return const CodeExecutionResult(
      success: false,
      output: 'هذا المختبر لا يسمح باستيراد مكتبات الملفات أو العمليات أو العزل.',
    );
  }

  try {
    final interpreter = D4rt();
    final result = interpreter.execute(
      source: source,
      maxSteps: 20000,
      timeout: const Duration(seconds: 2),
    );
    return CodeExecutionResult(
      success: true,
      output: result == null
          ? 'انتهى التنفيذ. أعد البرنامج بقيمة من main() حتى تظهر النتيجة هنا.'
          : 'اكتمل التنفيذ.\nالناتج المرجع من البرنامج: $result',
    );
  } on ExecutionLimitException {
    return const CodeExecutionResult(
      success: false,
      output: 'أوقف المختبر البرنامج لأنه تجاوز حد خطوات التنفيذ.',
    );
  } on ExecutionTimeoutException {
    return const CodeExecutionResult(
      success: false,
      output: 'انتهى الوقت المسموح. افحص الحلقات والعمليات الطويلة.',
    );
  } catch (error) {
    return CodeExecutionResult(
      success: false,
      output: 'تعذّر تشغيل الكود:\n$error',
    );
  }
}
