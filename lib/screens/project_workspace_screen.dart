import 'dart:async';
import 'dart:convert';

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

import '../services/academy_locale.dart';
import '../services/code_execution_service.dart';
import '../services/python_runtime_service.dart';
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
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _projects.map((project) => jsonEncode(project)).toList(),
    );
  }

  void _onChanged() {
    _files[_selectedFile] = _controller.text;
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
      _controller = _makeController(path, _files[path] ?? '')
        ..addListener(_onChanged);
      _showFlutter = false;
      _console = '';
    });
  }

  Future<void> _newProject() async {
    String name = '';
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مشروع جديد'),
        content: TextField(
          autofocus: true,
          onChanged: (text) => name = text,
          decoration: const InputDecoration(labelText: 'اسم المشروع'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              name.trim().isEmpty ? 'مشروع جديد' : name.trim(),
            ),
            child: const Text('إنشاء'),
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
              child: Text(
                'مكتبة مشاريعي',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
            ..._projects.map((project) => ListTile(
                  leading: const Icon(Icons.folder_outlined, color: Color(0xFF087F5B)),
                  title: Text(project['name'] as String),
                  subtitle: Text('${(project['files'] as Map).length} ملف'),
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
              title: const Text('إنشاء مشروع جديد'),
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
        title: const Text('إضافة ملف'),
        content: TextField(
          autofocus: true,
          onChanged: (text) => path = text.trim(),
          decoration: const InputDecoration(
            labelText: 'اسم الملف ومساره',
            hintText: 'مثال: scripts/app.js',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, path),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    if (value == null || !mounted) return;
    final normalized = value.replaceAll('\\', '/');
    final valid = RegExp(
      r'^[A-Za-z0-9_\-./]+\.(html?|css|js|mjs|dart|py|json|xml|md|markdown|yaml|yml|sql|txt|java|kt|kts|c|h|cpp|hpp|cs|php|rb|go|rs|swift|sh)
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
    });
    await _saveCurrent();
  }

  Future<void> _addFlutterTemplate() async {
    const path = 'lib/main.dart';
    _files[path] = '''import 'package:flutter/material.dart';

class AcademyPreview extends StatelessWidget {
  AcademyPreview();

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
    setState(() => _console = 'جارٍ تشغيل Dart...');
    final source = _controller.text;
    Future<void>(() {
      final result = executeDartProgram(source);
      if (!mounted) return;
      setState(() => _console = result.output);
    });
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
          if (message.isNotEmpty) _appendConsole('\n$message\n');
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
      _activePythonRun = runId;
      _pythonRunning = true;
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole('تشغيل Python...\n');
    try {
      await PythonRuntimeService.instance.runCode(source, runId: runId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _pythonRunning = false);
      _appendConsole('تعذّر تشغيل Python: $error\n');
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
      _appendConsole('تعذّر إرسال الإدخال: $error\n');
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
        title: const Text('بحث واستبدال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, onChanged: (value) => find = value,
            decoration: const InputDecoration(labelText: 'النص المطلوب البحث عنه')),
          const SizedBox(height: 10),
          TextField(onChanged: (value) => replacement = value,
            decoration: const InputDecoration(labelText: 'استبدال بـ')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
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
            child: const Text('استبدال الكل'),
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
    final css = _files['style.css'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.css'))
            .map((entry) => entry.value)
            .join('\n');
    final js = _files['app.js'] ??
        _files.entries
            .where((entry) {
              final path = entry.key.toLowerCase();
              return path.endsWith('.js') || path.endsWith('.mjs');
            })
            .map((entry) => entry.value)
            .join('\n');
    if (css.trim().isNotEmpty) {
      final style = '<style>\n$css\n</style>';
      if (RegExp(r'</head\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</head\s*>', caseSensitive: false), '$style\n</head>');
      } else {
        html = '$style\n$html';
      }
    }
    if (js.trim().isNotEmpty) {
      final script = '<script>\n$js\n</script>';
      if (RegExp(r'</body\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</body\s*>', caseSensitive: false), '$script\n</body>');
      } else {
        html = '$html\n$script';
      }
    }
    return html;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _flutterPreview() {
    final source = _files['lib/main.dart'] ?? _controller.text;
    if (!source.contains('class AcademyPreview')) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('أضف class AcademyPreview extends StatelessWidget حتى تعرض واجهتك هنا.', textAlign: TextAlign.center),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CompilerWidget(
        packages: {'workspace': {'main.dart': source}},
        library: 'package:workspace/main.dart',
        function: 'AcademyPreview.',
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
              IconButton(tooltip: 'بحث واستبدال', visualDensity: VisualDensity.compact,
                onPressed: _showFindReplace,
                icon: const Icon(Icons.find_replace, color: Color(0xFFC3D7CE), size: 19)),
              IconButton(tooltip: 'نسخ الكود', visualDensity: VisualDensity.compact,
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تنظيف الفراغات الزائدة', visualDensity: VisualDensity.compact,
                onPressed: _cleanTrailingSpaces,
                icon: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'زيادة المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: true),
                icon: const Icon(Icons.format_indent_increase, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تقليل المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: false),
                icon: const Icon(Icons.format_indent_decrease, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تكرار السطر الحالي', visualDensity: VisualDensity.compact,
                onPressed: _duplicateCurrentLine,
                icon: const Icon(Icons.content_copy, color: Color(0xFFC3D7CE), size: 18)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text('${_controller.text.split('\n').length} سطر • ${_controller.text.length} حرف',
                  style: const TextStyle(color: Color(0xFF9DB7AA), fontSize: 10))),
            ]),
          ),
          SizedBox(
            height: 380,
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
          label: const Text('إضافة ملف'),
          onPressed: _addFile,
        ),
      ],
    );
  }

  String _sourceForPreview() {
    final source = _controller.text;
    if (!_selectedFile.toLowerCase().endsWith('.json')) return source;
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(source));
    } catch (_) {
      return source;
    }
  }

  Widget _previewPane() {
    if (_showFlutter) return _flutterPreview();
    if (_selectedFile.toLowerCase().endsWith('.dart')) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('مشغّل Dart محدود الصلاحيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 7),
            const Text('يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _runDart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('تشغيل Dart'),
            ),
            if (_console.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(12)),
                child: SingleChildScrollView(child: SelectableText(_console, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace'))),
              ),
            ],
          ],
        ),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.py')) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Expanded(child: Text('مشغّل Python التعليمي', style: TextStyle(fontWeight: FontWeight.bold))),
            IconButton(tooltip: 'مسح المخرجات', onPressed: () => setState(() => _console = ''),
              icon: const Icon(Icons.delete_sweep_outlined)),
          ]),
          const Text(
            'يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.',
            style: TextStyle(fontSize: 11, height: 1.45)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton.icon(onPressed: _pythonRunning ? null : _runPython,
              icon: const Icon(Icons.play_arrow), label: const Text('تشغيل')),
            OutlinedButton.icon(onPressed: _pythonRunning ? _cancelPython : null,
              icon: const Icon(Icons.stop), label: const Text('إيقاف')),
          ]),
          if (_pythonInputRequest != null) ...[
            const SizedBox(height: 8),
            Text(_pythonPrompt.isEmpty ? 'أدخل قيمة:' : _pythonPrompt,
              style: const TextStyle(fontWeight: FontWeight.w600)),
            Row(children: [
              Expanded(child: TextField(controller: _pythonInput,
                textDirection: TextDirection.ltr,
                onSubmitted: (_) => _submitPythonInput(),
                decoration: const InputDecoration(isDense: true, hintText: 'اكتب الإدخال هنا',
                  border: OutlineInputBorder()))),
              IconButton(onPressed: _submitPythonInput,
                icon: const Icon(Icons.send, color: Color(0xFF087F5B))),
            ]),
          ],
          const SizedBox(height: 8),
          Expanded(child: Container(width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF14251F),
              borderRadius: BorderRadius.circular(12)),
            child: SingleChildScrollView(child: SelectableText(
              _console.isEmpty ? 'ستظهر مخرجات البرنامج هنا.' : _console,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFFB8F0D4),
                fontFamily: 'monospace', fontSize: 12))),
          )),
        ]),
      );
    }
    final extension = _selectedFile.toLowerCase().split('.').last;
    const sourcePreviewTypes = {
      'json', 'xml', 'md', 'markdown', 'yaml', 'yml', 'sql', 'txt',
      'java', 'kt', 'kts', 'c', 'h', 'cpp', 'hpp', 'cs', 'php', 'rb',
      'go', 'rs', 'swift', 'sh',
    };
    if (sourcePreviewTypes.contains(extension)) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(academyText('معاينة مصدر الملف', 'Source preview'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(academyText(
              'هذا النوع يُعرض كمصدر للقراءة؛ تشغيله يحتاج بيئة تنفيذ خاصة به غير مدمجة حالياً.',
              'This file type is shown as source text. Running it requires a dedicated runtime that is not bundled.',
            ), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.45)),
            const SizedBox(height: 10),
            Expanded(child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(12)),
              child: SingleChildScrollView(child: SelectableText(
                _sourceForPreview(), textDirection: TextDirection.ltr,
                style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace', fontSize: 12, height: 1.5),
              )),
            )),
          ],
        ),
      );
    }
    final document = _webDocument();
    return widget.useNativePreview ? LiveWebPreview(source: document) : SafeHtmlPreview(source: document);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pythonSubscription?.cancel();
    _pythonInput.dispose();
    if (!_loading) {
      // Flush the latest editor contents even when the learner leaves before
      // the debounce timer fires. Keep the existing storage key and schema.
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_projectName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: 'مكتبة المشاريع', onPressed: _openLibrary, icon: const Icon(Icons.folder_open)),
            IconButton(tooltip: 'حفظ', onPressed: _saveCurrent, icon: const Icon(Icons.save_outlined)),
            IconButton(tooltip: 'تصدير', onPressed: _exportProject, icon: const Icon(Icons.ios_share)),
            IconButton(tooltip: 'مشروع جديد', onPressed: _newProject, icon: const Icon(Icons.add_box_outlined)),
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
                    OutlinedButton.icon(onPressed: _addFlutterTemplate, icon: const Icon(Icons.phone_android), label: const Text('قالب Flutter')),
                    OutlinedButton.icon(onPressed: _deleteFile, icon: const Icon(Icons.delete_outline), label: const Text('حذف الملف')),
                  ],
                ),
              ],
            );
            final preview = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('المعاينة فقط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (_files.containsKey('lib/main.dart'))
                      TextButton(onPressed: () => setState(() => _showFlutter = true), child: const Text('Flutter')),
                    TextButton(onPressed: () => setState(() => _showFlutter = false), child: const Text('ويب')),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.', style: TextStyle(fontSize: 11, color: Color(0xFF64766D))),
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
    });
    await _saveCurrent();
  }

  Future<void> _addFlutterTemplate() async {
    const path = 'lib/main.dart';
    _files[path] = '''import 'package:flutter/material.dart';

class AcademyPreview extends StatelessWidget {
  AcademyPreview();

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
    setState(() => _console = 'جارٍ تشغيل Dart...');
    final source = _controller.text;
    Future<void>(() {
      final result = executeDartProgram(source);
      if (!mounted) return;
      setState(() => _console = result.output);
    });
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
          if (message.isNotEmpty) _appendConsole('\n$message\n');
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
      _activePythonRun = runId;
      _pythonRunning = true;
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole('تشغيل Python...\n');
    try {
      await PythonRuntimeService.instance.runCode(source, runId: runId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _pythonRunning = false);
      _appendConsole('تعذّر تشغيل Python: $error\n');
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
      _appendConsole('تعذّر إرسال الإدخال: $error\n');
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
        title: const Text('بحث واستبدال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, onChanged: (value) => find = value,
            decoration: const InputDecoration(labelText: 'النص المطلوب البحث عنه')),
          const SizedBox(height: 10),
          TextField(onChanged: (value) => replacement = value,
            decoration: const InputDecoration(labelText: 'استبدال بـ')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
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
            child: const Text('استبدال الكل'),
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
    final css = _files['style.css'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.css'))
            .map((entry) => entry.value)
            .join('\n');
    final js = _files['app.js'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.js'))
            .map((entry) => entry.value)
            .join('\n');
    if (css.trim().isNotEmpty) {
      final style = '<style>\n$css\n</style>';
      if (RegExp(r'</head\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</head\s*>', caseSensitive: false), '$style\n</head>');
      } else {
        html = '$style\n$html';
      }
    }
    if (js.trim().isNotEmpty) {
      final script = '<script>\n$js\n</script>';
      if (RegExp(r'</body\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</body\s*>', caseSensitive: false), '$script\n</body>');
      } else {
        html = '$html\n$script';
      }
    }
    return html;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _flutterPreview() {
    final source = _files['lib/main.dart'] ?? _controller.text;
    if (!source.contains('class AcademyPreview')) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('أضف class AcademyPreview extends StatelessWidget حتى تعرض واجهتك هنا.', textAlign: TextAlign.center),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CompilerWidget(
        packages: {'workspace': {'main.dart': source}},
        library: 'package:workspace/main.dart',
        function: 'AcademyPreview.',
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
              IconButton(tooltip: 'بحث واستبدال', visualDensity: VisualDensity.compact,
                onPressed: _showFindReplace,
                icon: const Icon(Icons.find_replace, color: Color(0xFFC3D7CE), size: 19)),
              IconButton(tooltip: 'نسخ الكود', visualDensity: VisualDensity.compact,
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تنظيف الفراغات الزائدة', visualDensity: VisualDensity.compact,
                onPressed: _cleanTrailingSpaces,
                icon: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'زيادة المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: true),
                icon: const Icon(Icons.format_indent_increase, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تقليل المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: false),
                icon: const Icon(Icons.format_indent_decrease, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تكرار السطر الحالي', visualDensity: VisualDensity.compact,
                onPressed: _duplicateCurrentLine,
                icon: const Icon(Icons.content_copy, color: Color(0xFFC3D7CE), size: 18)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text('${_controller.text.split('\n').length} سطر • ${_controller.text.length} حرف',
                  style: const TextStyle(color: Color(0xFF9DB7AA), fontSize: 10))),
            ]),
          ),
          SizedBox(
            height: 380,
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
          label: const Text('إضافة ملف'),
          onPressed: _addFile,
        ),
      ],
    );
  }

  Widget _previewPane() {
    if (_showFlutter) return _flutterPreview();
    if (_selectedFile.toLowerCase().endsWith('.dart')) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('مشغّل Dart محدود الصلاحيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 7),
            const Text('يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _runDart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('تشغيل Dart'),
            ),
            if (_console.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(12)),
                child: SingleChildScrollView(child: SelectableText(_console, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace'))),
              ),
            ],
          ],
        ),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.py')) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Expanded(child: Text('مشغّل Python التعليمي', style: TextStyle(fontWeight: FontWeight.bold))),
            IconButton(tooltip: 'مسح المخرجات', onPressed: () => setState(() => _console = ''),
              icon: const Icon(Icons.delete_sweep_outlined)),
          ]),
          const Text(
            'يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.',
            style: TextStyle(fontSize: 11, height: 1.45)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton.icon(onPressed: _pythonRunning ? null : _runPython,
              icon: const Icon(Icons.play_arrow), label: const Text('تشغيل')),
            OutlinedButton.icon(onPressed: _pythonRunning ? _cancelPython : null,
              icon: const Icon(Icons.stop), label: const Text('إيقاف')),
          ]),
          if (_pythonInputRequest != null) ...[
            const SizedBox(height: 8),
            Text(_pythonPrompt.isEmpty ? 'أدخل قيمة:' : _pythonPrompt,
              style: const TextStyle(fontWeight: FontWeight.w600)),
            Row(children: [
              Expanded(child: TextField(controller: _pythonInput,
                textDirection: TextDirection.ltr,
                onSubmitted: (_) => _submitPythonInput(),
                decoration: const InputDecoration(isDense: true, hintText: 'اكتب الإدخال هنا',
                  border: OutlineInputBorder()))),
              IconButton(onPressed: _submitPythonInput,
                icon: const Icon(Icons.send, color: Color(0xFF087F5B))),
            ]),
          ],
          const SizedBox(height: 8),
          Expanded(child: Container(width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF14251F),
              borderRadius: BorderRadius.circular(12)),
            child: SingleChildScrollView(child: SelectableText(
              _console.isEmpty ? 'ستظهر مخرجات البرنامج هنا.' : _console,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFFB8F0D4),
                fontFamily: 'monospace', fontSize: 12))),
          )),
        ]),
      );
    }
    final document = _webDocument();
    return widget.useNativePreview ? LiveWebPreview(source: document) : SafeHtmlPreview(source: document);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pythonSubscription?.cancel();
    _pythonInput.dispose();
    if (!_loading) {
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_projectName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: 'مكتبة المشاريع', onPressed: _openLibrary, icon: const Icon(Icons.folder_open)),
            IconButton(tooltip: 'حفظ', onPressed: _saveCurrent, icon: const Icon(Icons.save_outlined)),
            IconButton(tooltip: 'تصدير', onPressed: _exportProject, icon: const Icon(Icons.ios_share)),
            IconButton(tooltip: 'مشروع جديد', onPressed: _newProject, icon: const Icon(Icons.add_box_outlined)),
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
                    OutlinedButton.icon(onPressed: _addFlutterTemplate, icon: const Icon(Icons.phone_android), label: const Text('قالب Flutter')),
                    OutlinedButton.icon(onPressed: _deleteFile, icon: const Icon(Icons.delete_outline), label: const Text('حذف الملف')),
                  ],
                ),
              ],
            );
            final preview = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('المعاينة فقط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (_files.containsKey('lib/main.dart'))
                      TextButton(onPressed: () => setState(() => _showFlutter = true), child: const Text('Flutter')),
                    TextButton(onPressed: () => setState(() => _showFlutter = false), child: const Text('ويب')),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.', style: TextStyle(fontSize: 11, color: Color(0xFF64766D))),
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
    });
    await _saveCurrent();
  }

  Future<void> _addFlutterTemplate() async {
    const path = 'lib/main.dart';
    _files[path] = '''import 'package:flutter/material.dart';

class AcademyPreview extends StatelessWidget {
  AcademyPreview();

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
    setState(() => _console = 'جارٍ تشغيل Dart...');
    final source = _controller.text;
    Future<void>(() {
      final result = executeDartProgram(source);
      if (!mounted) return;
      setState(() => _console = result.output);
    });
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
          if (message.isNotEmpty) _appendConsole('\n$message\n');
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
      _activePythonRun = runId;
      _pythonRunning = true;
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole('تشغيل Python...\n');
    try {
      await PythonRuntimeService.instance.runCode(source, runId: runId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _pythonRunning = false);
      _appendConsole('تعذّر تشغيل Python: $error\n');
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
      _appendConsole('تعذّر إرسال الإدخال: $error\n');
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
        title: const Text('بحث واستبدال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, onChanged: (value) => find = value,
            decoration: const InputDecoration(labelText: 'النص المطلوب البحث عنه')),
          const SizedBox(height: 10),
          TextField(onChanged: (value) => replacement = value,
            decoration: const InputDecoration(labelText: 'استبدال بـ')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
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
            child: const Text('استبدال الكل'),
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
    final css = _files['style.css'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.css'))
            .map((entry) => entry.value)
            .join('\n');
    final js = _files['app.js'] ??
        _files.entries
            .where((entry) {
              final path = entry.key.toLowerCase();
              return path.endsWith('.js') || path.endsWith('.mjs');
            })
            .map((entry) => entry.value)
            .join('\n');
    if (css.trim().isNotEmpty) {
      final style = '<style>\n$css\n</style>';
      if (RegExp(r'</head\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</head\s*>', caseSensitive: false), '$style\n</head>');
      } else {
        html = '$style\n$html';
      }
    }
    if (js.trim().isNotEmpty) {
      final script = '<script>\n$js\n</script>';
      if (RegExp(r'</body\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</body\s*>', caseSensitive: false), '$script\n</body>');
      } else {
        html = '$html\n$script';
      }
    }
    return html;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _flutterPreview() {
    final source = _files['lib/main.dart'] ?? _controller.text;
    if (!source.contains('class AcademyPreview')) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('أضف class AcademyPreview extends StatelessWidget حتى تعرض واجهتك هنا.', textAlign: TextAlign.center),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CompilerWidget(
        packages: {'workspace': {'main.dart': source}},
        library: 'package:workspace/main.dart',
        function: 'AcademyPreview.',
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
              IconButton(tooltip: 'بحث واستبدال', visualDensity: VisualDensity.compact,
                onPressed: _showFindReplace,
                icon: const Icon(Icons.find_replace, color: Color(0xFFC3D7CE), size: 19)),
              IconButton(tooltip: 'نسخ الكود', visualDensity: VisualDensity.compact,
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تنظيف الفراغات الزائدة', visualDensity: VisualDensity.compact,
                onPressed: _cleanTrailingSpaces,
                icon: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'زيادة المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: true),
                icon: const Icon(Icons.format_indent_increase, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تقليل المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: false),
                icon: const Icon(Icons.format_indent_decrease, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تكرار السطر الحالي', visualDensity: VisualDensity.compact,
                onPressed: _duplicateCurrentLine,
                icon: const Icon(Icons.content_copy, color: Color(0xFFC3D7CE), size: 18)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text('${_controller.text.split('\n').length} سطر • ${_controller.text.length} حرف',
                  style: const TextStyle(color: Color(0xFF9DB7AA), fontSize: 10))),
            ]),
          ),
          SizedBox(
            height: 380,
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
          label: const Text('إضافة ملف'),
          onPressed: _addFile,
        ),
      ],
    );
  }

  String _sourceForPreview() {
    final source = _controller.text;
    if (!_selectedFile.toLowerCase().endsWith('.json')) return source;
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(source));
    } catch (_) {
      return source;
    }
  }

  Widget _previewPane() {
    if (_showFlutter) return _flutterPreview();
    if (_selectedFile.toLowerCase().endsWith('.dart')) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('مشغّل Dart محدود الصلاحيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 7),
            const Text('يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _runDart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('تشغيل Dart'),
            ),
            if (_console.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(12)),
                child: SingleChildScrollView(child: SelectableText(_console, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace'))),
              ),
            ],
          ],
        ),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.py')) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Expanded(child: Text('مشغّل Python التعليمي', style: TextStyle(fontWeight: FontWeight.bold))),
            IconButton(tooltip: 'مسح المخرجات', onPressed: () => setState(() => _console = ''),
              icon: const Icon(Icons.delete_sweep_outlined)),
          ]),
          const Text(
            'يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.',
            style: TextStyle(fontSize: 11, height: 1.45)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton.icon(onPressed: _pythonRunning ? null : _runPython,
              icon: const Icon(Icons.play_arrow), label: const Text('تشغيل')),
            OutlinedButton.icon(onPressed: _pythonRunning ? _cancelPython : null,
              icon: const Icon(Icons.stop), label: const Text('إيقاف')),
          ]),
          if (_pythonInputRequest != null) ...[
            const SizedBox(height: 8),
            Text(_pythonPrompt.isEmpty ? 'أدخل قيمة:' : _pythonPrompt,
              style: const TextStyle(fontWeight: FontWeight.w600)),
            Row(children: [
              Expanded(child: TextField(controller: _pythonInput,
                textDirection: TextDirection.ltr,
                onSubmitted: (_) => _submitPythonInput(),
                decoration: const InputDecoration(isDense: true, hintText: 'اكتب الإدخال هنا',
                  border: OutlineInputBorder()))),
              IconButton(onPressed: _submitPythonInput,
                icon: const Icon(Icons.send, color: Color(0xFF087F5B))),
            ]),
          ],
          const SizedBox(height: 8),
          Expanded(child: Container(width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF14251F),
              borderRadius: BorderRadius.circular(12)),
            child: SingleChildScrollView(child: SelectableText(
              _console.isEmpty ? 'ستظهر مخرجات البرنامج هنا.' : _console,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFFB8F0D4),
                fontFamily: 'monospace', fontSize: 12))),
          )),
        ]),
      );
    }
    final extension = _selectedFile.toLowerCase().split('.').last;
    const sourcePreviewTypes = {
      'json', 'xml', 'md', 'markdown', 'yaml', 'yml', 'sql', 'txt',
      'java', 'kt', 'kts', 'c', 'h', 'cpp', 'hpp', 'cs', 'php', 'rb',
      'go', 'rs', 'swift', 'sh',
    };
    if (sourcePreviewTypes.contains(extension)) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(academyText('معاينة مصدر الملف', 'Source preview'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(academyText(
              'هذا النوع يُعرض كمصدر للقراءة؛ تشغيله يحتاج بيئة تنفيذ خاصة به غير مدمجة حالياً.',
              'This file type is shown as source text. Running it requires a dedicated runtime that is not bundled.',
            ), style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.45)),
            const SizedBox(height: 10),
            Expanded(child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(12)),
              child: SingleChildScrollView(child: SelectableText(
                _sourceForPreview(), textDirection: TextDirection.ltr,
                style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace', fontSize: 12, height: 1.5),
              )),
            )),
          ],
        ),
      );
    }
    final document = _webDocument();
    return widget.useNativePreview ? LiveWebPreview(source: document) : SafeHtmlPreview(source: document);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pythonSubscription?.cancel();
    _pythonInput.dispose();
    if (!_loading) {
      // Flush the latest editor contents even when the learner leaves before
      // the debounce timer fires. Keep the existing storage key and schema.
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_projectName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: 'مكتبة المشاريع', onPressed: _openLibrary, icon: const Icon(Icons.folder_open)),
            IconButton(tooltip: 'حفظ', onPressed: _saveCurrent, icon: const Icon(Icons.save_outlined)),
            IconButton(tooltip: 'تصدير', onPressed: _exportProject, icon: const Icon(Icons.ios_share)),
            IconButton(tooltip: 'مشروع جديد', onPressed: _newProject, icon: const Icon(Icons.add_box_outlined)),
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
                    OutlinedButton.icon(onPressed: _addFlutterTemplate, icon: const Icon(Icons.phone_android), label: const Text('قالب Flutter')),
                    OutlinedButton.icon(onPressed: _deleteFile, icon: const Icon(Icons.delete_outline), label: const Text('حذف الملف')),
                  ],
                ),
              ],
            );
            final preview = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('المعاينة فقط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (_files.containsKey('lib/main.dart'))
                      TextButton(onPressed: () => setState(() => _showFlutter = true), child: const Text('Flutter')),
                    TextButton(onPressed: () => setState(() => _showFlutter = false), child: const Text('ويب')),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.', style: TextStyle(fontSize: 11, color: Color(0xFF64766D))),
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
    });
    await _saveCurrent();
  }

  Future<void> _addFlutterTemplate() async {
    const path = 'lib/main.dart';
    _files[path] = '''import 'package:flutter/material.dart';

class AcademyPreview extends StatelessWidget {
  AcademyPreview();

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
    setState(() => _console = 'جارٍ تشغيل Dart...');
    final source = _controller.text;
    Future<void>(() {
      final result = executeDartProgram(source);
      if (!mounted) return;
      setState(() => _console = result.output);
    });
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
          if (message.isNotEmpty) _appendConsole('\n$message\n');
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
      _activePythonRun = runId;
      _pythonRunning = true;
      _pythonInputRequest = null;
      _pythonPrompt = '';
    });
    _appendConsole('تشغيل Python...\n');
    try {
      await PythonRuntimeService.instance.runCode(source, runId: runId);
    } catch (error) {
      if (!mounted) return;
      setState(() => _pythonRunning = false);
      _appendConsole('تعذّر تشغيل Python: $error\n');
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
      _appendConsole('تعذّر إرسال الإدخال: $error\n');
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
        title: const Text('بحث واستبدال'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(autofocus: true, onChanged: (value) => find = value,
            decoration: const InputDecoration(labelText: 'النص المطلوب البحث عنه')),
          const SizedBox(height: 10),
          TextField(onChanged: (value) => replacement = value,
            decoration: const InputDecoration(labelText: 'استبدال بـ')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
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
            child: const Text('استبدال الكل'),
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
    final css = _files['style.css'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.css'))
            .map((entry) => entry.value)
            .join('\n');
    final js = _files['app.js'] ??
        _files.entries
            .where((entry) => entry.key.toLowerCase().endsWith('.js'))
            .map((entry) => entry.value)
            .join('\n');
    if (css.trim().isNotEmpty) {
      final style = '<style>\n$css\n</style>';
      if (RegExp(r'</head\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</head\s*>', caseSensitive: false), '$style\n</head>');
      } else {
        html = '$style\n$html';
      }
    }
    if (js.trim().isNotEmpty) {
      final script = '<script>\n$js\n</script>';
      if (RegExp(r'</body\s*>', caseSensitive: false).hasMatch(html)) {
        html = html.replaceFirst(RegExp(r'</body\s*>', caseSensitive: false), '$script\n</body>');
      } else {
        html = '$html\n$script';
      }
    }
    return html;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _flutterPreview() {
    final source = _files['lib/main.dart'] ?? _controller.text;
    if (!source.contains('class AcademyPreview')) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('أضف class AcademyPreview extends StatelessWidget حتى تعرض واجهتك هنا.', textAlign: TextAlign.center),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CompilerWidget(
        packages: {'workspace': {'main.dart': source}},
        library: 'package:workspace/main.dart',
        function: 'AcademyPreview.',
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
              IconButton(tooltip: 'بحث واستبدال', visualDensity: VisualDensity.compact,
                onPressed: _showFindReplace,
                icon: const Icon(Icons.find_replace, color: Color(0xFFC3D7CE), size: 19)),
              IconButton(tooltip: 'نسخ الكود', visualDensity: VisualDensity.compact,
                onPressed: _copyCode,
                icon: const Icon(Icons.copy, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تنظيف الفراغات الزائدة', visualDensity: VisualDensity.compact,
                onPressed: _cleanTrailingSpaces,
                icon: const Icon(Icons.cleaning_services_outlined, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'زيادة المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: true),
                icon: const Icon(Icons.format_indent_increase, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تقليل المسافة البادئة', visualDensity: VisualDensity.compact,
                onPressed: () => _adjustIndent(add: false),
                icon: const Icon(Icons.format_indent_decrease, color: Color(0xFFC3D7CE), size: 18)),
              IconButton(tooltip: 'تكرار السطر الحالي', visualDensity: VisualDensity.compact,
                onPressed: _duplicateCurrentLine,
                icon: const Icon(Icons.content_copy, color: Color(0xFFC3D7CE), size: 18)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text('${_controller.text.split('\n').length} سطر • ${_controller.text.length} حرف',
                  style: const TextStyle(color: Color(0xFF9DB7AA), fontSize: 10))),
            ]),
          ),
          SizedBox(
            height: 380,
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
          label: const Text('إضافة ملف'),
          onPressed: _addFile,
        ),
      ],
    );
  }

  Widget _previewPane() {
    if (_showFlutter) return _flutterPreview();
    if (_selectedFile.toLowerCase().endsWith('.dart')) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('مشغّل Dart محدود الصلاحيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 7),
            const Text('يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _runDart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('تشغيل Dart'),
            ),
            if (_console.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(12)),
                child: SingleChildScrollView(child: SelectableText(_console, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace'))),
              ),
            ],
          ],
        ),
      );
    }
    if (_selectedFile.toLowerCase().endsWith('.py')) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Expanded(child: Text('مشغّل Python التعليمي', style: TextStyle(fontWeight: FontWeight.bold))),
            IconButton(tooltip: 'مسح المخرجات', onPressed: () => setState(() => _console = ''),
              icon: const Icon(Icons.delete_sweep_outlined)),
          ]),
          const Text(
            'يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.',
            style: TextStyle(fontSize: 11, height: 1.45)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton.icon(onPressed: _pythonRunning ? null : _runPython,
              icon: const Icon(Icons.play_arrow), label: const Text('تشغيل')),
            OutlinedButton.icon(onPressed: _pythonRunning ? _cancelPython : null,
              icon: const Icon(Icons.stop), label: const Text('إيقاف')),
          ]),
          if (_pythonInputRequest != null) ...[
            const SizedBox(height: 8),
            Text(_pythonPrompt.isEmpty ? 'أدخل قيمة:' : _pythonPrompt,
              style: const TextStyle(fontWeight: FontWeight.w600)),
            Row(children: [
              Expanded(child: TextField(controller: _pythonInput,
                textDirection: TextDirection.ltr,
                onSubmitted: (_) => _submitPythonInput(),
                decoration: const InputDecoration(isDense: true, hintText: 'اكتب الإدخال هنا',
                  border: OutlineInputBorder()))),
              IconButton(onPressed: _submitPythonInput,
                icon: const Icon(Icons.send, color: Color(0xFF087F5B))),
            ]),
          ],
          const SizedBox(height: 8),
          Expanded(child: Container(width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF14251F),
              borderRadius: BorderRadius.circular(12)),
            child: SingleChildScrollView(child: SelectableText(
              _console.isEmpty ? 'ستظهر مخرجات البرنامج هنا.' : _console,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFFB8F0D4),
                fontFamily: 'monospace', fontSize: 12))),
          )),
        ]),
      );
    }
    final document = _webDocument();
    return widget.useNativePreview ? LiveWebPreview(source: document) : SafeHtmlPreview(source: document);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pythonSubscription?.cancel();
    _pythonInput.dispose();
    if (!_loading) {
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_projectName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(tooltip: 'مكتبة المشاريع', onPressed: _openLibrary, icon: const Icon(Icons.folder_open)),
            IconButton(tooltip: 'حفظ', onPressed: _saveCurrent, icon: const Icon(Icons.save_outlined)),
            IconButton(tooltip: 'تصدير', onPressed: _exportProject, icon: const Icon(Icons.ios_share)),
            IconButton(tooltip: 'مشروع جديد', onPressed: _newProject, icon: const Icon(Icons.add_box_outlined)),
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
                    OutlinedButton.icon(onPressed: _addFlutterTemplate, icon: const Icon(Icons.phone_android), label: const Text('قالب Flutter')),
                    OutlinedButton.icon(onPressed: _deleteFile, icon: const Icon(Icons.delete_outline), label: const Text('حذف الملف')),
                  ],
                ),
              ],
            );
            final preview = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('المعاينة فقط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                    if (_files.containsKey('lib/main.dart'))
                      TextButton(onPressed: () => setState(() => _showFlutter = true), child: const Text('Flutter')),
                    TextButton(onPressed: () => setState(() => _showFlutter = false), child: const Text('ويب')),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.', style: TextStyle(fontSize: 11, color: Color(0xFF64766D))),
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
