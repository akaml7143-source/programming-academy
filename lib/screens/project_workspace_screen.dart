import '../services/academy_locale.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
// flutter_code_editor uses Flutter's Material TextField and needs its matching surface.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter;
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_localizations;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_eval/flutter_eval.dart';
import 'package:flutter_highlight/themes/monokai-sublime.dart';
import 'package:highlight/languages/css.dart' as lang_css;
import 'package:highlight/languages/dart.dart' as lang_dart;
import 'package:highlight/languages/xml.dart' as lang_xml;
import 'package:highlight/languages/javascript.dart' as lang_js;
import 'package:highlight/languages/python.dart' as lang_python;

import '../services/code_execution_service.dart';
import '../services/python_runtime_service.dart';
import '../services/judge0_runtime_service.dart';
import '../widgets/universal_app_preview.dart';
import 'live_web_preview.dart';

class ProjectWorkspaceScreen extends StatefulWidget {
  const ProjectWorkspaceScreen({super.key, this.useNativePreview = true});
  final bool useNativePreview;

  @override
  State<ProjectWorkspaceScreen> createState() => _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState extends State<ProjectWorkspaceScreen> {
  static const _storageKey = 'academy_workspace_projects';
  final List<Map<String, dynamic>> _projects = [];
  final Map<String, String> _files = {};
  late CodeController _controller;
  Timer? _saveTimer;
  String _projectId = '';
  String _projectName = 'مشروعي الأول';
  String _selectedFile = 'index.html';
  bool _loading = true;
  bool _showFlutter = false;
  String _console = '';
  StreamSubscription<Map<String, dynamic>>? _pythonSubscription;
  final TextEditingController _pythonInput = TextEditingController();
  String? _pythonInputRequest;
  String _pythonPrompt = '';
  String? _activePythonRun;
  bool _pythonRunning = false;
  final TextEditingController _runtimeStdinController = TextEditingController();
  bool _fullRuntimeRunning = false;
  String _fullRuntimeOutput = '';
  String _fullRuntimeLanguage = '';
  Future<List<Judge0Language>>? _runtimeLanguagesFuture;
  int? _selectedRuntimeLanguageId;
  bool _showSourceInPhone = true;
  bool _showPythonUiPreview = false;
  String? _pythonUiPreview;

  Map<String, String> get _starterFiles => {
        'index.html': '''<!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>مشروعي الأول</title>
</head>
<body>
  <main class="card">
    <h1>أهلاً بك في مشروعي</h1>
    <p>غيّر النص أو اللون وشاهد النتيجة مباشرة.</p>
    <button id="helloButton">اضغط هنا</button>
    <p id="message"></p>
  </main>
</body>
</html>''',
        'style.css': '''body {
  margin: 0;
  min-height: 100vh;
  display: grid;
  place-items: center;
  background: #eaf4ee;
  font-family: sans-serif;
}
.card {
  width: min(85%, 420px);
  padding: 28px;
  border-radius: 24px;
  background: white;
  text-align: center;
  box-shadow: 0 12px 35px #173b3020;
}
h1 { color: #087f5b; }
button {
  border: 0;
  border-radius: 12px;
  padding: 12px 20px;
  color: white;
  background: #087f5b;
}''',
        'app.js': '''document.getElementById('helloButton').addEventListener('click', () => {
  document.getElementById('message').textContent = 'رائع! الزر يعمل.';
});''',
      };

  @override
  void initState() {
    super.initState();
    _pythonSubscription = PythonRuntimeService.instance.events.listen(_handlePythonEvent);
    _loadProjects();
  }

  CodeController _makeController(String path, String text) {
    final ext = path.toLowerCase().split('.').last;
    final language = switch (ext) {
      'py' => lang_python.python,
      'dart' => lang_dart.dart,
      'css' => lang_css.css,
      'js' || 'mjs' => lang_js.javascript,
      'html' || 'htm' => lang_xml.xml,
      _ => lang_xml.xml,
    };
    final controller = CodeController(text: text, language: language);
    controller.autocompleter.setCustomWords(
      switch (ext) {
        'py' => const ['print', 'input', 'len', 'range', 'if', 'else', 'for', 'while', 'def', 'return', 'True', 'False', 'None'],
        'dart' => const ['main', 'print', 'String', 'int', 'double', 'bool', 'List', 'Map', 'class', 'void', 'return', 'final', 'const', 'var', 'if', 'else', 'for'],
        'css' => const ['display', 'flex', 'grid', 'margin', 'padding', 'background', 'color', 'font-size', 'border-radius'],
        'js' || 'mjs' => const ['document', 'querySelector', 'addEventListener', 'textContent', 'console', 'function', 'const', 'let', 'return'],
        _ => const ['html', 'head', 'body', 'main', 'section', 'div', 'button', 'title', 'meta', 'script', 'style'],
      },
    );
    return controller;
  }

  Future<void> _loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    for (final raw in prefs.getStringList(_storageKey) ?? <String>[]) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic> &&
            decoded['id'] is String &&
            decoded['name'] is String &&
            decoded['files'] is Map) {
          final files = <String, String>{};
          (decoded['files'] as Map).forEach((key, value) {
            if (key is String && value is String) files[key] = value;
          });
          if (files.isNotEmpty) {
            _projects.add({
              'id': decoded['id'],
              'name': decoded['name'],
              'files': files,
            });
          }
        }
      } catch (_) {
        // An invalid saved entry does not prevent the other projects opening.
      }
    }

    if (_projects.isEmpty) {
      _projectId = DateTime.now().microsecondsSinceEpoch.toString();
      _projectName = 'مشروعي الأول';
      _files.addAll(_starterFiles);
      _projects.add(_snapshot());
      await _persist();
    } else {
      _applyProject(_projects.first);
    }
    if (!mounted) return;
    _controller = _makeController(_selectedFile, _files[_selectedFile] ?? '')
      ..addListener(_onChanged);
    setState(() => _loading = false);
  }

  Map<String, dynamic> _snapshot() => {
        'id': _projectId,
        'name': _projectName,
        'files': Map<String, String>.from(_files),
      };

  void _applyProject(Map<String, dynamic> project) {
    _projectId = project['id'] as String;
    _projectName = project['name'] as String;
    _files
      ..clear()
      ..addAll(Map<String, String>.from(project['files'] as Map));
    _selectedFile = _files.containsKey('index.html')
        ? 'index.html'
        : _files.keys.first;
    _console = '';
    _showFlutter = false;
    _pythonUiPreview = null;
    _showPythonUiPreview = false;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _projects.map((project) => jsonEncode(project)).toList(),
    );
  }

  void _onChanged() {
    final sourceChanged = _files[_selectedFile] != _controller.text;
    _files[_selectedFile] = _controller.text;
    // Moving the caret or changing the selection must not switch the preview
    // back to source mode. Reset the generated Python UI only after a real edit.
    if (sourceChanged) {
      _fullRuntimeOutput = '';
      _fullRuntimeLanguage = '';
    }
    if (sourceChanged && _selectedFile.toLowerCase().endsWith('.py')) {
      _pythonUiPreview = null;
      _showPythonUiPreview = false;
      _showSourceInPhone = true;
    }
    setState(() {});
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), _saveCurrent);
  }

  Future<void> _saveCurrent() async {
    final snapshot = _snapshot();
    final index = _projects.indexWhere((p) => p['id'] == _projectId);
    if (index < 0) {
      _projects.insert(0, snapshot);
    } else {
      _projects[index] = snapshot;
    }
    await _persist();
  }

  void _switchFile(String path) {
    if (path == _selectedFile || !_files.containsKey(path)) return;
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = path;
      _selectedRuntimeLanguageId = null;
      _controller = _makeController(path, _files[path] ?? '')
        ..addListener(_onChanged);
      _showFlutter = false;
      _showSourceInPhone = true;
      _showPythonUiPreview = false;
      _pythonUiPreview = null;
      _console = '';
    });
  }

  Future<void> _newProject() async {
    String name = '';
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AcademyUiText('مشروع جديد'),
        content: TextField(
          autofocus: true,
          onChanged: (text) => name = text,
          decoration: InputDecoration(labelText: academyUi('اسم المشروع')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AcademyUiText('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              name.trim().isEmpty ? 'مشروع جديد' : name.trim(),
            ),
            child: const AcademyUiText('إنشاء'),
          ),
        ],
      ),
    );
    if (value == null || !mounted) return;
    await _saveCurrent();
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _projectId = DateTime.now().microsecondsSinceEpoch.toString();
      _projectName = value;
      _files
        ..clear()
        ..addAll(_starterFiles);
      _selectedFile = 'index.html';
      _controller = _makeController(_selectedFile, _files[_selectedFile]!)
        ..addListener(_onChanged);
      _showFlutter = false;
      _console = '';
    });
    await _saveCurrent();
  }

  Future<void> _openLibrary() async {
    await _saveCurrent();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: AcademyUiText('مكتبة مشاريعي',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
            ..._projects.map((project) => ListTile(
                  leading: const Icon(Icons.folder_outlined, color: Color(0xFF087F5B)),
                  title: Text(project['name'] as String),
                  subtitle: Text(academyEnglish.value ? '${(project['files'] as Map).length} files' : '${(project['files'] as Map).length} ملف'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _controller.removeListener(_onChanged);
                    _controller.dispose();
                    setState(() {
                      _applyProject(project);
                      _controller = _makeController(
                        _selectedFile,
                        _files[_selectedFile] ?? '',
                      )..addListener(_onChanged);
                    });
                  },
                )),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const AcademyUiText('إنشاء مشروع جديد'),
              onTap: () {
                Navigator.pop(sheetContext);
                _newProject();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addFile() async {
    String path = '';
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AcademyUiText('إضافة ملف'),
        content: TextField(
          autofocus: true,
          onChanged: (text) => path = text.trim(),
          decoration: InputDecoration(
            labelText: academyUi('اسم الملف ومساره'),
            hintText: academyUi('مثال: scripts/app.js'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AcademyUiText('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, path),
            child: const AcademyUiText('إضافة'),
          ),
        ],
      ),
    );
    if (value == null || !mounted) return;
    final normalized = value.replaceAll('\\', '/');
    final valid = RegExp(
      r'^[A-Za-z0-9_\-./]+\.(html?|css|js|jsx|mjs|cjs|ts|tsx|dart|py|json|xml|md|markdown|yaml|yml|sql|txt|java|kt|kts|c|h|cpp|hpp|hxx|cc|cxx|cs|php|rb|go|rs|swift|sh|bash|r|lua|scala|hs|lhs|f|for|f90|d|ex|exs|erl|clj|cljs|fs|fsx|groovy|gvy|ml|pas|pp|pl|pro|asm|s|bas|basic|cob|cbl|vb|vbs|lisp|lsp|cl|m),
      caseSensitive: false,
    ).hasMatch(normalized);
    if (!valid ||
        normalized.startsWith('/') ||
        normalized.split('/').contains('..')) {
      _message('اسم الملف غير صالح. استخدم امتداد html أو css أو js أو dart أو py.');
      return;
    }
    if (_files.containsKey(normalized)) {
      _message('هذا الملف موجود بالفعل.');
      return;
    }
    _files[normalized] = '';
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = normalized;
      _selectedRuntimeLanguageId = null;
      _controller = _makeController(normalized, '')..addListener(_onChanged);
      _showFlutter = false;
      _showSourceInPhone = true;
    });
    await _saveCurrent();
  }

  Future<void> _insertPythonUiTemplate() async {
    if (!_selectedFile.toLowerCase().endsWith('.py')) {
      _message('اختر ملف Python أولاً.');
      return;
    }
    if (_controller.text.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const AcademyUiText('استبدال كود Python؟'),
          content: const AcademyUiText('الملف يحتوي على كود. هل تريد استبداله بقالب واجهة Python؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AcademyUiText('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const AcademyUiText('استبدال'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    const template = '''screen = ui_app(
    "Kivo",
    ui_column(
        ui_text("Welcome to Kivo", size=26, bold=True),
        ui_text("Sign in to continue"),
        ui_input("Email address", "name@example.com"),
        ui_input("Password", "Enter your password"),
        ui_button("Create Account"),
        ui_button("Log In", variant="outlined"),
    ),
    direction="ltr",
)
''';
    _controller.value = TextEditingValue(
      text: template,
      selection: TextSelection.collapsed(offset: template.length),
    );
    setState(() {
      _pythonUiPreview = null;
      _showPythonUiPreview = false;
      _showSourceInPhone = true;
    });
    await _saveCurrent();
  }

  Future<void> _addUniversalPreviewTemplate() async {
    const path = 'app.preview.json';
    const template = '''{
  "title": "Kivo",
  "direction": "ltr",
  "background": "#F4F6F3",
  "body": {
    "type": "column",
    "spacing": 16,
    "children": [
      { "type": "icon", "name": "person", "size": 54, "color": "#087F5B" },
      { "type": "text", "text": "Welcome to Kivo", "size": 25, "bold": true, "color": "#17231D" },
      { "type": "text", "text": "Create an account to get started.", "size": 14, "color": "#52645C" },
      { "type": "input", "label": "Email address", "placeholder": "name@example.com" },
      { "type": "input", "label": "Password", "placeholder": "Enter your password" },
      { "type": "button", "text": "Create Account", "variant": "primary", "action": "Create Account" },
      { "type": "button", "text": "Log In", "variant": "outlined", "action": "Log In" }
    ]
  }
}''';
    if (_files.containsKey(path)) {
      _switchFile(path);
      _message('قالب المعاينة موجود بالفعل؛ تم فتحه.');
      return;
    }
    _files[path] = template;
    _switchFile(path);
    await _saveCurrent();
  }

  Future<void> _addFlutterTemplate() async {
    const path = 'lib/main.dart';
    final existing = _files[path];
    if (existing != null && existing.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const AcademyUiText('استبدال الملف؟'),
          content: const AcademyUiText(
            'هذا الملف يحتوي على كود محفوظ. هل تريد استبداله بقالب Flutter جديد؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AcademyUiText('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const AcademyUiText('استبدال'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    _files[path] = '''import 'package:flutter/material.dart';

class AcademyPreview extends StatelessWidget {
  const AcademyPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('تطبيقي الأول')),
        body: Center(
          child: ElevatedButton(
            onPressed: () {},
            child: const Text('مرحباً بك'),
          ),
        ),
      ),
    );
  }
}''';
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = path;
      _controller = _makeController(path, _files[path]!)
        ..addListener(_onChanged);
      _showFlutter = true;
      _showSourceInPhone = false;
    });
    await _saveCurrent();
  }

  Future<void> _deleteFile() async {
    if (_files.length <= 1) {
      _message('لا يمكن حذف آخر ملف في المشروع.');
      return;
    }
    _files.remove(_selectedFile);
    final next = _files.keys.first;
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = next;
      _controller = _makeController(next, _files[next]!)
        ..addListener(_onChanged);
      _showFlutter = false;
    });
    await _saveCurrent();
  }

  Future<void> _exportProject() async {
    await _saveCurrent();
    await Clipboard.setData(ClipboardData(text: jsonEncode(_snapshot())));
    _message('تم نسخ نسخة المشروع كاملة بصيغة JSON.');
  }

  void _runDart() {
    if (!_selectedFile.toLowerCase().endsWith('.dart')) {
      _message('اختر ملف Dart أولاً.');
      return;
    }
    setState(() {
      _console = 'جارٍ تشغيل Dart...';
      _showSourceInPhone = false;
    });
    final source = _controller.text;
    Future<void>(() {
      final result = executeDartProgram(source);
      if (!mounted) return;
      setState(() => _console = result.output);
    });
  }

  Future<Judge0RuntimeService> _configuredRuntime() async {
    final prefs = await SharedPreferences.getInstance();
    final endpoint = prefs.getString('academy_judge0_endpoint') ??
        Judge0RuntimeService.defaultEndpoint;
    final token = prefs.getString('academy_judge0_token') ?? '';
    return Judge0RuntimeService(baseUrl: endpoint, authToken: token);
  }

  Future<List<Judge0Language>> _loadRuntimeLanguageCatalog() async {
    final runtime = await _configuredRuntime();
    try {
      return await runtime.availableLanguages();
    } finally {
      runtime.close();
    }
  }

  Future<void> _runFullRuntime() async {
    if (_fullRuntimeRunning) return;
    if (!Judge0RuntimeService.supportsFile(_selectedFile) &&
        _selectedRuntimeLanguageId == null) {
      _message('لا يوجد محرك متاح لهذا الامتداد في خادم التنفيذ المختار.');
      return;
    }
    final source = _controller.text;
    if (source.trim().isEmpty) {
      _message('اكتب الكود أولاً.');
      return;
    }
    if (_selectedFile.toLowerCase().endsWith('.dart') &&
        RegExp(r'''package:flutter/''').hasMatch(source)) {
      _message('مشروع Flutter يحتاج حزمة Flutter SDK وبناء تطبيق، وليس مشغّل Dart النصي. استخدم معاينة Flutter الحالية لهذا المثال.');
      return;
    }
    setState(() {
      _fullRuntimeRunning = true;
      _fullRuntimeOutput = academyUi('جارٍ إرسال البرنامج إلى محرك التنفيذ...');
      _fullRuntimeLanguage = '';
    });
    Judge0RuntimeService? runtime;
    try {
      runtime = await _configuredRuntime();
      final result = await runtime.run(
        fileName: _selectedFile,
        projectFiles: Map<String, String>.from(_files)..[_selectedFile] = source,
        stdin: _runtimeStdinController.text,
        languageId: _selectedRuntimeLanguageId,
      );
      if (!mounted) return;
      setState(() {
        _fullRuntimeRunning = false;
        _fullRuntimeOutput = result.output;
        _fullRuntimeLanguage = result.language + ' ' + result.version;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _fullRuntimeRunning = false;
        _fullRuntimeOutput = academyUi('تعذّر تشغيل البرنامج:') + '\n' + error.toString();
        _fullRuntimeLanguage = '';
      });
    } finally {
      runtime?.close();
    }
  }

  Future<void> _openRuntimeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final endpointController = TextEditingController(
      text: prefs.getString('academy_judge0_endpoint') ??
          Judge0RuntimeService.defaultEndpoint,
    );
    final tokenController = TextEditingController(
      text: prefs.getString('academy_judge0_token') ?? '',
    );
    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: AcademyUiText('إعداد محرك اللغات'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: endpointController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: academyUi('رابط محرك التنفيذ (Judge0)'),
                    hintText: Judge0RuntimeService.defaultEndpoint,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tokenController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: academyUi('مفتاح المصادقة (اختياري)'),
                  ),
                ),
                const SizedBox(height: 8),
                AcademyUiText('يُرسل الكود وملفات المشروع المساندة إلى خادم التنفيذ الذي تختاره. لا تضع كلمات مرور أو مفاتيح خاصة داخل مشاريع التدريب.'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: AcademyUiText('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: AcademyUiText('حفظ الإعدادات'),
            ),
          ],
        ),
      );
      if (save != true || !mounted) return;
      final endpoint = endpointController.text.trim();
      final uri = Uri.tryParse(endpoint);
      if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
        _message('أدخل رابط HTTPS صحيحاً لمحرك التنفيذ.');
        return;
      }
      await prefs.setString('academy_judge0_endpoint', endpoint);
      await prefs.setString('academy_judge0_token', tokenController.text.trim());
      setState(() {
        _selectedRuntimeLanguageId = null;
        _runtimeLanguagesFuture = _loadRuntimeLanguageCatalog();
      });
      _message('إعدادات محرك التنفيذ محفوظة.');
    } finally {
      endpointController.dispose();
      tokenController.dispose();
    }
  }

  Widget _fullRuntimePanel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.memory, color: Color(0xFF087F5B)),
                const SizedBox(width: 8),
                Expanded(
                  child: AcademyUiText(
                    'محرك تشغيل كامل عبر الإنترنت',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: academyUi('إعداد محرك اللغات'),
                  onPressed: _openRuntimeSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const AcademyUiText(
              'يُشغّل البرنامج في بيئة معزولة مع حدود للوقت والذاكرة، وبدون وصول للشبكة.',
              style: TextStyle(fontSize: 12),
            ),
            FutureBuilder<List<Judge0Language>>(
              future: _runtimeLanguagesFuture ??= _loadRuntimeLanguageCatalog(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(),
                  );
                }
                if (snapshot.hasError) {
                  return Row(
                    children: [
                      Expanded(
                        child: AcademyUiText(
                          'تعذّر تحميل قائمة المحركات. تحقق من الاتصال أو إعدادات الخادم.',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      IconButton(
                        tooltip: academyUi('إعادة المحاولة'),
                        onPressed: () => setState(
                          () => _runtimeLanguagesFuture = _loadRuntimeLanguageCatalog(),
                        ),
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  );
                }
                final engines = (snapshot.data ?? <Judge0Language>[])
                    .where((language) =>
                        language.name != 'Multi-file program' &&
                        language.name != 'Executable' &&
                        language.name != 'Plain Text')
                    .toList();
                final selectedValue = _selectedRuntimeLanguageId ?? -1;
                final available = engines.any((engine) => engine.id == selectedValue);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: flutter.DropdownButtonFormField<int>(
                    value: available ? selectedValue : -1,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: academyUi('اختيار محرك اللغة'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      flutter.DropdownMenuItem<int>(
                        value: -1,
                        child: flutter.Text(academyUi('تلقائي حسب امتداد الملف')),
                      ),
                      ...engines.map((engine) => flutter.DropdownMenuItem<int>(
                            value: engine.id,
                            child: flutter.Text(engine.name),
                          )),
                    ],
                    onChanged: (value) => setState(
                      () => _selectedRuntimeLanguageId =
                          value == null || value == -1 ? null : value,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _runtimeStdinController,
              minLines: 1,
              maxLines: 3,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: academyUi('مدخلات البرنامج (stdin)'),
                hintText: r'Example: 5\n+\n3',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _fullRuntimeRunning ? null : _runFullRuntime,
              icon: _fullRuntimeRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: AcademyUiText('تشغيل بالمحرك الكامل'),
            ),
            if (_fullRuntimeLanguage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _fullRuntimeLanguage,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64766D)),
              ),
            ],
            if (_fullRuntimeOutput.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF14251F),
                  borderRadius: BorderRadius.circular(12),
                ),
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: SelectableText(
                    _fullRuntimeOutput,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: Color(0xFFB8F0D4),
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 4),
            AcademyUiText(
              'يحتاج تشغيل هذا الكود بمحرك كامل إلى اتصال بالإنترنت. يُرسل الكود وملفات المشروع المساندة إلى خادم التنفيذ الذي تختاره.',
              style: const TextStyle(fontSize: 10, color: Color(0xFF64766D)),
            ),
          ],
        ),
      ),
    );
  }

  void _appendConsole(String value) {
    final next = '$_console$value';
    setState(() => _console = next.length > 50000 ? next.substring(next.length - 50000) : next);
  }

  void _handlePythonEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    switch (event['event']) {
      case 'started':
        setState(() {
          _pythonRunning = true;
          _pythonInputRequest = null;
          _pythonPrompt = '';
        });
        break;
      case 'stdout':
        if (event['run_id'] == _activePythonRun && event['text'] is String) {
          _appendConsole(event['text'] as String);
        }
        break;
      case 'input':
        if (event['run_id'] == _activePythonRun) {
          setState(() {
            _pythonInputRequest = event['request_id'] as String?;
            _pythonPrompt = (event['prompt'] ?? '').toString();
            _showPythonUiPreview = false;
            _showSourceInPhone = false;
          });
        }
        break;
      case 'ui':
        if (event['run_id'] == _activePythonRun && event['ui'] is Map) {
          setState(() {
            _pythonUiPreview = jsonEncode(event['ui']);
            _showPythonUiPreview = true;
            _showSourceInPhone = false;
          });
        }
        break;
      case 'done':
        if (event['run_id'] == _activePythonRun) {
          final message = (event['message'] ?? '').toString();
          setState(() {
            _pythonRunning = false;
            _pythonInputRequest = null;
            _pythonPrompt = '';
          });
          if (message.isNotEmpty) _appendConsole('\n${academyUi(message)}\n');
        }
        break;
    }
  }

  Future<void> _runPython() async {
    if (_pythonRunning) return;
    final source = _controller.text;
    if (source.trim().isEmpty) {
      _message('اكتب كود Python أولاً.');
      return;
    }
    final runId = DateTime.now().microsecondsSinceEpoch.toString();
    setState(() {
      _console = '';
      _showSourceInPhone = false;
      _showPythonUiPreview = false;
      _pythonUiPreview = null;
      _activePythonRun = runId;
      _pythonRunning = true;
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole(academyEnglish.value ? 'Running Python...\n' : 'تشغيل Python...\n');
    try {
      await PythonRuntimeService.instance.runCode(source, runId: runId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _pythonRunning = false);
      _appendConsole(academyEnglish.value ? 'Could not run Python: $error\n' : 'تعذّر تشغيل Python: $error\n');
    }
  }

  Future<void> _submitPythonInput() async {
    final requestId = _pythonInputRequest;
    if (requestId == null) return;
    final value = _pythonInput.text;
    _pythonInput.clear();
    setState(() {
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole('$value\n');
    try {
      await PythonRuntimeService.instance.submitInput(requestId, value);
    } catch (error) {
      _appendConsole(academyEnglish.value ? 'Could not send input: $error\n' : 'تعذّر إرسال الإدخال: $error\n');
    }
  }

  Future<void> _cancelPython() async {
    await PythonRuntimeService.instance.cancel();
    if (mounted) {
      setState(() {
        _pythonRunning = false;
        _pythonInputRequest = null;
      });
    }
  }

  void _adjustIndent({required bool add}) {
    final value = _controller.value;
    final text = value.text;
    final a = value.selection.start.clamp(0, text.length).toInt();
    final b = value.selection.end.clamp(0, text.length).toInt();
    final first = a < b ? a : b;
    final last = a < b ? b : a;
    final lineStart = text.lastIndexOf('\n', first - 1) + 1;
    final nextBreak = text.indexOf('\n', last);
    final blockEnd = nextBreak < 0 ? text.length : nextBreak;
    final changed = text.substring(lineStart, blockEnd).split('\n').map((line) {
      if (add) return '  $line';
      if (line.startsWith('\t')) return line.substring(1);
      if (line.startsWith('  ')) return line.substring(2);
      if (line.startsWith(' ')) return line.substring(1);
      return line;
    }).toList(growable: false);
    final replacement = changed.join('\n');
    final updated = text.replaceRange(lineStart, blockEnd, replacement);
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: lineStart + replacement.length),
    );
  }

  void _duplicateCurrentLine() {
    final text = _controller.text;
    if (text.isEmpty) return;
    final caret = _controller.selection.extentOffset.clamp(0, text.length).toInt();
    final lineStart = text.lastIndexOf('\n', caret - 1) + 1;
    final nextBreak = text.indexOf('\n', caret);
    final lineEnd = nextBreak < 0 ? text.length : nextBreak;
    final line = text.substring(lineStart, lineEnd);
    final insert = '\n$line';
    final updated = text.replaceRange(lineEnd, lineEnd, insert);
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: lineEnd + insert.length),
    );
  }

  Future<void> _showFindReplace() async {
    String find = '';
    String replacement = '';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AcademyUiText('بحث واستبدال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, onChanged: (value) => find = value,
            decoration: InputDecoration(labelText: academyUi('النص المطلوب البحث عنه'))),
          const SizedBox(height: 10),
          TextField(onChanged: (value) => replacement = value,
            decoration: InputDecoration(labelText: academyUi('استبدال بـ'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AcademyUiText('إلغاء')),
          FilledButton(
            onPressed: () {
              if (find.isNotEmpty) {
                final updated = _controller.text.replaceAll(find, replacement);
                _controller.value = TextEditingValue(
                  text: updated,
                  selection: TextSelection.collapsed(offset: updated.length),
                );
              }
              Navigator.pop(dialogContext);
            },
            child: const AcademyUiText('استبدال الكل'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    _message('تم نسخ الكود.');
  }

  void _cleanTrailingSpaces() {
    final updated = _controller.text
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'[ \t]+$'), ''))
        .join('\n');
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
    _message('تم تنظيف الفراغات الزائدة بنهاية الأسطر.');
  }

  String _webDocument() {
    var html = _files['index.html'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.html'))
            .map((entry) => entry.value)
            .firstOrNull ??
        '<!doctype html><html><body><h1>ابدأ مشروعك</h1></body></html>';
    final css = _files.entries
        .where((entry) => entry.key.toLowerCase().endsWith('.css'))
        .map((entry) => entry.value)
        .join('\n');
    final scripts = _files.entries.where((entry) {
      final name = entry.key.toLowerCase();
      return name.endsWith('.js') || name.endsWith('.mjs');
    }).toList();
    if (css.trim().isNotEmpty) {
      final style = '<style>\n$css\n</style>';
      if (RegExp(r'</head\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(
          RegExp(r'</head\s*>', caseSensitive: false),
          '$style\n</head>',
        );
      } else {
        html = '$style\n$html';
      }
    }
    for (final entry in scripts) {
      final scriptType = entry.key.toLowerCase().endsWith('.mjs')
          ? ' type="module"'
          : '';
      final script = '<script$scriptType>\n${entry.value}\n</script>';
      if (RegExp(r'</body\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(
          RegExp(r'</body\s*>', caseSensitive: false),
          '$script\n</body>',
        );
      } else {
        html = '$html\n$script';
      }
    }
    return html;
  }
  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(academyUi(text))));
  }

  String? get _flutterPreviewClassName {
    if (!_selectedFile.toLowerCase().endsWith('.dart')) return null;
    final source = _controller.text;
    final widgetClass = RegExp(
      r'\bclass\s+([A-Za-z_]\w*)\s+extends\s+(?:[A-Za-z_]\w*\.)?(?:StatelessWidget|StatefulWidget)\b',
    ).firstMatch(source);
    if (widgetClass == null) return null;
    final hasBuildMethod = RegExp(
      r'\bWidget\s+build\s*\(\s*BuildContext\b',
    ).hasMatch(source);
    final hasFlutterUi = source.contains('Scaffold(') ||
        source.contains('MaterialApp(') ||
        source.contains('CupertinoApp(') ||
        source.contains('WidgetsApp(');
    return hasBuildMethod && hasFlutterUi ? widgetClass.group(1) : null;
  }

  Widget _flutterPreview() {
    final source = _selectedFile.toLowerCase().endsWith('.dart')
        ? _controller.text
        : (_files['lib/main.dart'] ?? _controller.text);
    final widgetClass = _flutterPreviewClassName;
    if (widgetClass == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: AcademyUiText(
            'لم أتعرف على واجهة Flutter قابلة للمعاينة. استخدم Widget يرث StatelessWidget أو StatefulWidget ويحتوي build مع Scaffold أو MaterialApp.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CompilerWidget(
        packages: {'workspace': {'main.dart': source}},
        library: 'package:workspace/main.dart',
        function: '$widgetClass.',
        args: const {},
      ),
    );
  }

  Widget _editor() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101B18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF29473D)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF1B2B25),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Text(
              _selectedFile,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFFC3D7CE), fontSize: 12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Wrap(spacing: 4, runSpacing: 2, children: [
              IconButton(tooltip: academyUi('بحث واستبدال'), visualDensity: VisualDensity.compact,
                onPressed: _showFindReplace,
                icon: const Icon(Icons.find_replace, color: Color(0xFFC3D7CE), size: 19)),
              IconButton(tooltip: academyUi('نسخ الكود'), visualDensity: VisualDensity.compact,
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('تنظيف الفراغات الزائدة'), visualDensity: VisualDensity.compact,
                onPressed: _cleanTrailingSpaces,
                icon: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('زيادة المسافة البادئة'), visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: true),
                icon: const Icon(Icons.format_indent_increase, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('تقليل المسافة البادئة'), visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: false),
                icon: const Icon(Icons.format_indent_decrease, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('تكرار السطر الحالي'), visualDensity: VisualDensity.compact,
                onPressed: _duplicateCurrentLine,
                icon: const Icon(Icons.content_copy, color: Color(0xFFC3D7CE), size: 18)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text(academyEnglish.value ? '${_controller.text.split('\n').length} lines • ${_controller.text.length} characters' : '${_controller.text.split('\n').length} سطر • ${_controller.text.length} حرف',
                  style: const TextStyle(color: Color(0xFF9DB7AA), fontSize: 10))),
            ]),
          ),
          SizedBox(
            height: 420,
            child: CodeTheme(
              data: CodeThemeData(styles: monokaiSublimeTheme),
              child: CodeField(
                controller: _controller,
                gutterStyle: const GutterStyle(showLineNumbers: true, showFoldingHandles: true, showErrors: true),
                textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fileBar() {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        ..._files.keys.map((path) => ChoiceChip(
              label: Text(path, textDirection: TextDirection.ltr),
              selected: path == _selectedFile,
              onSelected: (_) => _switchFile(path),
            )),
        ActionChip(
          avatar: const Icon(Icons.add, size: 16),
          label: const AcademyUiText('إضافة ملف'),
          onPressed: _addFile,
        ),
      ],
    );
  }

  Widget _deviceFrame({
    required String fileLabel,
    required Widget child,
    String? footer,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 360.0;
        final maxHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 620.0;
        final height = math.min(
          620.0,
          math.max(180.0, maxHeight - 16),
        ).toDouble();
        final width = math.max(
          80.0,
          math.min(maxWidth - 16, math.min(340.0, height * 0.56)),
        ).toDouble();
        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFF17231D),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(
                  color: const Color(0xFF40564D),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: Column(
                  children: [
                    Container(
                      height: 18,
                      color: const Color(0xFF17231D),
                      alignment: Alignment.center,
                      child: Container(
                        width: 58,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF64766D),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Container(
                      height: 32,
                      color: const Color(0xFFF0F5F1),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.code,
                            size: 15,
                            color: Color(0xFF087F5B),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              fileLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF40564D),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: Color(0xFF16A36A),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: Colors.white,
                        child: child,
                      ),
                    ),
                    if (footer != null)
                      Container(
                        width: double.infinity,
                        color: const Color(0xFFF0F5F1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 4,
                        ),
                        child: Text(
                          footer,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF52645C),
                          ),
                        ),
                      ),
                    Container(
                      height: 18,
                      color: const Color(0xFFF0F5F1),
                      alignment: Alignment.center,
                      child: Container(
                        width: 54,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF9AA9A0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sourcePreview() {
    final source = _controller.text;
    return _deviceFrame(
      fileLabel: _selectedFile,
      footer: academyUi('عرض المصدر فقط، وليس تشغيل اللغة'),
      child: source.trim().isEmpty
          ? Center(
              child: AcademyUiText('اكتب كوداً لعرضه داخل الهاتف.'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                source,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.5,
                  color: Color(0xFF173B30),
                ),
              ),
            ),
    );
  }

  Widget _phonePreviewModeBar() {
    final showSource = _showSourceInPhone;
    final showApp = !showSource && _showPythonUiPreview;
    final showOutput = !showSource && !showApp;

    Widget modeButton(
      String label,
      bool selected,
      VoidCallback onPressed,
    ) {
      final key = ValueKey<String>('preview-mode-$label');
      final child = flutter.Text(
        academyUi(label),
        style: const flutter.TextStyle(fontSize: 11),
      );
      if (selected) {
        return flutter.FilledButton(
          key: key,
          onPressed: null,
          style: flutter.FilledButton.styleFrom(
            backgroundColor: const flutter.Color(0xFF087F5B),
            foregroundColor: const flutter.Color(0xFFFFFFFF),
            padding: const flutter.EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          child: child,
        );
      }
      return flutter.OutlinedButton(
        key: key,
        onPressed: onPressed,
        style: flutter.OutlinedButton.styleFrom(
          foregroundColor: const flutter.Color(0xFF40564D),
          padding: const flutter.EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          side: const flutter.BorderSide(color: flutter.Color(0xFFB7C7BE)),
        ),
        child: child,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          modeButton('الكود المباشر', showSource, () {
            setState(() {
              _showSourceInPhone = true;
              _showPythonUiPreview = false;
            });
          }),
          modeButton('التشغيل والمعاينة', showOutput, () {
            setState(() {
              _showSourceInPhone = false;
              _showPythonUiPreview = false;
            });
          }),
          if (_pythonUiPreview != null)
            modeButton('واجهة التطبيق', showApp, () {
              setState(() {
                _showSourceInPhone = false;
                _showPythonUiPreview = true;
              });
            }),
        ],
      ),
    );
  }

  Widget _phoneSourceBody() {
    final source = _controller.text;
    return ColoredBox(
      color: const Color(0xFFF8FBF9),
      child: source.trim().isEmpty
          ? Center(child: AcademyUiText('اكتب كوداً ليظهر هنا مباشرة.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                source,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.5,
                  color: Color(0xFF173B30),
                ),
              ),
            ),
    );
  }

  MapEntry<String, String>? get _universalPreviewFile {
    for (final entry in _files.entries) {
      final name = entry.key.split('/').last.toLowerCase();
      if (name == 'app.preview.json' || name.endsWith('.academyui.json')) {
        return entry;
      }
    }
    return null;
  }

  Widget _previewPane() {
    if (_selectedFile.toLowerCase().endsWith('.py') &&
        _pythonUiPreview != null &&
        _showPythonUiPreview) {
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('واجهة Python عبر أدوات الواجهة التعليمية'),
        child: UniversalAppPreview(source: _pythonUiPreview!),
      );
    }
    if (_showFlutter || _flutterPreviewClassName != null) {
      return _deviceFrame(
        fileLabel: _selectedFile.toLowerCase().endsWith('.dart')
            ? _selectedFile
            : 'lib/main.dart',
        footer: academyUi('معاينة Flutter المباشرة ضمن المكتبات المدعومة'),
        child: _flutterPreview(),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.dart')) {
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('مشغّل Dart محدود الصلاحيات'),
        child: Column(
          children: [

            Expanded(
              child: _showSourceInPhone
                  ? _phoneSourceBody()
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
              const AcademyUiText(
                'مشغّل Dart محدود الصلاحيات',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
              const SizedBox(height: 7),
              const AcademyUiText(
                'يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.',
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _runDart,
                icon: const Icon(Icons.play_arrow),
                label: const AcademyUiText('تشغيل Dart'),
              ),
              if (_console.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14251F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      _console,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Color(0xFFB8F0D4),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.py')) {
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('مشغّل Python التعليمي'),
        child: Column(
          children: [
            Expanded(
              child: _showSourceInPhone
                  ? _phoneSourceBody()
                  : _showPythonUiPreview && _pythonUiPreview != null
                      ? UniversalAppPreview(source: _pythonUiPreview!)
                      : Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
              Row(
                children: [
                  const Expanded(
                    child: AcademyUiText(
                      'مشغّل Python التعليمي',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    tooltip: academyUi('مسح المخرجات'),
                    onPressed: () => setState(() => _console = ''),
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
                ],
              ),
              const AcademyUiText(
                'يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.',
                style: TextStyle(fontSize: 11, height: 1.45),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    key: const ValueKey<String>('python-run-button'),
                    onPressed: _pythonRunning ? null : _runPython,
                    icon: const Icon(Icons.play_arrow),
                    label: const AcademyUiText('تشغيل'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pythonRunning ? _cancelPython : null,
                    icon: const Icon(Icons.stop),
                    label: const AcademyUiText('إيقاف'),
                  ),
                ],
              ),
              if (_pythonInputRequest != null) ...[
                const SizedBox(height: 8),
                Text(
                  _pythonPrompt.isEmpty
                      ? academyUi('أدخل قيمة:')
                      : _pythonPrompt,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pythonInput,
                        textDirection: TextDirection.ltr,
                        onSubmitted: (_) => _submitPythonInput(),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: academyUi('اكتب الإدخال هنا'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _submitPythonInput,
                      icon: const Icon(
                        Icons.send,
                        color: Color(0xFF087F5B),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14251F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      _console.isEmpty
                          ? 'ستظهر مخرجات البرنامج هنا.'
                          : _console,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Color(0xFFB8F0D4),
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      );
    }
    final path = _selectedFile.toLowerCase();
    final isWebSource = path.endsWith('.html') ||
        path.endsWith('.htm') ||
        path.endsWith('.css') ||
        path.endsWith('.js') ||
        path.endsWith('.mjs');
    if (isWebSource) {
      final document = _webDocument();
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('معاينة مباشرة'),
        child: widget.useNativePreview
            ? LiveWebPreview(source: document)
            : SafeHtmlPreview(source: document),
      );
    }

    final universalFile = _universalPreviewFile;
    if (universalFile != null) {
      return _deviceFrame(
        fileLabel: universalFile.key,
        footer: academyUi('مخطط واجهة موحد؛ لا يشغّل ملفات اللغة الأخرى'),
        child: UniversalAppPreview(source: universalFile.value),
      );
    }
    return _sourcePreview();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pythonSubscription?.cancel();
    if (_pythonRunning) {
      // Do not leave the Python worker waiting for input after this screen closes.
      unawaited(
        PythonRuntimeService.instance.cancel().catchError((Object _) {}),
      );
    }
    _pythonInput.dispose();
    _runtimeStdinController.dispose();
    if (!_loading) {
      // Save the latest editor buffer before disposing the controller.
      // Existing project storage key and JSON schema remain unchanged.
      _files[_selectedFile] = _controller.text;
      unawaited(_saveCurrent());
      _controller.removeListener(_onChanged);
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_projectName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: academyUi('مكتبة المشاريع'), onPressed: _openLibrary, icon: const Icon(Icons.folder_open)),
            IconButton(tooltip: academyUi('حفظ'), onPressed: _saveCurrent, icon: const Icon(Icons.save_outlined)),
            IconButton(tooltip: academyUi('إعداد محرك اللغات'), onPressed: _openRuntimeSettings, icon: const Icon(Icons.memory)),
            IconButton(tooltip: academyUi('تصدير'), onPressed: _exportProject, icon: const Icon(Icons.ios_share)),
            IconButton(tooltip: academyUi('مشروع جديد'), onPressed: _newProject, icon: const Icon(Icons.add_box_outlined)),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 800;
            final editor = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _fileBar(),
                const SizedBox(height: 10),
                flutter.Localizations.override(
                  context: context,
                  locale: const flutter.Locale('ar'),
                  delegates: const [
                    // The embedded CodeField uses Flutter's MaterialLocalizations, not material_ui's replacement.
                    // ignore: deprecated_member_use
                    flutter_localizations.GlobalMaterialLocalizations.delegate,
                    flutter_localizations.GlobalWidgetsLocalizations.delegate,
                  ],
                  child: flutter.Material(color: Colors.transparent, child: _editor()),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(onPressed: _addFlutterTemplate, icon: const Icon(Icons.phone_android), label: const AcademyUiText('قالب Flutter')),
                    if (_selectedFile.toLowerCase().endsWith('.py'))
                      OutlinedButton.icon(onPressed: _insertPythonUiTemplate, icon: const Icon(Icons.phone_android_outlined), label: const AcademyUiText('قالب واجهة Python')),
                    OutlinedButton.icon(onPressed: _addUniversalPreviewTemplate, icon: const Icon(Icons.dashboard_customize_outlined), label: const AcademyUiText('قالب واجهة موحد')),
                    OutlinedButton.icon(onPressed: _deleteFile, icon: const Icon(Icons.delete_outline), label: const AcademyUiText('حذف الملف')),
                  ],
                ),
                if (Judge0RuntimeService.supportsFile(_selectedFile)) ...[
                  const SizedBox(height: 10),
                  _fullRuntimePanel(),
                ],
              ],
            );
            final preview = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: AcademyUiText('المعاينة فقط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (_files.containsKey('lib/main.dart'))
                      TextButton(onPressed: () => setState(() => _showFlutter = true), child: const Text('Flutter')),
                    TextButton(onPressed: () => setState(() => _showFlutter = false), child: const AcademyUiText('ويب')),
                  ],
                ),
                const SizedBox(height: 4),
                const AcademyUiText('هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.', style: TextStyle(fontSize: 11, color: Color(0xFF64766D))),
                if ((_selectedFile.toLowerCase().endsWith('.py') ||
                        _selectedFile.toLowerCase().endsWith('.dart')) &&
                    !_showFlutter &&
                    _flutterPreviewClassName == null)
                  _phonePreviewModeBar(),
                const SizedBox(height: 8),
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: _previewPane(),
                  ),
                ),
              ],
            );
            return Padding(
              padding: const EdgeInsets.all(14),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 6, child: editor),
                        const SizedBox(width: 14),
                        Expanded(flex: 5, child: preview),
                      ],
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          editor,
                          const SizedBox(height: 18),
                          SizedBox(height: 430, child: preview),
                        ],
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}
,
      caseSensitive: false,
    ).hasMatch(normalized);
    if (!valid ||
        normalized.startsWith('/') ||
        normalized.split('/').contains('..')) {
      _message('اسم الملف غير صالح. استخدم امتداد html أو css أو js أو dart أو py.');
      return;
    }
    if (_files.containsKey(normalized)) {
      _message('هذا الملف موجود بالفعل.');
      return;
    }
    _files[normalized] = '';
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = normalized;
      _controller = _makeController(normalized, '')..addListener(_onChanged);
      _showFlutter = false;
      _showSourceInPhone = true;
    });
    await _saveCurrent();
  }

  Future<void> _insertPythonUiTemplate() async {
    if (!_selectedFile.toLowerCase().endsWith('.py')) {
      _message('اختر ملف Python أولاً.');
      return;
    }
    if (_controller.text.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const AcademyUiText('استبدال كود Python؟'),
          content: const AcademyUiText('الملف يحتوي على كود. هل تريد استبداله بقالب واجهة Python؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AcademyUiText('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const AcademyUiText('استبدال'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    const template = '''screen = ui_app(
    "Kivo",
    ui_column(
        ui_text("Welcome to Kivo", size=26, bold=True),
        ui_text("Sign in to continue"),
        ui_input("Email address", "name@example.com"),
        ui_input("Password", "Enter your password"),
        ui_button("Create Account"),
        ui_button("Log In", variant="outlined"),
    ),
    direction="ltr",
)
''';
    _controller.value = TextEditingValue(
      text: template,
      selection: TextSelection.collapsed(offset: template.length),
    );
    setState(() {
      _pythonUiPreview = null;
      _showPythonUiPreview = false;
      _showSourceInPhone = true;
    });
    await _saveCurrent();
  }

  Future<void> _addUniversalPreviewTemplate() async {
    const path = 'app.preview.json';
    const template = '''{
  "title": "Kivo",
  "direction": "ltr",
  "background": "#F4F6F3",
  "body": {
    "type": "column",
    "spacing": 16,
    "children": [
      { "type": "icon", "name": "person", "size": 54, "color": "#087F5B" },
      { "type": "text", "text": "Welcome to Kivo", "size": 25, "bold": true, "color": "#17231D" },
      { "type": "text", "text": "Create an account to get started.", "size": 14, "color": "#52645C" },
      { "type": "input", "label": "Email address", "placeholder": "name@example.com" },
      { "type": "input", "label": "Password", "placeholder": "Enter your password" },
      { "type": "button", "text": "Create Account", "variant": "primary", "action": "Create Account" },
      { "type": "button", "text": "Log In", "variant": "outlined", "action": "Log In" }
    ]
  }
}''';
    if (_files.containsKey(path)) {
      _switchFile(path);
      _message('قالب المعاينة موجود بالفعل؛ تم فتحه.');
      return;
    }
    _files[path] = template;
    _switchFile(path);
    await _saveCurrent();
  }

  Future<void> _addFlutterTemplate() async {
    const path = 'lib/main.dart';
    final existing = _files[path];
    if (existing != null && existing.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const AcademyUiText('استبدال الملف؟'),
          content: const AcademyUiText(
            'هذا الملف يحتوي على كود محفوظ. هل تريد استبداله بقالب Flutter جديد؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const AcademyUiText('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const AcademyUiText('استبدال'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    _files[path] = '''import 'package:flutter/material.dart';

class AcademyPreview extends StatelessWidget {
  const AcademyPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('تطبيقي الأول')),
        body: Center(
          child: ElevatedButton(
            onPressed: () {},
            child: const Text('مرحباً بك'),
          ),
        ),
      ),
    );
  }
}''';
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = path;
      _controller = _makeController(path, _files[path]!)
        ..addListener(_onChanged);
      _showFlutter = true;
      _showSourceInPhone = false;
    });
    await _saveCurrent();
  }

  Future<void> _deleteFile() async {
    if (_files.length <= 1) {
      _message('لا يمكن حذف آخر ملف في المشروع.');
      return;
    }
    _files.remove(_selectedFile);
    final next = _files.keys.first;
    _controller.removeListener(_onChanged);
    _controller.dispose();
    setState(() {
      _selectedFile = next;
      _controller = _makeController(next, _files[next]!)
        ..addListener(_onChanged);
      _showFlutter = false;
    });
    await _saveCurrent();
  }

  Future<void> _exportProject() async {
    await _saveCurrent();
    await Clipboard.setData(ClipboardData(text: jsonEncode(_snapshot())));
    _message('تم نسخ نسخة المشروع كاملة بصيغة JSON.');
  }

  void _runDart() {
    if (!_selectedFile.toLowerCase().endsWith('.dart')) {
      _message('اختر ملف Dart أولاً.');
      return;
    }
    setState(() {
      _console = 'جارٍ تشغيل Dart...';
      _showSourceInPhone = false;
    });
    final source = _controller.text;
    Future<void>(() {
      final result = executeDartProgram(source);
      if (!mounted) return;
      setState(() => _console = result.output);
    });
  }

  Future<Judge0RuntimeService> _configuredRuntime() async {
    final prefs = await SharedPreferences.getInstance();
    final endpoint = prefs.getString('academy_judge0_endpoint') ??
        Judge0RuntimeService.defaultEndpoint;
    final token = prefs.getString('academy_judge0_token') ?? '';
    return Judge0RuntimeService(baseUrl: endpoint, authToken: token);
  }

  Future<void> _runFullRuntime() async {
    if (_fullRuntimeRunning) return;
    if (!Judge0RuntimeService.supportsFile(_selectedFile)) {
      _message('لا يوجد محرك متاح لهذا الامتداد في خادم التنفيذ المختار.');
      return;
    }
    final source = _controller.text;
    if (source.trim().isEmpty) {
      _message('اكتب الكود أولاً.');
      return;
    }
    if (_selectedFile.toLowerCase().endsWith('.dart') &&
        RegExp(r'''package:flutter/''').hasMatch(source)) {
      _message('مشروع Flutter يحتاج حزمة Flutter SDK وبناء تطبيق، وليس مشغّل Dart النصي. استخدم معاينة Flutter الحالية لهذا المثال.');
      return;
    }
    setState(() {
      _fullRuntimeRunning = true;
      _fullRuntimeOutput = academyUi('جارٍ إرسال البرنامج إلى محرك التنفيذ...');
      _fullRuntimeLanguage = '';
    });
    Judge0RuntimeService? runtime;
    try {
      runtime = await _configuredRuntime();
      final result = await runtime.run(
        fileName: _selectedFile,
        projectFiles: Map<String, String>.from(_files)..[_selectedFile] = source,
        stdin: _runtimeStdinController.text,
      );
      if (!mounted) return;
      setState(() {
        _fullRuntimeRunning = false;
        _fullRuntimeOutput = result.output;
        _fullRuntimeLanguage = result.language + ' ' + result.version;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _fullRuntimeRunning = false;
        _fullRuntimeOutput = academyUi('تعذّر تشغيل البرنامج:') + '\n' + error.toString();
        _fullRuntimeLanguage = '';
      });
    } finally {
      runtime?.close();
    }
  }

  Future<void> _openRuntimeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final endpointController = TextEditingController(
      text: prefs.getString('academy_judge0_endpoint') ??
          Judge0RuntimeService.defaultEndpoint,
    );
    final tokenController = TextEditingController(
      text: prefs.getString('academy_judge0_token') ?? '',
    );
    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: AcademyUiText('إعداد محرك اللغات'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: endpointController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: academyUi('رابط محرك التنفيذ (Judge0)'),
                    hintText: Judge0RuntimeService.defaultEndpoint,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tokenController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: academyUi('مفتاح المصادقة (اختياري)'),
                  ),
                ),
                const SizedBox(height: 8),
                AcademyUiText('يُرسل الكود وملفات المشروع المساندة إلى خادم التنفيذ الذي تختاره. لا تضع كلمات مرور أو مفاتيح خاصة داخل مشاريع التدريب.'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: AcademyUiText('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: AcademyUiText('حفظ الإعدادات'),
            ),
          ],
        ),
      );
      if (save != true || !mounted) return;
      final endpoint = endpointController.text.trim();
      final uri = Uri.tryParse(endpoint);
      if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
        _message('أدخل رابط HTTPS صحيحاً لمحرك التنفيذ.');
        return;
      }
      await prefs.setString('academy_judge0_endpoint', endpoint);
      await prefs.setString('academy_judge0_token', tokenController.text.trim());
      _message('إعدادات محرك التنفيذ محفوظة.');
    } finally {
      endpointController.dispose();
      tokenController.dispose();
    }
  }

  Widget _fullRuntimePanel() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.memory, color: Color(0xFF087F5B)),
                const SizedBox(width: 8),
                Expanded(
                  child: AcademyUiText(
                    'محرك تشغيل كامل عبر الإنترنت',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: academyUi('إعداد محرك اللغات'),
                  onPressed: _openRuntimeSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const AcademyUiText(
              'يُشغّل البرنامج في بيئة معزولة مع حدود للوقت والذاكرة، وبدون وصول للشبكة.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _runtimeStdinController,
              minLines: 1,
              maxLines: 3,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: academyUi('مدخلات البرنامج (stdin)'),
                hintText: r'Example: 5\n+\n3',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _fullRuntimeRunning ? null : _runFullRuntime,
              icon: _fullRuntimeRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: AcademyUiText('تشغيل بالمحرك الكامل'),
            ),
            if (_fullRuntimeLanguage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _fullRuntimeLanguage,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64766D)),
              ),
            ],
            if (_fullRuntimeOutput.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF14251F),
                  borderRadius: BorderRadius.circular(12),
                ),
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: SelectableText(
                    _fullRuntimeOutput,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: Color(0xFFB8F0D4),
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 4),
            AcademyUiText(
              'يحتاج تشغيل هذا الكود بمحرك كامل إلى اتصال بالإنترنت. يُرسل الكود وملفات المشروع المساندة إلى خادم التنفيذ الذي تختاره.',
              style: const TextStyle(fontSize: 10, color: Color(0xFF64766D)),
            ),
          ],
        ),
      ),
    );
  }

  void _appendConsole(String value) {
    final next = '$_console$value';
    setState(() => _console = next.length > 50000 ? next.substring(next.length - 50000) : next);
  }

  void _handlePythonEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    switch (event['event']) {
      case 'started':
        setState(() {
          _pythonRunning = true;
          _pythonInputRequest = null;
          _pythonPrompt = '';
        });
        break;
      case 'stdout':
        if (event['run_id'] == _activePythonRun && event['text'] is String) {
          _appendConsole(event['text'] as String);
        }
        break;
      case 'input':
        if (event['run_id'] == _activePythonRun) {
          setState(() {
            _pythonInputRequest = event['request_id'] as String?;
            _pythonPrompt = (event['prompt'] ?? '').toString();
            _showPythonUiPreview = false;
            _showSourceInPhone = false;
          });
        }
        break;
      case 'ui':
        if (event['run_id'] == _activePythonRun && event['ui'] is Map) {
          setState(() {
            _pythonUiPreview = jsonEncode(event['ui']);
            _showPythonUiPreview = true;
            _showSourceInPhone = false;
          });
        }
        break;
      case 'done':
        if (event['run_id'] == _activePythonRun) {
          final message = (event['message'] ?? '').toString();
          setState(() {
            _pythonRunning = false;
            _pythonInputRequest = null;
            _pythonPrompt = '';
          });
          if (message.isNotEmpty) _appendConsole('\n${academyUi(message)}\n');
        }
        break;
    }
  }

  Future<void> _runPython() async {
    if (_pythonRunning) return;
    final source = _controller.text;
    if (source.trim().isEmpty) {
      _message('اكتب كود Python أولاً.');
      return;
    }
    final runId = DateTime.now().microsecondsSinceEpoch.toString();
    setState(() {
      _console = '';
      _showSourceInPhone = false;
      _showPythonUiPreview = false;
      _pythonUiPreview = null;
      _activePythonRun = runId;
      _pythonRunning = true;
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole(academyEnglish.value ? 'Running Python...\n' : 'تشغيل Python...\n');
    try {
      await PythonRuntimeService.instance.runCode(source, runId: runId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _pythonRunning = false);
      _appendConsole(academyEnglish.value ? 'Could not run Python: $error\n' : 'تعذّر تشغيل Python: $error\n');
    }
  }

  Future<void> _submitPythonInput() async {
    final requestId = _pythonInputRequest;
    if (requestId == null) return;
    final value = _pythonInput.text;
    _pythonInput.clear();
    setState(() {
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole('$value\n');
    try {
      await PythonRuntimeService.instance.submitInput(requestId, value);
    } catch (error) {
      _appendConsole(academyEnglish.value ? 'Could not send input: $error\n' : 'تعذّر إرسال الإدخال: $error\n');
    }
  }

  Future<void> _cancelPython() async {
    await PythonRuntimeService.instance.cancel();
    if (mounted) {
      setState(() {
        _pythonRunning = false;
        _pythonInputRequest = null;
      });
    }
  }

  void _adjustIndent({required bool add}) {
    final value = _controller.value;
    final text = value.text;
    final a = value.selection.start.clamp(0, text.length).toInt();
    final b = value.selection.end.clamp(0, text.length).toInt();
    final first = a < b ? a : b;
    final last = a < b ? b : a;
    final lineStart = text.lastIndexOf('\n', first - 1) + 1;
    final nextBreak = text.indexOf('\n', last);
    final blockEnd = nextBreak < 0 ? text.length : nextBreak;
    final changed = text.substring(lineStart, blockEnd).split('\n').map((line) {
      if (add) return '  $line';
      if (line.startsWith('\t')) return line.substring(1);
      if (line.startsWith('  ')) return line.substring(2);
      if (line.startsWith(' ')) return line.substring(1);
      return line;
    }).toList(growable: false);
    final replacement = changed.join('\n');
    final updated = text.replaceRange(lineStart, blockEnd, replacement);
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: lineStart + replacement.length),
    );
  }

  void _duplicateCurrentLine() {
    final text = _controller.text;
    if (text.isEmpty) return;
    final caret = _controller.selection.extentOffset.clamp(0, text.length).toInt();
    final lineStart = text.lastIndexOf('\n', caret - 1) + 1;
    final nextBreak = text.indexOf('\n', caret);
    final lineEnd = nextBreak < 0 ? text.length : nextBreak;
    final line = text.substring(lineStart, lineEnd);
    final insert = '\n$line';
    final updated = text.replaceRange(lineEnd, lineEnd, insert);
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: lineEnd + insert.length),
    );
  }

  Future<void> _showFindReplace() async {
    String find = '';
    String replacement = '';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AcademyUiText('بحث واستبدال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, onChanged: (value) => find = value,
            decoration: InputDecoration(labelText: academyUi('النص المطلوب البحث عنه'))),
          const SizedBox(height: 10),
          TextField(onChanged: (value) => replacement = value,
            decoration: InputDecoration(labelText: academyUi('استبدال بـ'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AcademyUiText('إلغاء')),
          FilledButton(
            onPressed: () {
              if (find.isNotEmpty) {
                final updated = _controller.text.replaceAll(find, replacement);
                _controller.value = TextEditingValue(
                  text: updated,
                  selection: TextSelection.collapsed(offset: updated.length),
                );
              }
              Navigator.pop(dialogContext);
            },
            child: const AcademyUiText('استبدال الكل'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    _message('تم نسخ الكود.');
  }

  void _cleanTrailingSpaces() {
    final updated = _controller.text
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'[ \t]+$'), ''))
        .join('\n');
    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
    _message('تم تنظيف الفراغات الزائدة بنهاية الأسطر.');
  }

  String _webDocument() {
    var html = _files['index.html'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.html'))
            .map((entry) => entry.value)
            .firstOrNull ??
        '<!doctype html><html><body><h1>ابدأ مشروعك</h1></body></html>';
    final css = _files.entries
        .where((entry) => entry.key.toLowerCase().endsWith('.css'))
        .map((entry) => entry.value)
        .join('\n');
    final scripts = _files.entries.where((entry) {
      final name = entry.key.toLowerCase();
      return name.endsWith('.js') || name.endsWith('.mjs');
    }).toList();
    if (css.trim().isNotEmpty) {
      final style = '<style>\n$css\n</style>';
      if (RegExp(r'</head\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(
          RegExp(r'</head\s*>', caseSensitive: false),
          '$style\n</head>',
        );
      } else {
        html = '$style\n$html';
      }
    }
    for (final entry in scripts) {
      final scriptType = entry.key.toLowerCase().endsWith('.mjs')
          ? ' type="module"'
          : '';
      final script = '<script$scriptType>\n${entry.value}\n</script>';
      if (RegExp(r'</body\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(
          RegExp(r'</body\s*>', caseSensitive: false),
          '$script\n</body>',
        );
      } else {
        html = '$html\n$script';
      }
    }
    return html;
  }
  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(academyUi(text))));
  }

  String? get _flutterPreviewClassName {
    if (!_selectedFile.toLowerCase().endsWith('.dart')) return null;
    final source = _controller.text;
    final widgetClass = RegExp(
      r'\bclass\s+([A-Za-z_]\w*)\s+extends\s+(?:[A-Za-z_]\w*\.)?(?:StatelessWidget|StatefulWidget)\b',
    ).firstMatch(source);
    if (widgetClass == null) return null;
    final hasBuildMethod = RegExp(
      r'\bWidget\s+build\s*\(\s*BuildContext\b',
    ).hasMatch(source);
    final hasFlutterUi = source.contains('Scaffold(') ||
        source.contains('MaterialApp(') ||
        source.contains('CupertinoApp(') ||
        source.contains('WidgetsApp(');
    return hasBuildMethod && hasFlutterUi ? widgetClass.group(1) : null;
  }

  Widget _flutterPreview() {
    final source = _selectedFile.toLowerCase().endsWith('.dart')
        ? _controller.text
        : (_files['lib/main.dart'] ?? _controller.text);
    final widgetClass = _flutterPreviewClassName;
    if (widgetClass == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: AcademyUiText(
            'لم أتعرف على واجهة Flutter قابلة للمعاينة. استخدم Widget يرث StatelessWidget أو StatefulWidget ويحتوي build مع Scaffold أو MaterialApp.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CompilerWidget(
        packages: {'workspace': {'main.dart': source}},
        library: 'package:workspace/main.dart',
        function: '$widgetClass.',
        args: const {},
      ),
    );
  }

  Widget _editor() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101B18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF29473D)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF1B2B25),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Text(
              _selectedFile,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFFC3D7CE), fontSize: 12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Wrap(spacing: 4, runSpacing: 2, children: [
              IconButton(tooltip: academyUi('بحث واستبدال'), visualDensity: VisualDensity.compact,
                onPressed: _showFindReplace,
                icon: const Icon(Icons.find_replace, color: Color(0xFFC3D7CE), size: 19)),
              IconButton(tooltip: academyUi('نسخ الكود'), visualDensity: VisualDensity.compact,
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('تنظيف الفراغات الزائدة'), visualDensity: VisualDensity.compact,
                onPressed: _cleanTrailingSpaces,
                icon: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('زيادة المسافة البادئة'), visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: true),
                icon: const Icon(Icons.format_indent_increase, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('تقليل المسافة البادئة'), visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: false),
                icon: const Icon(Icons.format_indent_decrease, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: academyUi('تكرار السطر الحالي'), visualDensity: VisualDensity.compact,
                onPressed: _duplicateCurrentLine,
                icon: const Icon(Icons.content_copy, color: Color(0xFFC3D7CE), size: 18)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text(academyEnglish.value ? '${_controller.text.split('\n').length} lines • ${_controller.text.length} characters' : '${_controller.text.split('\n').length} سطر • ${_controller.text.length} حرف',
                  style: const TextStyle(color: Color(0xFF9DB7AA), fontSize: 10))),
            ]),
          ),
          SizedBox(
            height: 420,
            child: CodeTheme(
              data: CodeThemeData(styles: monokaiSublimeTheme),
              child: CodeField(
                controller: _controller,
                gutterStyle: const GutterStyle(showLineNumbers: true, showFoldingHandles: true, showErrors: true),
                textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fileBar() {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        ..._files.keys.map((path) => ChoiceChip(
              label: Text(path, textDirection: TextDirection.ltr),
              selected: path == _selectedFile,
              onSelected: (_) => _switchFile(path),
            )),
        ActionChip(
          avatar: const Icon(Icons.add, size: 16),
          label: const AcademyUiText('إضافة ملف'),
          onPressed: _addFile,
        ),
      ],
    );
  }

  Widget _deviceFrame({
    required String fileLabel,
    required Widget child,
    String? footer,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 360.0;
        final maxHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 620.0;
        final height = math.min(
          620.0,
          math.max(180.0, maxHeight - 16),
        ).toDouble();
        final width = math.max(
          80.0,
          math.min(maxWidth - 16, math.min(340.0, height * 0.56)),
        ).toDouble();
        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFF17231D),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(
                  color: const Color(0xFF40564D),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: Column(
                  children: [
                    Container(
                      height: 18,
                      color: const Color(0xFF17231D),
                      alignment: Alignment.center,
                      child: Container(
                        width: 58,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF64766D),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Container(
                      height: 32,
                      color: const Color(0xFFF0F5F1),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.code,
                            size: 15,
                            color: Color(0xFF087F5B),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              fileLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF40564D),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: Color(0xFF16A36A),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: Colors.white,
                        child: child,
                      ),
                    ),
                    if (footer != null)
                      Container(
                        width: double.infinity,
                        color: const Color(0xFFF0F5F1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 4,
                        ),
                        child: Text(
                          footer,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF52645C),
                          ),
                        ),
                      ),
                    Container(
                      height: 18,
                      color: const Color(0xFFF0F5F1),
                      alignment: Alignment.center,
                      child: Container(
                        width: 54,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF9AA9A0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sourcePreview() {
    final source = _controller.text;
    return _deviceFrame(
      fileLabel: _selectedFile,
      footer: academyUi('عرض المصدر فقط، وليس تشغيل اللغة'),
      child: source.trim().isEmpty
          ? Center(
              child: AcademyUiText('اكتب كوداً لعرضه داخل الهاتف.'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                source,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.5,
                  color: Color(0xFF173B30),
                ),
              ),
            ),
    );
  }

  Widget _phonePreviewModeBar() {
    final showSource = _showSourceInPhone;
    final showApp = !showSource && _showPythonUiPreview;
    final showOutput = !showSource && !showApp;

    Widget modeButton(
      String label,
      bool selected,
      VoidCallback onPressed,
    ) {
      final key = ValueKey<String>('preview-mode-$label');
      final child = flutter.Text(
        academyUi(label),
        style: const flutter.TextStyle(fontSize: 11),
      );
      if (selected) {
        return flutter.FilledButton(
          key: key,
          onPressed: null,
          style: flutter.FilledButton.styleFrom(
            backgroundColor: const flutter.Color(0xFF087F5B),
            foregroundColor: const flutter.Color(0xFFFFFFFF),
            padding: const flutter.EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          child: child,
        );
      }
      return flutter.OutlinedButton(
        key: key,
        onPressed: onPressed,
        style: flutter.OutlinedButton.styleFrom(
          foregroundColor: const flutter.Color(0xFF40564D),
          padding: const flutter.EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          side: const flutter.BorderSide(color: flutter.Color(0xFFB7C7BE)),
        ),
        child: child,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          modeButton('الكود المباشر', showSource, () {
            setState(() {
              _showSourceInPhone = true;
              _showPythonUiPreview = false;
            });
          }),
          modeButton('التشغيل والمعاينة', showOutput, () {
            setState(() {
              _showSourceInPhone = false;
              _showPythonUiPreview = false;
            });
          }),
          if (_pythonUiPreview != null)
            modeButton('واجهة التطبيق', showApp, () {
              setState(() {
                _showSourceInPhone = false;
                _showPythonUiPreview = true;
              });
            }),
        ],
      ),
    );
  }

  Widget _phoneSourceBody() {
    final source = _controller.text;
    return ColoredBox(
      color: const Color(0xFFF8FBF9),
      child: source.trim().isEmpty
          ? Center(child: AcademyUiText('اكتب كوداً ليظهر هنا مباشرة.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                source,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.5,
                  color: Color(0xFF173B30),
                ),
              ),
            ),
    );
  }

  MapEntry<String, String>? get _universalPreviewFile {
    for (final entry in _files.entries) {
      final name = entry.key.split('/').last.toLowerCase();
      if (name == 'app.preview.json' || name.endsWith('.academyui.json')) {
        return entry;
      }
    }
    return null;
  }

  Widget _previewPane() {
    if (_selectedFile.toLowerCase().endsWith('.py') &&
        _pythonUiPreview != null &&
        _showPythonUiPreview) {
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('واجهة Python عبر أدوات الواجهة التعليمية'),
        child: UniversalAppPreview(source: _pythonUiPreview!),
      );
    }
    if (_showFlutter || _flutterPreviewClassName != null) {
      return _deviceFrame(
        fileLabel: _selectedFile.toLowerCase().endsWith('.dart')
            ? _selectedFile
            : 'lib/main.dart',
        footer: academyUi('معاينة Flutter المباشرة ضمن المكتبات المدعومة'),
        child: _flutterPreview(),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.dart')) {
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('مشغّل Dart محدود الصلاحيات'),
        child: Column(
          children: [

            Expanded(
              child: _showSourceInPhone
                  ? _phoneSourceBody()
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
              const AcademyUiText(
                'مشغّل Dart محدود الصلاحيات',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
              const SizedBox(height: 7),
              const AcademyUiText(
                'يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.',
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _runDart,
                icon: const Icon(Icons.play_arrow),
                label: const AcademyUiText('تشغيل Dart'),
              ),
              if (_console.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14251F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      _console,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Color(0xFFB8F0D4),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.py')) {
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('مشغّل Python التعليمي'),
        child: Column(
          children: [
            Expanded(
              child: _showSourceInPhone
                  ? _phoneSourceBody()
                  : _showPythonUiPreview && _pythonUiPreview != null
                      ? UniversalAppPreview(source: _pythonUiPreview!)
                      : Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
              Row(
                children: [
                  const Expanded(
                    child: AcademyUiText(
                      'مشغّل Python التعليمي',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    tooltip: academyUi('مسح المخرجات'),
                    onPressed: () => setState(() => _console = ''),
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
                ],
              ),
              const AcademyUiText(
                'يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.',
                style: TextStyle(fontSize: 11, height: 1.45),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    key: const ValueKey<String>('python-run-button'),
                    onPressed: _pythonRunning ? null : _runPython,
                    icon: const Icon(Icons.play_arrow),
                    label: const AcademyUiText('تشغيل'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pythonRunning ? _cancelPython : null,
                    icon: const Icon(Icons.stop),
                    label: const AcademyUiText('إيقاف'),
                  ),
                ],
              ),
              if (_pythonInputRequest != null) ...[
                const SizedBox(height: 8),
                Text(
                  _pythonPrompt.isEmpty
                      ? academyUi('أدخل قيمة:')
                      : _pythonPrompt,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pythonInput,
                        textDirection: TextDirection.ltr,
                        onSubmitted: (_) => _submitPythonInput(),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: academyUi('اكتب الإدخال هنا'),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _submitPythonInput,
                      icon: const Icon(
                        Icons.send,
                        color: Color(0xFF087F5B),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14251F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      _console.isEmpty
                          ? 'ستظهر مخرجات البرنامج هنا.'
                          : _console,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Color(0xFFB8F0D4),
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      );
    }
    final path = _selectedFile.toLowerCase();
    final isWebSource = path.endsWith('.html') ||
        path.endsWith('.htm') ||
        path.endsWith('.css') ||
        path.endsWith('.js') ||
        path.endsWith('.mjs');
    if (isWebSource) {
      final document = _webDocument();
      return _deviceFrame(
        fileLabel: _selectedFile,
        footer: academyUi('معاينة مباشرة'),
        child: widget.useNativePreview
            ? LiveWebPreview(source: document)
            : SafeHtmlPreview(source: document),
      );
    }

    final universalFile = _universalPreviewFile;
    if (universalFile != null) {
      return _deviceFrame(
        fileLabel: universalFile.key,
        footer: academyUi('مخطط واجهة موحد؛ لا يشغّل ملفات اللغة الأخرى'),
        child: UniversalAppPreview(source: universalFile.value),
      );
    }
    return _sourcePreview();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pythonSubscription?.cancel();
    if (_pythonRunning) {
      // Do not leave the Python worker waiting for input after this screen closes.
      unawaited(
        PythonRuntimeService.instance.cancel().catchError((Object _) {}),
      );
    }
    _pythonInput.dispose();
    _runtimeStdinController.dispose();
    if (!_loading) {
      // Save the latest editor buffer before disposing the controller.
      // Existing project storage key and JSON schema remain unchanged.
      _files[_selectedFile] = _controller.text;
      unawaited(_saveCurrent());
      _controller.removeListener(_onChanged);
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_projectName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: academyUi('مكتبة المشاريع'), onPressed: _openLibrary, icon: const Icon(Icons.folder_open)),
            IconButton(tooltip: academyUi('حفظ'), onPressed: _saveCurrent, icon: const Icon(Icons.save_outlined)),
            IconButton(tooltip: academyUi('إعداد محرك اللغات'), onPressed: _openRuntimeSettings, icon: const Icon(Icons.memory)),
            IconButton(tooltip: academyUi('تصدير'), onPressed: _exportProject, icon: const Icon(Icons.ios_share)),
            IconButton(tooltip: academyUi('مشروع جديد'), onPressed: _newProject, icon: const Icon(Icons.add_box_outlined)),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 800;
            final editor = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _fileBar(),
                const SizedBox(height: 10),
                flutter.Localizations.override(
                  context: context,
                  locale: const flutter.Locale('ar'),
                  delegates: const [
                    // The embedded CodeField uses Flutter's MaterialLocalizations, not material_ui's replacement.
                    // ignore: deprecated_member_use
                    flutter_localizations.GlobalMaterialLocalizations.delegate,
                    flutter_localizations.GlobalWidgetsLocalizations.delegate,
                  ],
                  child: flutter.Material(color: Colors.transparent, child: _editor()),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(onPressed: _addFlutterTemplate, icon: const Icon(Icons.phone_android), label: const AcademyUiText('قالب Flutter')),
                    if (_selectedFile.toLowerCase().endsWith('.py'))
                      OutlinedButton.icon(onPressed: _insertPythonUiTemplate, icon: const Icon(Icons.phone_android_outlined), label: const AcademyUiText('قالب واجهة Python')),
                    OutlinedButton.icon(onPressed: _addUniversalPreviewTemplate, icon: const Icon(Icons.dashboard_customize_outlined), label: const AcademyUiText('قالب واجهة موحد')),
                    OutlinedButton.icon(onPressed: _deleteFile, icon: const Icon(Icons.delete_outline), label: const AcademyUiText('حذف الملف')),
                  ],
                ),
                if (Judge0RuntimeService.supportsFile(_selectedFile)) ...[
                  const SizedBox(height: 10),
                  _fullRuntimePanel(),
                ],
              ],
            );
            final preview = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: AcademyUiText('المعاينة فقط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (_files.containsKey('lib/main.dart'))
                      TextButton(onPressed: () => setState(() => _showFlutter = true), child: const Text('Flutter')),
                    TextButton(onPressed: () => setState(() => _showFlutter = false), child: const AcademyUiText('ويب')),
                  ],
                ),
                const SizedBox(height: 4),
                const AcademyUiText('هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.', style: TextStyle(fontSize: 11, color: Color(0xFF64766D))),
                if ((_selectedFile.toLowerCase().endsWith('.py') ||
                        _selectedFile.toLowerCase().endsWith('.dart')) &&
                    !_showFlutter &&
                    _flutterPreviewClassName == null)
                  _phonePreviewModeBar(),
                const SizedBox(height: 8),
                Expanded(
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: _previewPane(),
                  ),
                ),
              ],
            );
            return Padding(
              padding: const EdgeInsets.all(14),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 6, child: editor),
                        const SizedBox(width: 14),
                        Expanded(flex: 5, child: preview),
                      ],
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          editor,
                          const SizedBox(height: 18),
                          SizedBox(height: 430, child: preview),
                        ],
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}
