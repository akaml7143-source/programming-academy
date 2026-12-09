import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Question {
  const _Question(this.title, this.prompt, this.options, this.answer, this.explanation);
  final String title;
  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;
}

const _questions = <_Question>[
  _Question('Variable — متغير', 'ما وظيفة المتغير؟', ['تخزين قيمة', 'إطفاء الجهاز', 'رسم صورة'], 0, 'المتغير اسم نستخدمه للاحتفاظ بقيمة مثل عدد أو نص.'),
  _Question('Algorithm — خوارزمية', 'ما الخوارزمية؟', ['لون الواجهة', 'خطوات مرتبة لحل مشكلة', 'اسم جهاز'], 1, 'الخوارزمية خطوات واضحة ومرتبة للوصول إلى نتيجة.'),
  _Question('print() — الطباعة', 'ما وظيفة print() في Python؟', ['حذف ملف', 'عرض معلومة', 'إنشاء مجلد'], 1, 'تُستخدم print() لعرض النص أو القيمة في مخرجات البرنامج.'),
  _Question('String — نص', 'أي نوع يخزن النصوص في Dart؟', ['String', 'int', 'bool'], 0, 'String يمثل البيانات النصية مثل الأسماء والجمل.'),
  _Question('Condition — شرط', 'لماذا نستخدم if؟', ['لاتخاذ قرار وفق شرط', 'لتغيير الجهاز', 'لحفظ صورة'], 0, 'if تنفذ جزءاً من الكود عندما يتحقق الشرط.'),
  _Question('Loop — حلقة تكرار', 'ما فائدة for؟', ['إغلاق التطبيق', 'تكرار تعليمات', 'تغيير الخط'], 1, 'حلقة for تساعد على تكرار التعليمات وفق عدد أو عناصر.'),
  _Question('Function — دالة', 'ما فائدة الدالة؟', ['تجميع خطوات قابلة لإعادة الاستخدام', 'زيادة الذاكرة', 'حذف البيانات'], 0, 'الدالة تنظم التعليمات تحت اسم واحد ليسهل إعادة استخدامها.'),
  _Question('HTML — بنية الصفحة', 'ما دور HTML؟', ['تنسيق الألوان فقط', 'بناء محتوى الصفحة', 'إدارة الهاتف'], 1, 'HTML تنظّم العناوين والفقرات والأزرار داخل صفحة الويب.'),
  _Question('CSS — التنسيق', 'ما دور CSS؟', ['تنسيق عناصر الصفحة', 'تخزين الحسابات', 'تشغيل Python'], 0, 'CSS تتحكم بالألوان والخطوط والمسافات وتخطيط الصفحة.'),
  _Question('JavaScript — التفاعل', 'أي لغة تضيف تفاعلاً لصفحة الويب؟', ['HTML', 'CSS', 'JavaScript'], 2, 'JavaScript تستجيب للنقر وتحدّث محتوى الصفحة.'),
  _Question('Widget — عنصر واجهة', 'ما هو Widget في Flutter؟', ['قاعدة بيانات', 'لبنة لبناء الواجهة', 'صورة فقط'], 1, 'النص والزر والأيقونة كلها أمثلة على Widgets.'),
  _Question('Database — قاعدة بيانات', 'لماذا نستخدم قاعدة البيانات؟', ['لتخزين وتنظيم البيانات', 'لتغيير سطوع الشاشة', 'لرسم الأيقونات'], 0, 'قاعدة البيانات تحفظ معلومات التطبيق بصورة منظمة.'),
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مركز التحديات والاختبارات'),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: Center(child: Text('أفضل نتيجة: \$_best/\${_questions.length}')),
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
                            Text('\${_index + 1}/\${_questions.length}'),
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
                                Text(question.prompt, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
                                            Expanded(child: Text(entry.value)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                if (_checked) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    _selected == question.answer
                                        ? 'إجابة صحيحة. \${question.explanation}'
                                        : 'الإجابة الصحيحة: \${question.options[question.answer]}. \${question.explanation}',
                                    style: const TextStyle(color: Color(0xFF087F5B), height: 1.6),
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
                            _checked
                                ? (_index == _questions.length - 1 ? 'عرض النتيجة' : 'السؤال التالي')
                                : 'تحقق من الإجابة',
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
            const Text('أكملت التحدي!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23)),
            const SizedBox(height: 10),
            Text('نتيجتك: \$_score من \${_questions.length} — $percentage%', style: const TextStyle(fontSize: 18, color: Color(0xFF087F5B))),
            const SizedBox(height: 8),
            Text('أفضل نتيجة محفوظة: \$_best من \${_questions.length}'),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.refresh), label: const Text('إعادة التحدي')),
          ],
        ),
      ),
    );
  }
}
