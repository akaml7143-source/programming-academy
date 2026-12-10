import 'dart:convert';

import 'package:sqflite/sqflite.dart';

class OfflineSqlExecutionResult {
  const OfflineSqlExecutionResult({
    required this.output,
    required this.statementCount,
    required this.rowCount,
  });

  final String output;
  final int statementCount;
  final int rowCount;
}

/// Runs beginner SQL examples on an in-memory SQLite database.
class OfflineSqlRuntimeService {
  static const int maxSourceLength = 50000;
  static const int maxStatements = 50;
  static const int maxRowsPerQuery = 100;
  static const int maxOutputLength = 40000;

  static Future<OfflineSqlExecutionResult> execute(String source) async {
    if (source.trim().isEmpty) {
      throw const FormatException('اكتب أوامر SQL أولاً.');
    }
    if (source.length > maxSourceLength) {
      throw const FormatException('حجم كود SQL يتجاوز الحد المسموح (50000 حرف).');
    }

    final statements = splitStatements(source);
    if (statements.isEmpty) {
      throw const FormatException('لم يتم العثور على أوامر SQL قابلة للتنفيذ.');
    }
    if (statements.length > maxStatements) {
      throw const FormatException('عدد أوامر SQL يتجاوز الحد المسموح (50 أمراً).');
    }

    final database = await openDatabase(inMemoryDatabasePath);
    final output = StringBuffer();
    var totalRows = 0;

    void write(String value) {
      if (output.length >= maxOutputLength) return;
      final remaining = maxOutputLength - output.length;
      output.write(value.length > remaining ? value.substring(0, remaining) : value);
    }

    try {
      await database.execute('PRAGMA temp_store = MEMORY');
      await database.execute('PRAGMA max_page_count = 2048');
      await database.execute('PRAGMA recursive_triggers = OFF');

      for (var index = 0; index < statements.length; index++) {
        final statement = statements[index];
        _validateStatement(statement);
        final keyword = _leadingKeyword(statement);
        final returnsRows = const {'SELECT', 'WITH', 'VALUES', 'PRAGMA', 'EXPLAIN'}
            .contains(keyword);

        write('SQL ' + (index + 1).toString() + ': ' + keyword + '\n');
        if (returnsRows) {
          final bounded = const {'SELECT', 'WITH', 'VALUES'}.contains(keyword)
              ? 'SELECT * FROM (' + statement + ') LIMIT ' +
                  (maxRowsPerQuery + 1).toString()
              : statement;
          final rows = await database.rawQuery(bounded);
          final visibleRows = rows.take(maxRowsPerQuery).map((row) {
            return row.map((key, value) => MapEntry(key, _displayValue(value)));
          }).toList(growable: false);
          totalRows += visibleRows.length;
          write(visibleRows.isEmpty
              ? 'لا توجد نتائج.\n'
              : jsonEncode(visibleRows) + '\n');
          if (rows.length > maxRowsPerQuery) {
            write('تم عرض أول ' + maxRowsPerQuery.toString() + ' صف فقط.\n');
          }
        } else {
          await database.execute(statement);
          write('تم تنفيذ الأمر بنجاح.\n');
        }
        write('\n');
      }
    } finally {
      await database.close();
    }

    final rendered = output.toString();
    return OfflineSqlExecutionResult(
      output: rendered.length > maxOutputLength
          ? rendered.substring(0, maxOutputLength)
          : rendered,
      statementCount: statements.length,
      rowCount: totalRows,
    );
  }

  static Object? _displayValue(Object? value) {
    if (value is List<int>) {
      return '<BLOB ' + value.length.toString() + ' bytes>';
    }
    if (value is String && value.length > 2000) {
      return value.substring(0, 2000) + '… [تم اختصار النص]';
    }
    return value;
  }

  static String _leadingKeyword(String statement) {
    final withoutLeadingComments = statement.replaceFirst(
      RegExp(r'^(?:\s|--[^\n]*(?:\n|$)|/\*[\s\S]*?\*/)*'),
      '',
    );
    final match = RegExp(r'^([A-Za-z]+)').firstMatch(withoutLeadingComments);
    return (match?.group(1) ?? 'UNKNOWN').toUpperCase();
  }

  static void validateForTest(String statement) => _validateStatement(statement);

  static void _validateStatement(String statement) {
    final keyword = _leadingKeyword(statement);
    if (const {'ATTACH', 'DETACH', 'VACUUM'}.contains(keyword) ||
        (keyword == 'CREATE' &&
            RegExp(r'^CREATE\s+VIRTUAL\s+TABLE\b', caseSensitive: false)
                .hasMatch(statement.trimLeft())) ||
        RegExp(
          r'\b(?:load_extension|randomblob|zeroblob)\s*\(',
          caseSensitive: false,
        ).hasMatch(statement) ||
        RegExp(r'^\s*PRAGMA\b[\s\S]*=', caseSensitive: false)
            .hasMatch(statement) ||
        RegExp(r'^\s*WITH\s+RECURSIVE\b', caseSensitive: false)
            .hasMatch(statement)) {
      throw const FormatException(
        'هذا الأمر غير متاح في مختبر SQL المحلي حفاظاً على استقرار التطبيق وأمانه.',
      );
    }
  }

  /// Splits SQL commands without breaking semicolons inside strings or comments.
  static List<String> splitStatements(String source) {
    final statements = <String>[];
    final current = StringBuffer();
    String? quoteEnd;
    var inLineComment = false;
    var inBlockComment = false;

    for (var index = 0; index < source.length; index++) {
      final char = source[index];
      final next = index + 1 < source.length ? source[index + 1] : '';

      if (inLineComment) {
        if (char == '\n') {
          inLineComment = false;
          current.write('\n');
        }
        continue;
      }
      if (inBlockComment) {
        if (char == '*' && next == '/') {
          inBlockComment = false;
          index++;
          current.write(' ');
        }
        continue;
      }
      if (quoteEnd != null) {
        current.write(char);
        if (char == quoteEnd) {
          if (next == quoteEnd && quoteEnd != ']') {
            current.write(next);
            index++;
          } else {
            quoteEnd = null;
          }
        }
        continue;
      }

      if (char == '-' && next == '-') {
        inLineComment = true;
        index++;
        current.write(' ');
        continue;
      }
      if (char == '/' && next == '*') {
        inBlockComment = true;
        index++;
        current.write(' ');
        continue;
      }
      if (char == "'" || char == '"' || char == String.fromCharCode(96)) {
        quoteEnd = char;
        current.write(char);
        continue;
      }
      if (char == '[') {
        quoteEnd = ']';
        current.write(char);
        continue;
      }
      if (char == ';') {
        final statement = current.toString().trim();
        if (statement.isNotEmpty) statements.add(statement);
        current.clear();
        continue;
      }
      current.write(char);
    }

    if (quoteEnd != null || inBlockComment) {
      throw const FormatException('يوجد نص مقتبس أو تعليق SQL غير مكتمل.');
    }
    final last = current.toString().trim();
    if (last.isNotEmpty) statements.add(last);
    return statements;
  }
}
