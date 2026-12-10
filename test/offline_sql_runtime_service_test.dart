import 'package:flutter_test/flutter_test.dart';
import 'package:programming_academy/services/offline_sql_runtime_service.dart';

void main() {
  group('OfflineSqlRuntimeService.splitStatements', () {
    test('keeps semicolons inside single-quoted strings', () {
      final statements = OfflineSqlRuntimeService.splitStatements(
        "CREATE TABLE notes(value TEXT); INSERT INTO notes VALUES('a;b'); SELECT * FROM notes;",
      );
      expect(statements, hasLength(3));
      expect(statements[1], contains("'a;b'"));
    });

    test('keeps semicolons inside quoted identifiers and block comments', () {
      final statements = OfflineSqlRuntimeService.splitStatements(
        'CREATE TABLE [my;table] ("value;name" TEXT); /* a;b */ SELECT 1;',
      );
      expect(statements, hasLength(2));
      expect(statements.first, contains('[my;table]'));
      expect(statements.last, contains('SELECT 1'));
    });

    test('ignores empty statements and line comments', () {
      final statements = OfflineSqlRuntimeService.splitStatements(
        '-- comment; still comment\n; SELECT 1; -- trailing comment;\n',
      );
      expect(statements, hasLength(1));
      expect(statements.single, contains('SELECT 1'));
    });

    test('rejects unfinished strings and block comments', () {
      expect(
        () => OfflineSqlRuntimeService.splitStatements("SELECT 'unfinished"),
        throwsFormatException,
      );
      expect(
        () => OfflineSqlRuntimeService.splitStatements('SELECT 1 /* unfinished'),
        throwsFormatException,
      );
    });

    test('blocks external database access and recursive CTEs', () {
      expect(
        () => OfflineSqlRuntimeService.validateForTest('ATTACH DATABASE "x" AS x'),
        throwsFormatException,
      );
      expect(
        () => OfflineSqlRuntimeService.validateForTest('WITH RECURSIVE x AS (SELECT 1) SELECT * FROM x'),
        throwsFormatException,
      );
    });
  });
}
