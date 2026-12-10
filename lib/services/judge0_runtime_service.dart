import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

class Judge0RuntimeException implements Exception {
  const Judge0RuntimeException(this.message);
  final String message;

  @override
  String toString() => message;
}

class Judge0Language {
  const Judge0Language({required this.id, required this.name});
  final int id;
  final String name;

  factory Judge0Language.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! int || name is! String) {
      throw const FormatException('Invalid language entry from execution server.');
    }
    return Judge0Language(id: id, name: name);
  }
}

class Judge0ExecutionResult {
  const Judge0ExecutionResult({
    required this.language,
    required this.version,
    required this.success,
    required this.output,
    this.time,
    this.memory,
  });

  final String language;
  final String version;
  final bool success;
  final String output;
  final String? time;
  final int? memory;
}

/// Online adapter for a Judge0-compatible sandbox. The compiler and
/// interpreter live on the configured server, not inside the APK.
class Judge0RuntimeService {
  Judge0RuntimeService({
    String baseUrl = defaultEndpoint,
    String authToken = '',
    HttpClient? httpClient,
  })  : baseUrl = _normalizeBaseUrl(baseUrl),
        authToken = authToken.trim(),
        _client = httpClient ?? HttpClient() {
    _client.connectionTimeout = const Duration(seconds: 12);
    _client.idleTimeout = const Duration(seconds: 20);
  }

  static const String defaultEndpoint = 'https://ce.judge0.com';
  static const int _maxSourceBytes = 160 * 1024;
  static const int _maxProjectBytes = 320 * 1024;
  static const int _maxProjectFiles = 24;
  static final Map<String, Future<List<Judge0Language>>> _languageCache = {};

  final String baseUrl;
  final String authToken;
  final HttpClient _client;

  static const Map<String, String> _runtimeFamilies = {
    'py': 'Python (',
    'dart': 'Dart (',
    'js': 'JavaScript (',
    'mjs': 'JavaScript (',
    'cjs': 'JavaScript (',
    'ts': 'TypeScript (',
    'tsx': 'TypeScript (',
    'c': 'C (',
    'cpp': 'C++ (',
    'cc': 'C++ (',
    'cxx': 'C++ (',
    'java': 'Java (',
    'kt': 'Kotlin (',
    'kts': 'Kotlin (',
    'cs': 'C# (',
    'go': 'Go (',
    'rs': 'Rust (',
    'php': 'PHP (',
    'rb': 'Ruby (',
    'swift': 'Swift (',
    'r': 'R (',
    'sql': 'SQL (',
    'sh': 'Bash (',
    'bash': 'Bash (',
    'lua': 'Lua (',
    'scala': 'Scala (',
    'hs': 'Haskell (',
    'lhs': 'Haskell (',
    'f': 'Fortran (',
    'for': 'Fortran (',
    'f90': 'Fortran (',
    'd': 'D (',
    'ex': 'Elixir (',
    'exs': 'Elixir (',
    'erl': 'Erlang (',
    'clj': 'Clojure (',
    'cljs': 'Clojure (',
    'fs': 'F# (',
    'fsx': 'F# (',
    'groovy': 'Groovy (',
    'gvy': 'Groovy (',
    'ml': 'OCaml (',
    'pas': 'Pascal (',
    'pp': 'Pascal (',
    'pl': 'Perl (',
    'pro': 'Prolog (',
    'asm': 'Assembly (',
    's': 'Assembly (',
    'bas': 'Basic (',
    'basic': 'Basic (',
    'cob': 'COBOL (',
    'cbl': 'COBOL (',
    'vb': 'Visual Basic.Net (',
    'vbs': 'Visual Basic.Net (',
    'lisp': 'Common Lisp (',
    'lsp': 'Common Lisp (',
    'cl': 'Common Lisp (',
    'm': 'Objective-C (',
    'mm': 'Objective-C (',
  };

  static bool supportsFile(String fileName) =>
      _runtimeFamilies.containsKey(_extension(fileName));

  static String? runtimeFamilyFor(String fileName) =>
      _runtimeFamilies[_extension(fileName)];

  static String _extension(String fileName) {
    final leaf = fileName.replaceAll('\\', '/').split('/').last;
    final index = leaf.lastIndexOf('.');
    return index < 0 ? '' : leaf.substring(index + 1).toLowerCase();
  }

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw const Judge0RuntimeException('يجب ضبط عنوان HTTPS صالح لمحرك التنفيذ.');
    }
    return trimmed;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final root = Uri.parse(baseUrl);
    final prefix = root.path.replaceFirst(RegExp(r'/+$'), '');
    return root.replace(path: '$prefix/$path', queryParameters: query);
  }

  Future<dynamic> _request(String method, Uri uri, {Map<String, dynamic>? body}) async {
    try {
      final request = method == 'GET'
          ? await _client.getUrl(uri).timeout(const Duration(seconds: 15))
          : await _client.postUrl(uri).timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      if (authToken.isNotEmpty) request.headers.set('X-Auth-Token', authToken);
      final response = await request.close().timeout(const Duration(seconds: 18));
      final raw = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 18));
      if (raw.length > 220000) {
        throw const Judge0RuntimeException('استجابة خادم التنفيذ أكبر من الحد المسموح.');
      }
      dynamic decoded;
      try {
        decoded = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw);
      } on FormatException {
        throw Judge0RuntimeException('أرسل خادم التنفيذ استجابة غير مفهومة (HTTP ${response.statusCode}).');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = decoded is Map
            ? (decoded['error'] ?? decoded['message'] ?? decoded).toString()
            : decoded.toString();
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw Judge0RuntimeException('رفض خادم التنفيذ الطلب. تحقق من مفتاح المصادقة أو صلاحية الخادم. $detail');
        }
        if (response.statusCode == 429) {
          throw const Judge0RuntimeException('وصل خادم التنفيذ إلى حد الطلبات. جرّب لاحقاً أو اضبط خادماً آخر.');
        }
        throw Judge0RuntimeException('خادم التنفيذ أعاد HTTP ${response.statusCode}: $detail');
      }
      return decoded;
    } on TimeoutException {
      throw const Judge0RuntimeException('انتهت مهلة الاتصال بمحرك التنفيذ. تحقق من الإنترنت وحالة الخادم.');
    } on SocketException {
      throw const Judge0RuntimeException('تعذّر الاتصال بمحرك التنفيذ. تحقق من الإنترنت ورابط الخادم.');
    }
  }

  Future<List<Judge0Language>> availableLanguages() => _languages();

  Future<List<Judge0Language>> _languages() {
    return _languageCache.putIfAbsent(baseUrl, () async {
      final raw = await _request('GET', _uri('languages'));
      final list = raw is List
          ? raw
          : raw is Map && raw['languages'] is List
              ? raw['languages'] as List
              : null;
      if (list == null) {
        throw const Judge0RuntimeException('لم يستطع التطبيق قراءة قائمة اللغات من خادم التنفيذ.');
      }
      return list.whereType<Map<String, dynamic>>().map(Judge0Language.fromJson).toList(growable: false);
    });
  }

  static int _compareVersions(String a, String b) {
    final left = RegExp(r'\d+').allMatches(a).map((m) => int.parse(m.group(0)!)).toList();
    final right = RegExp(r'\d+').allMatches(b).map((m) => int.parse(m.group(0)!)).toList();
    final length = left.length > right.length ? left.length : right.length;
    for (var i = 0; i < length; i++) {
      final x = i < left.length ? left[i] : 0;
      final y = i < right.length ? right[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  Future<Judge0Language> _languageFor(
    String fileName, {
    int? languageId,
  }) async {
    final languages = await _languages();

    // An explicit catalog selection always wins. This also lets learners run
    // languages whose source extension is not in the automatic mapping.
    if (languageId != null) {
      for (final language in languages) {
        if (language.id == languageId) return language;
      }
      throw const Judge0RuntimeException(
        'محرك اللغة المحدد غير موجود في قائمة الخادم الحالية. حدّث قائمة المحركات ثم أعد الاختيار.',
      );
    }

    final family = runtimeFamilyFor(fileName);
    if (family == null) {
      throw Judge0RuntimeException(
        'لا يوجد ربط تلقائي لامتداد الملف ${_extension(fileName)}. اختر المحرك يدوياً من القائمة.',
      );
    }
    final matches = languages
        .where((language) => language.name.startsWith(family))
        .toList();
    if (matches.isEmpty) {
      throw Judge0RuntimeException('لا يوفّر الخادم محركاً مثبتاً للغة $family');
    }
    matches.sort((a, b) => _compareVersions(a.name, b.name));
    return matches.last;
  }

  String _safeProjectPath(String path) {
    final normalized = path.replaceAll('\\', '/');
    final parts = normalized.split('/');
    if (normalized.isEmpty ||
        normalized.startsWith('/') ||
        normalized.contains(':') ||
        normalized.contains('\u0000') ||
        parts.any((part) => part.isEmpty || part == '.' || part == '..')) {
      throw const Judge0RuntimeException('يحتوي المشروع على اسم ملف أو مسار غير صالح.');
    }
    return normalized;
  }

  Future<String?> _additionalFilesArchive({
    required Map<String, String> projectFiles,
    required String mainFile,
  }) async {
    if (projectFiles.length > _maxProjectFiles) {
      throw const Judge0RuntimeException('عدد ملفات المشروع يتجاوز الحد المسموح (24 ملفاً).');
    }
    final archive = Archive();
    var totalBytes = 0;
    for (final entry in projectFiles.entries) {
      if (entry.key == mainFile) continue;
      final path = _safeProjectPath(entry.key);
      totalBytes += utf8.encode(entry.value).length;
      if (totalBytes > _maxProjectBytes) {
        throw const Judge0RuntimeException('حجم ملفات المشروع يتجاوز الحد المسموح (320 KB).');
      }
      archive.addFile(ArchiveFile.string(path, entry.value));
    }
    if (archive.isEmpty) return null;
    final zipped = ZipEncoder().encode(archive);
    if (zipped.length > _maxProjectBytes) {
      throw const Judge0RuntimeException('حجم الملفات المساندة المضغوط أكبر من الحد المسموح.');
    }
    return base64Encode(zipped);
  }

  Future<Judge0ExecutionResult> run({
    required String fileName,
    required Map<String, String> projectFiles,
    String stdin = '',
    int? languageId,
  }) async {
    if (!supportsFile(fileName) && languageId == null) {
      throw const Judge0RuntimeException('امتداد الملف غير مدعوم بمحركات خادم التنفيذ.');
    }
    final source = projectFiles[fileName];
    if (source == null || source.trim().isEmpty) {
      throw const Judge0RuntimeException('ملف المصدر فارغ أو غير موجود.');
    }
    if (utf8.encode(source).length > _maxSourceBytes) {
      throw const Judge0RuntimeException('حجم ملف المصدر يتجاوز 160 KB.');
    }
    if (stdin.length > 20000) {
      throw const Judge0RuntimeException('مدخلات البرنامج أطول من الحد المسموح.');
    }
    final language = await _languageFor(fileName, languageId: languageId);
    final additionalFiles = await _additionalFilesArchive(projectFiles: projectFiles, mainFile: fileName);
    final payload = <String, dynamic>{
      'language_id': language.id,
      'source_code': source,
      'stdin': stdin,
      'cpu_time_limit': 2.0,
      'cpu_extra_time': 0.5,
      'wall_time_limit': 8.0,
      'memory_limit': 128000,
      'stack_limit': 64000,
      'max_processes_and_or_threads': 15,
      'enable_network': false,
      if (additionalFiles != null) 'additional_files': additionalFiles,
    };
    final createdRaw = await _request(
      'POST',
      _uri('submissions', {'base64_encoded': 'false', 'wait': 'false'}),
      body: payload,
    );
    if (createdRaw is! Map) {
      throw const Judge0RuntimeException('استجابة إنشاء جلسة التنفيذ غير صحيحة.');
    }
    final token = createdRaw['token'];
    if (token is! String || token.isEmpty) {
      throw const Judge0RuntimeException('لم يُرجع خادم التنفيذ رمز متابعة للتشغيل.');
    }
    Map<String, dynamic>? completed;
    for (var attempt = 0; attempt < 50; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      final statusRaw = await _request(
        'GET',
        _uri('submissions/$token', {
          'base64_encoded': 'false',
          'fields': 'stdout,stderr,compile_output,message,status,time,memory,exit_code',
        }),
      );
      if (statusRaw is! Map<String, dynamic>) {
        throw const Judge0RuntimeException('استجابة حالة التنفيذ غير صحيحة.');
      }
      final statusMap = statusRaw['status'];
      final statusId = statusMap is Map ? statusMap['id'] : null;
      if (statusId is int && statusId >= 3) {
        completed = statusRaw;
        break;
      }
    }
    if (completed == null) {
      throw const Judge0RuntimeException('تجاوز التنفيذ الوقت المحدد للانتظار. قد يكون الخادم مزدحماً.');
    }
    return resultFromResponse(completed, languageName: language.name);
  }

  static Judge0ExecutionResult resultFromResponse(
    Map<String, dynamic> response, {
    required String languageName,
  }) {
    final status = response['status'];
    final statusDescription = status is Map ? (status['description'] ?? '').toString() : '';
    final exitCode = response['exit_code'];
    final stdout = (response['stdout'] ?? '').toString();
    final stderr = (response['stderr'] ?? '').toString();
    final compileOutput = (response['compile_output'] ?? '').toString();
    final message = (response['message'] ?? '').toString();
    final parts = <String>[
      if (compileOutput.trim().isNotEmpty) compileOutput.trimRight(),
      if (stdout.trim().isNotEmpty) stdout.trimRight(),
      if (stderr.trim().isNotEmpty) stderr.trimRight(),
      if (message.trim().isNotEmpty) message.trimRight(),
    ];
    final output = parts.isEmpty
        ? (statusDescription.isEmpty ? 'انتهى التنفيذ دون مخرجات.' : statusDescription)
        : parts.join('\n');
    final family = languageName.split(' (').first;
    final version = languageName.contains(' (')
        ? languageName.substring(languageName.indexOf(' (') + 2).replaceFirst(RegExp(r'\)$'), '')
        : '';
    final success = statusDescription == 'Accepted' && (exitCode == null || exitCode == 0);
    return Judge0ExecutionResult(
      language: family,
      version: version,
      success: success,
      output: output,
      time: response['time']?.toString(),
      memory: response['memory'] is int ? response['memory'] as int : null,
    );
  }

  void close() => _client.close(force: true);
}
