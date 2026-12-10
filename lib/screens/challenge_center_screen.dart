import '../services/academy_locale.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Question {
  const _Question(
    this.title,
    this.prompt,
    this.options,
    this.answer,
    this.explanation, {
    required this.promptEn,
    required this.optionsEn,
    required this.explanationEn,
  });

  final String title;
  final String prompt;
  final String promptEn;
  final List<String> options;
  final List<String> optionsEn;
  final int answer;
  final String explanation;
  final String explanationEn;
}

const _questions = <_Question>[
  _Question('Variable — متغير', 'ما وظيفة المتغير؟', ['تخزين قيمة', 'إطفاء الجهاز', 'رسم صورة'], 0,
      'المتغير اسم نستخدمه للاحتفاظ بقيمة مثل عدد أو نص.',
      promptEn: 'What is the purpose of a variable?',
      optionsEn: ['Store a value', 'Turn off a device', 'Draw a picture'],
      explanationEn: 'A variable is a named place used to keep a value such as a number or text.'),
  _Question('Algorithm — خوارزمية', 'ما الخوارزمية؟', ['لون الواجهة', 'خطوات مرتبة لحل مشكلة', 'اسم جهاز'], 1,
      'الخوارزمية خطوات واضحة ومرتبة للوصول إلى نتيجة.',
      promptEn: 'What is an algorithm?',
      optionsEn: ['A user interface color', 'Ordered steps to solve a problem', 'A device name'],
      explanationEn: 'An algorithm is a clear sequence of steps used to reach a result.'),
  _Question('print() — الطباعة', 'ما وظيفة print() في Python؟', ['حذف ملف', 'عرض معلومة', 'إنشاء مجلد'], 1,
      'تُستخدم print() لعرض النص أو القيمة في مخرجات البرنامج.',
      promptEn: 'What does print() do in Python?',
      optionsEn: ['Delete a file', 'Display information', 'Create a folder'],
      explanationEn: 'print() displays text or a value in the program output.'),
  _Question('String — نص', 'أي نوع يخزن النصوص في Dart؟', ['String', 'int', 'bool'], 0,
      'String يمثل البيانات النصية مثل الأسماء والجمل.',
      promptEn: 'Which Dart type stores text?',
      optionsEn: ['String', 'int', 'bool'],
      explanationEn: 'String represents text such as names and sentences.'),
  _Question('Condition — شرط', 'لماذا نستخدم if؟', ['لاتخاذ قرار وفق شرط', 'لتغيير الجهاز', 'لحفظ صورة'], 0,
      'if تنفذ جزءاً من الكود عندما يتحقق الشرط.',
      promptEn: 'Why do we use if?',
      optionsEn: ['Choose a path based on a condition', 'Change a device', 'Save an image'],
      explanationEn: 'if runs a section of code when its condition is true.'),
  _Question('Loop — حلقة تكرار', 'ما فائدة for؟', ['إغلاق التطبيق', 'تكرار تعليمات', 'تغيير الخط'], 1,
      'حلقة for تساعد على تكرار التعليمات وفق عدد أو عناصر.',
      promptEn: 'What is for commonly used for?',
      optionsEn: ['Close an app', 'Repeat instructions', 'Change a font'],
      explanationEn: 'A for loop repeats instructions for a sequence or a defined range.'),
  _Question('Function — دالة', 'ما فائدة الدالة؟', ['تجميع خطوات قابلة لإعادة الاستخدام', 'زيادة الذاكرة', 'حذف البيانات'], 0,
      'الدالة تنظم التعليمات تحت اسم واحد ليسهل إعادة استخدامها.',
      promptEn: 'What is the benefit of a function?',
      optionsEn: ['Group reusable instructions', 'Increase memory', 'Delete data'],
      explanationEn: 'A function groups instructions under one name so they can be reused.'),
  _Question('HTML — بنية الصفحة', 'ما دور HTML؟', ['تنسيق الألوان فقط', 'بناء محتوى الصفحة', 'إدارة الهاتف'], 1,
      'HTML تنظّم العناوين والفقرات والأزرار داخل صفحة الويب.',
      promptEn: 'What is the role of HTML?',
      optionsEn: ['Style colors only', 'Structure page content', 'Manage a phone'],
      explanationEn: 'HTML structures headings, paragraphs, buttons, and other page content.'),
  _Question('CSS — التنسيق', 'ما دور CSS؟', ['تنسيق عناصر الصفحة', 'تخزين الحسابات', 'تشغيل Python'], 0,
      'CSS تتحكم بالألوان والخطوط والمسافات وتخطيط الصفحة.',
      promptEn: 'What is the role of CSS?',
      optionsEn: ['Style page elements', 'Store calculations', 'Run Python'],
      explanationEn: 'CSS controls colors, fonts, spacing, and page layout.'),
  _Question('JavaScript — التفاعل', 'أي لغة تضيف تفاعلاً لصفحة الويب؟', ['HTML', 'CSS', 'JavaScript'], 2,
      'JavaScript تستجيب للنقر وتحدّث محتوى الصفحة.',
      promptEn: 'Which language adds behavior to a web page?',
      optionsEn: ['HTML', 'CSS', 'JavaScript'],
      explanationEn: 'JavaScript responds to events and can update page content.'),
  _Question('Widget — عنصر واجهة', 'ما هو Widget في Flutter؟', ['قاعدة بيانات', 'لبنة لبناء الواجهة', 'صورة فقط'], 1,
      'النص والزر والأيقونة كلها أمثلة على Widgets.',
      promptEn: 'What is a Widget in Flutter?',
      optionsEn: ['A database', 'A building block of the interface', 'Only an image'],
      explanationEn: 'Text, buttons, and icons are all examples of Flutter widgets.'),
  _Question('Database — قاعدة بيانات', 'لماذا نستخدم قاعدة البيانات؟', ['لتخزين وتنظيم البيانات', 'لتغيير سطوع الشاشة', 'لرسم الأيقونات'], 0,
      'قاعدة البيانات تحفظ معلومات التطبيق بصورة منظمة.',
      promptEn: 'Why do applications use databases?',
      optionsEn: ['Store and organize data', 'Change screen brightness', 'Draw icons'],
      explanationEn: 'A database stores application information in an organized way.'),
  _Question('List index — فهرس القائمة', 'ما فهرس أول عنصر في قائمة Python؟', ['0', '1', '-1'], 0,
      'تبدأ فهارس القوائم في Python من الصفر.',
      promptEn: 'What is the index of the first Python list item?',
      optionsEn: ['0', '1', '-1'],
      explanationEn: 'Python list indexes start at zero.'),
  _Question('Boolean — قيمة منطقية', 'أي قيمة تمثل الصواب في Python؟', ['"yes"', 'True', '1.5'], 1,
      'القيمة True تمثل الصواب، وFalse تمثل الخطأ.',
      promptEn: 'Which value represents true in Python?',
      optionsEn: ['"yes"', 'True', '1.5'],
      explanationEn: 'True represents the true Boolean value, while False represents false.'),
  _Question('Dart Future — نتيجة لاحقة', 'ماذا يمثل Future في Dart؟', ['نتيجة متاحة لاحقاً', 'صورة ثابتة', 'اسم متغير فقط'], 0,
      'يمثل Future نتيجة قد تكتمل في وقت لاحق.',
      promptEn: 'What does a Dart Future represent?',
      optionsEn: ['A result available later', 'A static image', 'Only a variable name'],
      explanationEn: 'A Future represents a value or error that becomes available later.'),
  _Question('Null safety — أمان null', 'ماذا يعني String? في Dart؟', ['نص أو null', 'عدد صحيح', 'قائمة دائماً'], 0,
      'تسمح علامة الاستفهام للنوع بأن يحتوي على null.',
      promptEn: 'What does String? mean in Dart?',
      optionsEn: ['A string or null', 'An integer', 'Always a list'],
      explanationEn: 'The question mark makes the type nullable.'),
  _Question('Flutter Row — صف', 'كيف يرتب Row العناصر عادة؟', ['أفقياً', 'عمودياً', 'حول دائرة'], 0,
      'يرتب Row العناصر على محور أفقي.',
      promptEn: 'How does Row arrange its children?',
      optionsEn: ['Horizontally', 'Vertically', 'Around a circle'],
      explanationEn: 'Row places its children along the horizontal axis.'),
  _Question('Flutter Column — عمود', 'كيف يرتب Column العناصر؟', ['أفقياً', 'عمودياً', 'عشوائياً'], 1,
      'يرتب Column العناصر على محور عمودي.',
      promptEn: 'How does Column arrange its children?',
      optionsEn: ['Horizontally', 'Vertically', 'Randomly'],
      explanationEn: 'Column places its children along the vertical axis.'),
  _Question('Git commit — حفظ التغيير', 'ما فائدة Commit في Git؟', ['حفظ لقطة من التغييرات', 'حذف المستودع', 'تغيير لغة البرمجة'], 0,
      'يحفظ Commit لقطة من التغييرات ضمن تاريخ المشروع.',
      promptEn: 'What does a Git commit do?',
      optionsEn: ['Save a snapshot of changes', 'Delete the repository', 'Change the programming language'],
      explanationEn: 'A commit records a snapshot of project changes in its history.'),
  _Question('API — واجهة برمجية', 'ما الذي تتيحه API؟', ['تواصل منظم بين الأنظمة', 'زيادة حجم الشاشة', 'تغيير لوحة المفاتيح'], 0,
      'تتيح API للأنظمة تبادل الطلبات والبيانات وفق قواعد محددة.',
      promptEn: 'What does an API provide?',
      optionsEn: ['Structured communication between systems', 'Increase screen size', 'Change the keyboard'],
      explanationEn: 'An API defines how software components request and exchange data.'),
  _Question('JSON — بيانات منظمة', 'أي صيغة تستخدم مفاتيح وقيم؟', ['JSON', 'PNG', 'MP3'], 0,
      'تستخدم JSON بنية المفاتيح والقيم لتمثيل البيانات.',
      promptEn: 'Which format uses key and value pairs?',
      optionsEn: ['JSON', 'PNG', 'MP3'],
      explanationEn: 'JSON represents structured data with objects made of key and value pairs.'),
  _Question('SQL WHERE — تصفية', 'ما وظيفة WHERE في SQL؟', ['تصفية الصفوف', 'تلوين الجدول', 'إنشاء أيقونة'], 0,
      'تحدد WHERE السجلات التي تحقق شرطاً معيناً.',
      promptEn: 'What does WHERE do in SQL?',
      optionsEn: ['Filter rows', 'Color a table', 'Create an icon'],
      explanationEn: 'WHERE selects records that match a condition.'),
  _Question('Testing — الاختبار', 'لماذا نكتب اختباراً برمجياً؟', ['للتحقق من السلوك المتوقع', 'لإخفاء الأخطاء', 'لتغيير اسم الملف'], 0,
      'يتحقق الاختبار من أن الكود يعطي النتائج المتوقعة.',
      promptEn: 'Why do developers write software tests?',
      optionsEn: ['Verify expected behavior', 'Hide errors', 'Rename a file'],
      explanationEn: 'Tests check whether code behaves as expected and help prevent regressions.'),
  _Question('Debugging — تصحيح الأخطاء', 'ما أول خطوة مفيدة عند ظهور خطأ؟', ['إعادة إنتاج المشكلة', 'حذف المشروع فوراً', 'تجاهل الرسالة'], 0,
      'إعادة إنتاج المشكلة تساعد على فهم الظروف التي تسببها.',
      promptEn: 'What is a useful first step when a bug appears?',
      optionsEn: ['Reproduce the issue', 'Delete the project immediately', 'Ignore the message'],
      explanationEn: 'Reproducing the issue helps identify the conditions that cause it.'),
  _Question('Responsive UI — تصميم متجاوب', 'ما معنى واجهة متجاوبة؟', ['تتكيف مع أحجام الشاشات', 'تعمل على لون واحد فقط', 'تحتاج شاشة كبيرة دائماً'], 0,
      'تغيّر الواجهة المتجاوبة ترتيب العناصر بحسب المساحة المتاحة.',
      promptEn: 'What is a responsive interface?',
      optionsEn: ['An interface that adapts to screen sizes', 'An interface with one color only', 'An interface that always needs a large screen'],
      explanationEn: 'A responsive interface adapts its layout to the available screen space.'),
  _Question('Security — الأمان', 'كيف ينبغي حفظ كلمات المرور؟', ['كنص مكشوف', 'بتجزئة مخصصة لكلمات المرور', 'داخل اسم الملف'], 1,
      'تستخدم التطبيقات الجادة خوارزميات مخصصة لتجزئة كلمات المرور ولا تحفظها كنص مكشوف.',
      promptEn: 'How should an application store passwords?',
      optionsEn: ['As plain text', 'With a purpose-built password hash', 'Inside a file name'],
      explanationEn: 'Applications should use a purpose-built password hashing method, not plain text.'),
  _Question('Validation — التحقق', 'متى نفحص مدخل المستخدم؟', ['قبل استخدامه أو حفظه', 'بعد حذف التطبيق', 'لا حاجة للفحص'], 0,
      'افحص النوع والصيغة والمدى عند حدود استقبال البيانات.',
      promptEn: 'When should user input be validated?',
      optionsEn: ['Before using or saving it', 'After deleting the app', 'It never needs checking'],
      explanationEn: 'Validate type, format, and range when data enters the application.'),
  _Question('Cache — تخزين مؤقت', 'ما فائدة Cache؟', ['توفير وصول أسرع لبيانات متكررة', 'حذف كل البيانات', 'استبدال قاعدة البيانات دائماً'], 0,
      'يحتفظ Cache بنسخة قريبة من البيانات المتكررة ويحتاج قواعد تحديث واضحة.',
      promptEn: 'What is a cache useful for?',
      optionsEn: ['Faster access to frequently used data', 'Delete all data', 'Always replace the database'],
      explanationEn: 'A cache keeps frequently used data nearby and needs clear freshness rules.'),
  _Question('Code review — مراجعة الكود', 'ما الهدف من مراجعة الكود؟', ['تحسين الصحة والوضوح قبل الدمج', 'زيادة عدد الملفات فقط', 'إخفاء التغييرات'], 0,
      'تكشف المراجعة المشكلات وتحسن القراءة والاختبارات قبل دمج التغيير.',
      promptEn: 'What is the goal of code review?',
      optionsEn: ['Improve correctness and clarity before merging', 'Only increase file count', 'Hide changes'],
      explanationEn: 'A review helps find issues and improve readability and tests before merging.'),
  _Question('Offline-first — العمل دون نت', 'كيف يواصل التطبيق عمله دون اتصال؟', ['الاعتماد على البيانات والميزات المحلية', 'حذف بيانات المستخدم', 'إغلاق كل الشاشات'], 0,
      'تسمح البيانات والموارد المدمجة محلياً باستمرار الميزات الأساسية دون شبكة.',
      promptEn: 'How can an app keep working offline?',
      optionsEn: ['Use locally stored data and bundled features', 'Delete user data', 'Close every screen'],
      explanationEn: 'Locally stored data and bundled resources keep core features available offline.'),
];

class ChallengeCenterScreen extends StatefulWidget {
  const ChallengeCenterScreen({super.key});

  @override
  State<ChallengeCenterScreen> createState() => _ChallengeCenterScreenState();
}

class _ChallengeCenterScreenState extends State<ChallengeCenterScreen> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  int _best = 0;
  bool _checked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _best = prefs.getInt('academy_challenge_best') ?? 0);
  }

  Future<void> _check() async {
    if (_selected == null || _checked) return;
    final correct = _selected == _questions[_index].answer;
    setState(() {
      _checked = true;
      if (correct) _score++;
    });
    if (_index == _questions.length - 1) {
      final prefs = await SharedPreferences.getInstance();
      final finalScore = _score;
      if (finalScore > _best) {
        await prefs.setInt('academy_challenge_best', finalScore);
        if (mounted) setState(() => _best = finalScore);
      }
    }
  }

  void _next() {
    if (!_checked) return;
    if (_index == _questions.length - 1) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _index++;
        _selected = null;
        _checked = false;
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _checked = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];
    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const AcademyUiText('مركز التحديات والاختبارات | Challenge Center'),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: Center(child: Text(academyEnglish.value ? 'Best score: $_best/${_questions.length}' : 'أفضل نتيجة: $_best/${_questions.length}')),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: _finished
                  ? _result()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: (_index + (_checked ? 1 : 0)) / _questions.length,
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('${_index + 1}/${_questions.length}'),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  question.title,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(color: Color(0xFF087F5B), fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(academyEnglish.value ? question.promptEn : question.prompt, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 5),
                                    if (!academyEnglish.value) Text(question.promptEn, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.blueGrey, fontSize: 13)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ...question.options.asMap().entries.map((entry) {
                                  final selected = _selected == entry.key;
                                  final right = entry.key == question.answer;
                                  final color = _checked && right
                                      ? const Color(0xFF087F5B)
                                      : _checked && selected
                                          ? const Color(0xFFB34E42)
                                          : const Color(0xFFE2EBE5);
                                  return Card(
                                    color: _checked && right ? const Color(0xFFE9F5ED) : Colors.white,
                                    child: InkWell(
                                      onTap: _checked ? null : () => setState(() => _selected = entry.key),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Padding(
                                        padding: const EdgeInsets.all(13),
                                        child: Row(
                                          children: [
                                            Icon(
                                              _checked && right
                                                  ? Icons.check_circle
                                                  : _checked && selected
                                                      ? Icons.cancel
                                                      : selected
                                                          ? Icons.radio_button_checked
                                                          : Icons.radio_button_off,
                                              color: color,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(academyEnglish.value ? question.optionsEn[entry.key] : entry.value, style: const TextStyle(fontWeight: FontWeight.w600)),
                                                  const SizedBox(height: 3),
                                                  if (!academyEnglish.value) Text(question.optionsEn[entry.key], textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                if (_checked) ...[
                                  const SizedBox(height: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        academyEnglish.value
                                            ? (_selected == question.answer ? 'Correct. ${question.explanationEn}' : 'Correct answer: ${question.optionsEn[question.answer]}. ${question.explanationEn}')
                                            : (_selected == question.answer ? 'إجابة صحيحة. ${question.explanation}' : 'الإجابة الصحيحة: ${question.options[question.answer]}. ${question.explanation}'),
                                        style: const TextStyle(color: Color(0xFF087F5B), height: 1.6),
                                      ),
                                      const SizedBox(height: 5),
                                      if (!academyEnglish.value) if (!academyEnglish.value) Text(
                                        _selected == question.answer
                                            ? 'Correct. ${question.explanationEn}'
                                            : 'Correct answer: ${question.optionsEn[question.answer]}. ${question.explanationEn}',
                                        textDirection: TextDirection.ltr,
                                        style: const TextStyle(color: Colors.blueGrey, height: 1.5, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: _checked ? _next : (_selected == null ? null : _check),
                          child: Text(
                            academyEnglish.value
                                ? (_checked ? (_index == _questions.length - 1 ? 'Show results' : 'Next question') : 'Check answer')
                                : (_checked ? (_index == _questions.length - 1 ? 'عرض النتيجة' : 'السؤال التالي') : 'تحقق من الإجابة'),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _result() {
    final percentage = (_score / _questions.length * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_outlined, size: 54, color: Color(0xFFB7791F)),
            const SizedBox(height: 12),
            const AcademyUiText('أكملت التحدي! | Challenge completed', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21)),
            const SizedBox(height: 10),
            Text(academyEnglish.value ? 'Your score: $_score of ${_questions.length} — $percentage%' : 'نتيجتك: $_score من ${_questions.length} — $percentage%', style: const TextStyle(fontSize: 18, color: Color(0xFF087F5B))),
            const SizedBox(height: 8),
            Text(academyEnglish.value ? 'Saved best score: $_best of ${_questions.length}' : 'أفضل نتيجة محفوظة: $_best من ${_questions.length}'),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.refresh), label: const AcademyUiText('إعادة التحدي')),
          ],
        ),
      ),
    );
  }
}
