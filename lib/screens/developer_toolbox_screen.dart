import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// مجموعة أدوات عملية تعمل محلياً على الجهاز. تشغيل اللغات وبناء مشاريع
/// المستخدم يحتاجان خادماً تنفيذياً منفصلاً، لذلك لا نعرضهما كأنهما جاهزان.
class DeveloperToolboxScreen extends StatefulWidget {
  const DeveloperToolboxScreen({super.key});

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
      _notes.addAll(prefs.getStringList('academy_toolbox_notes') ?? []);
      for (final item in prefs.getStringList('academy_toolbox_projects') ?? []) {
        final split = item.split('\n---PROJECT-CODE---\n');
        if (split.length == 2) {
          _projects.add({'name': split.first, 'code': split.last});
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
    await prefs.setStringList('academy_toolbox_projects',
      _projects.map((p) => '${p['name']}\n---PROJECT-CODE---\n${p['code']}').toList());
  }

  Future<void> _addNote() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ملاحظة جديدة'),
        content: TextField(controller: controller, minLines: 2, maxLines: 5,
          decoration: const InputDecoration(hintText: 'اكتب ما تريد تذكره...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('حفظ')),
        ],
      ),
    );
    if (value == null || value.isEmpty) return;
    setState(() => _notes.insert(0, value));
    await _saveNotes();
  }

  Future<void> _addProject() async {
    final name = TextEditingController();
    final code = TextEditingController(text: '<h1>مشروعي الأول</h1>\n<p>أنا أتعلم البرمجة.</p>');
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مشروع تدريبي جديد'),
        content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم المشروع')),
          const SizedBox(height: 10),
          TextField(controller: code, minLines: 5, maxLines: 9,
            textDirection: TextDirection.ltr, textAlign: TextAlign.left,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: const InputDecoration(labelText: 'الكود')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext,
            {'name': name.text.trim().isEmpty ? 'مشروع بدون اسم' : name.text.trim(), 'code': code.text}),
            child: const Text('حفظ المشروع')),
        ],
      ),
    );
    if (result == null) return;
    setState(() => _projects.insert(0, result));
    await _saveProjects();
  }

  List<String> _diagnose(String source) {
    final issues = <String>[];
    if (source.trim().isEmpty) return ['اكتب بعض الأكواد أولاً حتى أفحصها.'];
    final openBraces = '{'.allMatches(source).length;
    final closeBraces = '}'.allMatches(source).length;
    if (openBraces > closeBraces) issues.add('قد يكون هناك قوس فتح { من دون قوس إغلاق }. راجع نهاية الكتل.');
    if (closeBraces > openBraces) issues.add('عدد أقواس الإغلاق } أكبر من أقواس الفتح {. راجع الأقواس.');
    final openTags = RegExp(r'<(h1|h2|p|div|button|section)(?:\s[^>]*)?>', caseSensitive: false)
      .allMatches(source).length;
    final closeTags = RegExp(r'</(h1|h2|p|div|button|section)\s*>', caseSensitive: false)
      .allMatches(source).length;
    if (openTags != closeTags && RegExp(r'<(h1|h2|p|div|button|section)', caseSensitive: false).hasMatch(source)) {
      issues.add('تأكد من إغلاق وسوم HTML مثل <p> و <div> بصورة صحيحة.');
    }
    if (source.contains('TODO')) issues.add('وجدت TODO: هذا تذكير بوجود جزء لم تكمله بعد.');
    if (source.contains('print(') && !source.contains(')')) issues.add('يبدو أن استدعاء print غير مكتمل.');
    if (issues.isEmpty) issues.add('لم أجد مشكلة واضحة بالفحوصات الأولية. هذا فحص مساعد وليس بديلاً عن تشغيل الكود.');
    return issues;
  }

  void _openDiagnostics() {
    final code = TextEditingController();
    List<String>? results;
    showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(
      builder: (context, refresh) => AlertDialog(
        title: const Text('مدرس الأخطاء البرمجية'),
        content: SizedBox(width: 440, child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('الصق الكود هنا، وسأبحث عن بعض الأخطاء الشائعة.'),
            const SizedBox(height: 10),
            TextField(controller: code, minLines: 5, maxLines: 10,
              textDirection: TextDirection.ltr, textAlign: TextAlign.left,
              style: const TextStyle(fontFamily: 'monospace'),
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'اكتب الكود هنا')),
            if (results != null) ...[
              const SizedBox(height: 12),
              ...results!.map((item) => ListTile(dense: true, leading: const Icon(Icons.lightbulb_outline, color: _green), title: Text(item))),
            ],
          ],
        ))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إغلاق')),
          FilledButton(onPressed: () => refresh(() => results = _diagnose(code.text)), child: const Text('افحص الكود')),
        ],
      ),
    ));
  }

  void _showInfo(String title, String body, IconData icon) {
    showDialog<void>(context: context, builder: (context) => AlertDialog(
      icon: Icon(icon, color: _green, size: 34),
      title: Text(title),
      content: Text(body, textAlign: TextAlign.right),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
    ));
  }

  void _openChallenge() {
    int? answer;
    bool checked = false;
    showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(
      builder: (context, refresh) => AlertDialog(
        title: const Text('تحدي البرمجة'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('ما وظيفة المتغير (Variable)؟\n\nأ) تخزين قيمة يمكن استخدامها لاحقاً\nب) إيقاف التطبيق\nج) تغيير لون الشاشة'),
          const SizedBox(height: 10),
          RadioListTile<int>(value: 0, groupValue: answer, onChanged: checked ? null : (v) => refresh(() => answer = v), title: const Text('أ')),
          RadioListTile<int>(value: 1, groupValue: answer, onChanged: checked ? null : (v) => refresh(() => answer = v), title: const Text('ب')),
          RadioListTile<int>(value: 2, groupValue: answer, onChanged: checked ? null : (v) => refresh(() => answer = v), title: const Text('ج')),
          if (checked) Text(answer == 0 ? 'أحسنت! المتغير يخزن قيمة.' : 'حاول مرة أخرى في تحدٍ قادم. الإجابة الصحيحة هي أ.', style: const TextStyle(color: _green, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إغلاق')),
          FilledButton(onPressed: answer == null || checked ? null : () => refresh(() => checked = true), child: const Text('تحقق')),
        ],
      ),
    ));
  }

  Widget _toolCard({required int number, required String title, required String subtitle,
    required IconData icon, required VoidCallback onTap, String? status}) {
    return Card(child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      leading: CircleAvatar(backgroundColor: const Color(0xFFE6F4ED),
        child: Icon(icon, color: _green)),
      title: Text('$number. $title', style: const TextStyle(fontWeight: FontWeight.bold, color: _ink)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(subtitle)),
      trailing: const Icon(Icons.chevron_left),
      onTap: onTap,
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 20, 16, 28), children: [
        const Text('مركز أدوات المطوّر', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: _ink)),
        const SizedBox(height: 5),
        const Text('عشر أدوات تساعدك تتعلم وتبني مشاريعك خطوة بخطوة.'),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(
            colors: [Color(0xFF075D46), Color(0xFF0D8967)])),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مختبرك البرمجي', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('المحرر ومعاينة HTML موجودان في تبويب المختبر. احفظ ملاحظاتك ومشاريعك هنا.', style: TextStyle(color: Colors.white, height: 1.5)),
          ]),
        ),
        const SizedBox(height: 12),
        _toolCard(number: 1, title: 'محرر الأكواد الاحترافي', subtitle: 'افتح المختبر لكتابة الكود وحفظ المسودة والقوالب.', icon: Icons.code,
          onTap: () => _showInfo('محرر الأكواد', 'انتقل إلى تبويب المختبر. يتوفر محرر متعدد الأسطر وأرقام أسطر وحفظ محلي وقوالب ومعاينة HTML مباشرة. التلوين والإكمال الذكي المتقدم قيد التطوير.', Icons.code)),
        _toolCard(number: 2, title: 'مشغّل الأكواد', subtitle: 'حالة التشغيل واللغات المدعومة بوضوح.', icon: Icons.play_circle_outline,
          onTap: () => _showInfo('مشغّل الأكواد', 'المعاينة الحية الحالية تعمل مع HTML داخل التطبيق. تشغيل Python وDart وFlutter فعلياً يحتاج بيئة تنفيذ معزولة وخادماً آمناً؛ لن ننفذ كوداً غير موثوق مباشرة على جهازك.', Icons.play_circle_outline)),
        _toolCard(number: 3, title: 'مدرس الأخطاء', subtitle: 'فحص أولي للكود مع تفسير الملاحظات بالعربية.', icon: Icons.bug_report_outlined,
          onTap: _openDiagnostics),
        _toolCard(number: 4, title: 'ورشة صناعة التطبيقات', subtitle: 'أنشئ مشاريع تدريبية واحفظ أكوادها على جهازك.', icon: Icons.construction,
          onTap: _addProject),
        _toolCard(number: 5, title: 'معاينة الهاتف المباشرة', subtitle: 'شاهد تغييرات HTML في شاشة الهاتف الافتراضي.', icon: Icons.phone_android,
          onTap: () => _showInfo('معاينة الهاتف', 'افتح المختبر واختر HTML، ثم غيّر العنوان والنص والزر في الكود. ستتحدث المعاينة أثناء الكتابة. معاينة Flutter الأصلية ليست متاحة بعد.', Icons.phone_android)),
        _toolCard(number: 6, title: 'بناء ملفات APK', subtitle: 'بناء نسخة الأكاديمية عبر GitHub Actions.', icon: Icons.android,
          onTap: () => _showInfo('بناء APK', 'كل تحديث يُرفع إلى المستودع يشغّل مسار البناء تلقائياً، وبعد نجاحه يظهر ملف APK ضمن Artifacts في GitHub Actions. بناء مشاريع Flutter التي ينشئها المستخدم داخل التطبيق يحتاج خدمة بناء منفصلة ولم يُفعّل بعد.', Icons.android)),
        _toolCard(number: 7, title: 'مكتبة المشاريع العملية', subtitle: 'احفظ مشاريعك التدريبية وارجع إليها متى شئت.', icon: Icons.folder_open,
          onTap: _addProject),
        _toolCard(number: 8, title: 'الاختبارات والتحديات', subtitle: 'اختبر فهمك بسؤال تفاعلي مع تصحيح فوري.', icon: Icons.quiz_outlined,
          onTap: _openChallenge),
        _toolCard(number: 9, title: 'دفتر الملاحظات', subtitle: 'أضف ملاحظاتك واحفظها محلياً.', icon: Icons.note_alt_outlined,
          onTap: _addNote),
        _toolCard(number: 10, title: 'التعلم دون إنترنت', subtitle: 'الدروس والبيانات المضمّنة تعمل دون اتصال.', icon: Icons.wifi_off,
          onTap: () => _showInfo('التعلم دون إنترنت', 'محتوى الدروس والبيانات المضمّنة في نسخة التطبيق متاح محلياً. بعض خدمات البناء أو أي خدمة خارجية تحتاج اتصالاً بالإنترنت.', Icons.wifi_off)),
        if (_notes.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('ملاحظاتي المحفوظة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _ink)),
          ..._notes.asMap().entries.map((entry) => Card(child: ListTile(
            title: Text(entry.value),
            trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
              setState(() => _notes.removeAt(entry.key));
              await _saveNotes();
            }),
          ))),
        ],
        if (_projects.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('مشاريعي المحفوظة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _ink)),
          ..._projects.asMap().entries.map((entry) => Card(child: ListTile(
            leading: const Icon(Icons.folder, color: _green),
            title: Text(entry.value['name'] ?? 'مشروع'),
            subtitle: Text(entry.value['code'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
              setState(() => _projects.removeAt(entry.key));
              await _saveProjects();
            }),
          ))),
        ],
      ]),
    ));
  }
}
