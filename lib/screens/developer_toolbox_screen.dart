import '../services/academy_locale.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'challenge_center_screen.dart';
import 'project_workspace_screen.dart';

/// أدوات تعمل محلياً. تشغيل اللغات وبناء مشاريع المستخدم يحتاجان خدمة تنفيذ آمنة.
class DeveloperToolboxScreen extends StatefulWidget {
  const DeveloperToolboxScreen({super.key, required this.onOpenLab, this.useNativePreview = true});

  final VoidCallback onOpenLab;
  final bool useNativePreview;

  @override
  State<DeveloperToolboxScreen> createState() => _DeveloperToolboxScreenState();
}

class _DeveloperToolboxScreenState extends State<DeveloperToolboxScreen> {
  static const _green = Color(0xFF087F5B);
  static const _ink = Color(0xFF173B30);
  final List<String> _notes = [];
  final List<Map<String, String>> _projects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notes
        ..clear()
        ..addAll(prefs.getStringList('academy_toolbox_notes') ?? <String>[]);
      _projects.clear();
      for (final item in prefs.getStringList('academy_toolbox_projects') ?? <String>[]) {
        final split = item.split('\n---PROJECT-CODE---\n');
        if (split.length == 2) {
          _projects.add(<String, String>{'name': split[0], 'code': split[1]});
        }
      }
      _loading = false;
    });
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('academy_toolbox_notes', _notes);
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'academy_toolbox_projects',
      _projects
          .map((project) => (project['name'] ?? 'مشروع') +
              '\n---PROJECT-CODE---\n' +
              (project['code'] ?? ''))
          .toList(),
    );
  }

  Future<void> _addNote() async {
    String value = '';
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AcademyUiText('ملاحظة جديدة'),
        content: TextFormField(
          initialValue: '',
          minLines: 2,
          maxLines: 5,
          onChanged: (text) => value = text,
          decoration: InputDecoration(hintText: academyUi('اكتب ما تريد تذكره...')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AcademyUiText('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, value.trim()),
            child: const AcademyUiText('حفظ'),
          ),
        ],
      ),
    );
    if (saved == null || saved.isEmpty || !mounted) return;
    setState(() => _notes.insert(0, saved));
    await _saveNotes();
  }

  Future<void> _editNote(int index) async {
    String value = _notes[index];
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AcademyUiText('تعديل الملاحظة'),
        content: TextFormField(
          initialValue: value,
          minLines: 2,
          maxLines: 5,
          autofocus: true,
          onChanged: (text) => value = text,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AcademyUiText('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, value.trim()),
            child: const AcademyUiText('حفظ التعديل'),
          ),
        ],
      ),
    );
    if (saved == null || !mounted) return;
    if (saved.isEmpty) {
      setState(() => _notes.removeAt(index));
    } else {
      setState(() => _notes[index] = saved);
    }
    await _saveNotes();
  }

  Future<void> _editProject(int? index) async {
    final existing = index == null ? null : _projects[index];
    String name = existing?['name'] ?? '';
    String code = existing?['code'] ??
        '<h1>مشروعي الأول</h1>\n<p>أنا أتعلم البرمجة.</p>';
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(academyUi(index == null ? 'مشروع تدريبي جديد' : 'تعديل المشروع')),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  onChanged: (value) => name = value,
                  decoration: InputDecoration(labelText: academyUi('اسم المشروع')),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: code,
                  onChanged: (value) => code = value,
                  minLines: 5,
                  maxLines: 9,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: InputDecoration(labelText: academyUi('الكود')),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AcademyUiText('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              <String, String>{
                'name': name.trim().isEmpty ? 'مشروع بدون اسم' : name.trim(),
                'code': code,
              },
            ),
            child: const AcademyUiText('حفظ المشروع'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _projects.insert(0, result);
      } else {
        _projects[index] = result;
      }
    });
    await _saveProjects();
  }

  List<String> _diagnose(String source) {
    final issues = <String>[];
    if (source.trim().isEmpty) {
      return ['اكتب بعض الأكواد أولاً حتى أفحصها.'];
    }

    final openBraces = '{'.allMatches(source).length;
    final closeBraces = '}'.allMatches(source).length;
    if (openBraces > closeBraces) {
      issues.add('قد يكون هناك قوس فتح { من دون قوس إغلاق }. راجع نهاية الكتل.');
    } else if (closeBraces > openBraces) {
      issues.add('عدد أقواس الإغلاق } أكبر من أقواس الفتح {. راجع الأقواس.');
    }

    final openTags = RegExp(
      r'<(h1|h2|p|div|button|section)(?:\s[^>]*)?>',
      caseSensitive: false,
    ).allMatches(source).length;
    final closeTags = RegExp(
      r'</(h1|h2|p|div|button|section)\s*>',
      caseSensitive: false,
    ).allMatches(source).length;
    if (openTags != closeTags &&
        RegExp(r'<(h1|h2|p|div|button|section)', caseSensitive: false)
            .hasMatch(source)) {
      issues.add('تأكد من إغلاق وسوم HTML مثل <p> و <div> بصورة صحيحة.');
    }
    if (source.contains('TODO')) {
      issues.add('وجدت TODO: هذا تذكير بوجود جزء لم تكمله بعد.');
    }
    if (source.contains('print(') && !source.contains(')')) {
      issues.add('يبدو أن استدعاء print غير مكتمل.');
    }
    if (issues.isEmpty) {
      issues.add(
        'لم أجد مشكلة واضحة بالفحوصات الأولية. هذا فحص مساعد وليس بديلاً عن تشغيل الكود.',
      );
    }
    return issues;
  }

  void _openDiagnostics() {
    String code = '';
    List<String>? results;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const AcademyUiText('مدرس الأخطاء البرمجية'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AcademyUiText('الصق الكود هنا، وسأبحث عن بعض الأخطاء الشائعة.'),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: code,
                    minLines: 5,
                    maxLines: 10,
                    onChanged: (value) => code = value,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    style: const TextStyle(fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: academyUi('اكتب الكود هنا'),
                    ),
                  ),
                  if (results != null) ...[
                    const SizedBox(height: 12),
                    ...results!.map(
                      (item) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.lightbulb_outline, color: _green),
                        title: Text(academyUi(item)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AcademyUiText('إغلاق'),
            ),
            FilledButton(
              onPressed: () => refresh(() => results = _diagnose(code)),
              child: const AcademyUiText('افحص الكود'),
            ),
          ],
        ),
      ),
    );
  }

  void _openWorkspace() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProjectWorkspaceScreen(useNativePreview: widget.useNativePreview)));
  }

  void _openChallengeCenter() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ChallengeCenterScreen()));
  }

  void _showInfo(String title, String body, IconData icon) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(icon, color: _green, size: 34),
        title: Text(academyUi(title)),
        content: Text(academyUi(body), textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const AcademyUiText('حسناً'),
          ),
        ],
      ),
    );
  }

  Widget _toolCard({
    required int number,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE6F4ED),
          child: Icon(icon, color: _green),
        ),
        title: Text(
          number.toString() + '. ' + academyUi(title),
          style: const TextStyle(fontWeight: FontWeight.bold, color: _ink),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(academyUi(subtitle)),
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            const AcademyUiText('مركز أدوات المطوّر',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: _ink),
            ),
            const SizedBox(height: 5),
            const AcademyUiText('عشر أدوات تعليمية وعملية مترابطة؛ حالة كل ميزة موضحة داخلها.'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF075D46), Color(0xFF0D8967)],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AcademyUiText('مختبرك البرمجي',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  AcademyUiText('المحرر ومعاينة HTML موجودان في تبويب المختبر. احفظ ملاحظاتك ومشاريعك هنا.',
                    style: TextStyle(color: Colors.white, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _toolCard(
              number: 1,
              title: 'محرر الأكواد الاحترافي',
              subtitle: 'محرر متعدد الملفات مع أرقام الأسطر والتلوين والإكمال التلقائي والبحث.',
              icon: Icons.code,
              onTap: _openWorkspace,
            ),
            _toolCard(
              number: 2,
              title: 'مشغّل الأكواد الآمن',
              subtitle: 'تشغيل تعليمي محدود لـ Python وDart، ومعاينة فعلية للويب.',
              icon: Icons.play_circle_outline,
              onTap: _openWorkspace,
            ),
            _toolCard(
              number: 3,
              title: 'مدرس الأخطاء',
              subtitle: 'تشخيص أولي للأخطاء الشائعة؛ لا يستبدل فحوصات المحرك الفعلية.',
              icon: Icons.bug_report_outlined,
              onTap: _openDiagnostics,
            ),
            _toolCard(
              number: 4,
              title: 'ورشة صناعة التطبيقات',
              subtitle: 'أنشئ مشروعاً تدريبياً واحفظه وعدّله.',
              icon: Icons.construction,
              onTap: _openWorkspace,
            ),
            _toolCard(
              number: 5,
              title: 'معاينة الهاتف المباشرة',
              subtitle: 'WebView للويب، ومعاينة Flutter تجريبية؛ لا تنشئ APK.',
              icon: Icons.phone_android,
              onTap: _openWorkspace,
            ),
            _toolCard(
              number: 6,
              title: 'بناء APK للأكاديمية',
              subtitle: 'يبني تطبيق الأكاديمية فقط؛ بناء مشاريع المتعلم غير متاح بعد.',
              icon: Icons.android,
              onTap: () => _showInfo(
                'بناء APK',
                'هذا المسار يبني تطبيق الأكاديمية نفسه بعد رفع التحديث إلى GitHub. بعد نجاح الفحص والاختبارات يظهر ملف APK في صفحة Actions. بناء مشاريع Flutter التي تنشئها أنت داخل التطبيق يحتاج خدمة بناء منفصلة ولم يُفعّل بعد.',
                Icons.android,
              ),
            ),
            _toolCard(
              number: 7,
              title: 'مكتبة المشاريع العملية',
              subtitle: 'إدارة المشاريع متعددة الملفات المحفوظة محلياً على الجهاز.',
              icon: Icons.folder_open,
              onTap: _openWorkspace,
            ),
            _toolCard(
              number: 8,
              title: 'الاختبارات والتحديات',
              subtitle: '12 سؤالاً متدرجاً مع شرح فوري وحفظ أفضل نتيجة.',
              icon: Icons.quiz_outlined,
              onTap: _openChallengeCenter,
            ),
            _toolCard(
              number: 9,
              title: 'دفتر الملاحظات',
              subtitle: 'أضف ملاحظاتك وعدّلها واحذفها؛ تحفظ محلياً.',
              icon: Icons.note_alt_outlined,
              onTap: _addNote,
            ),
            _toolCard(
              number: 10,
              title: 'التعلم دون إنترنت',
              subtitle: 'الدروس والبيانات المضمّنة تعمل دون اتصال.',
              icon: Icons.wifi_off,
              onTap: () => _showInfo(
                'التعلم دون إنترنت',
                'محتوى الدروس والبيانات المضمّنة في نسخة التطبيق متاح محلياً دون اتصال. خدمات البناء وأي خدمة خارجية تحتاج اتصالاً بالإنترنت.',
                Icons.wifi_off,
              ),
            ),
            if (_notes.isNotEmpty) ...[
              const SizedBox(height: 18),
              const AcademyUiText('ملاحظاتي المحفوظة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _ink),
              ),
              ..._notes.asMap().entries.map(
                (entry) => Card(
                  child: ListTile(
                    title: Text(entry.value),
                    onTap: () => _editNote(entry.key),
                    trailing: IconButton(
                      tooltip: academyUi('حذف الملاحظة'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        setState(() => _notes.removeAt(entry.key));
                        await _saveNotes();
                      },
                    ),
                  ),
                ),
              ),
            ],
            if (_projects.isNotEmpty) ...[
              const SizedBox(height: 18),
              const AcademyUiText('مشاريعي المحفوظة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _ink),
              ),
              ..._projects.asMap().entries.map(
                (entry) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.folder, color: _green),
                    title: Text(entry.value['name'] ?? academyUi('مشروع')),
                    subtitle: Text(
                      entry.value['code'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _editProject(entry.key),
                    trailing: IconButton(
                      tooltip: academyUi('حذف المشروع'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        setState(() => _projects.removeAt(entry.key));
                        await _saveProjects();
                      },
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
