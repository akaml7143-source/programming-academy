import 'package:material_ui/material_ui.dart';

class VisualTopic {
  const VisualTopic({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleAr,
    required this.explanationEn,
    required this.explanationAr,
    required this.diagram,
    required this.code,
    required this.codeAr,
  });

  final String id;
  final String category;
  final String titleEn;
  final String titleAr;
  final String explanationEn;
  final String explanationAr;
  final String diagram;
  final String code;
  final String codeAr;
}

const List<VisualTopic> _visualTopics = [
  VisualTopic(
    id: 'program-flow',
    category: 'الأساسيات',
    titleEn: 'How a program works',
    titleAr: 'كيف يعمل البرنامج؟',
    explanationEn: 'A program receives input, processes it, and produces an output.',
    explanationAr: 'يستقبل البرنامج بيانات، ثم يعالجها، وبعدها يعرض النتيجة.',
    diagram: 'flow',
    code: 'name = input("Your name: ")\\nprint("Hello, " + name)',
    codeAr: 'اقرأ اسم المستخدم، ثم اطبع رسالة ترحيب باسمه.',
  ),
  VisualTopic(
    id: 'variables',
    category: 'الأساسيات',
    titleEn: 'Variables and data',
    titleAr: 'المتغيرات وأنواع البيانات',
    explanationEn: 'A variable is a named place that holds a value.',
    explanationAr: 'المتغير اسم نستخدمه للإشارة إلى قيمة محفوظة، مثل نص أو رقم أو قيمة منطقية.',
    diagram: 'variables',
    code: 'name = "Sara"\\nage = 18\\nis_learning = True',
    codeAr: 'ثلاثة متغيرات: نص للاسم، ورقم للعمر، وقيمة منطقية لحالة التعلم.',
  ),
  VisualTopic(
    id: 'conditions',
    category: 'الأساسيات',
    titleEn: 'Making decisions',
    titleAr: 'الشروط واتخاذ القرار',
    explanationEn: 'A condition chooses which path the program follows.',
    explanationAr: 'يفحص البرنامج شرطاً، ثم يختار المسار المناسب حسب كون النتيجة صحيحة أو خاطئة.',
    diagram: 'condition',
    code: 'if score >= 50:\\n    print("Passed")\\nelse:\\n    print("Try again")',
    codeAr: 'إذا كانت الدرجة 50 أو أكثر اطبع ناجح، وإلا اطبع حاول مرة أخرى.',
  ),
  VisualTopic(
    id: 'loops',
    category: 'الأساسيات',
    titleEn: 'Loops and repetition',
    titleAr: 'الحلقات والتكرار',
    explanationEn: 'A loop repeats instructions while a rule allows it.',
    explanationAr: 'تكرر الحلقة مجموعة تعليمات، إما عدداً محدداً من المرات أو ما دام الشرط متحققاً.',
    diagram: 'loop',
    code: 'for number in range(1, 4):\\n    print(number)',
    codeAr: 'كرر الطباعة للأعداد من 1 إلى 3.',
  ),
  VisualTopic(
    id: 'functions',
    category: 'الأساسيات',
    titleEn: 'Reusable functions',
    titleAr: 'الدوال وإعادة استخدام الكود',
    explanationEn: 'A function groups instructions under a reusable name.',
    explanationAr: 'الدالة تجمع تعليمات في مكان واحد حتى نستدعيها عند الحاجة بدلاً من تكرار الكود.',
    diagram: 'function',
    code: 'def add(a, b):\\n    return a + b\\n\\nprint(add(2, 3))',
    codeAr: 'أنشئ دالة تجمع عددين، ثم استدعها واعرض ناتجها.',
  ),
  VisualTopic(
    id: 'web-stack',
    category: 'الويب',
    titleEn: 'The three web building blocks',
    titleAr: 'مكوّنات بناء موقع الإنترنت',
    explanationEn: 'HTML structures content, CSS styles it, and JavaScript adds behavior.',
    explanationAr: 'تحدد HTML بنية الصفحة، وتنسق CSS شكلها، وتضيف JavaScript التفاعل والحركة.',
    diagram: 'web',
    code: '<h1>Hello</h1>\\n<p>My first page</p>',
    codeAr: 'أنشئ عنواناً وفقرة باستخدام HTML؛ ثم تتعلم تنسيقهما بـ CSS والتفاعل معهما بـ JavaScript.',
  ),
  VisualTopic(
    id: 'flutter-tree',
    category: 'التطبيقات',
    titleEn: 'Flutter widget tree',
    titleAr: 'شجرة عناصر Flutter',
    explanationEn: 'Flutter screens are built by nesting small widgets into a tree.',
    explanationAr: 'تُبنى واجهة Flutter من عناصر صغيرة متداخلة؛ عنصر رئيسي يحتوي عناصر فرعية.',
    diagram: 'flutter',
    code: 'MaterialApp(\\n  home: Scaffold(\\n    body: Text("Hello"),\\n  ),\\n)',
    codeAr: 'تطبيق يحتوي شاشة، والشاشة تحتوي في جسمها عنصراً يعرض نصاً.',
  ),
  VisualTopic(
    id: 'app-architecture',
    category: 'التطبيقات',
    titleEn: 'How an app talks to a server',
    titleAr: 'كيف يتواصل التطبيق مع الخادم؟',
    explanationEn: 'The app sends a request; a server processes it and may read or save data.',
    explanationAr: 'يرسل التطبيق طلباً، ويعالجه الخادم، وقد يقرأ البيانات أو يحفظها في قاعدة البيانات، ثم يعيد النتيجة.',
    diagram: 'architecture',
    code: 'App → API → Server → Database',
    codeAr: 'هذا رسم توضيحي لمسار البيانات، وليس كوداً قابلاً للتنفيذ.',
  ),
  VisualTopic(
    id: 'git-flow',
    category: 'الاحتراف',
    titleEn: 'A safe Git workflow',
    titleAr: 'دورة العمل باستخدام Git',
    explanationEn: 'Edit files, review changes, commit a snapshot, and push it to a remote repository.',
    explanationAr: 'عدّل الملفات، وراجع التغييرات، ثم احفظها في Commit وارفعها إلى المستودع البعيد.',
    diagram: 'git',
    code: 'git status\\ngit add .\\ngit commit -m "My change"\\ngit push',
    codeAr: 'افحص التغييرات، جهّزها، احفظ لقطة منها، ثم ارفعها إلى GitHub.',
  ),
  VisualTopic(
    id: 'app-release',
    category: 'الاحتراف',
    titleEn: 'From code to an app',
    titleAr: 'من كتابة الكود إلى تطبيق جاهز',
    explanationEn: 'Plan, design, code, test, build, and release a project in clear stages.',
    explanationAr: 'ابدأ بتحديد الفكرة، ثم صمّم الواجهات، واكتب الكود، واختبره، وابنِ ملف التطبيق، وبعدها جهّزه للنشر.',
    diagram: 'release',
    code: 'flutter analyze\\nflutter test\\nflutter build apk --release',
    codeAr: 'افحص الكود، وشغّل الاختبارات، ثم أنشئ نسخة Android النهائية.',
  ),
];

class VisualLibraryScreen extends StatefulWidget {
  const VisualLibraryScreen({super.key});

  @override
  State<VisualLibraryScreen> createState() => _VisualLibraryScreenState();
}

class _VisualLibraryScreenState extends State<VisualLibraryScreen> {
  String selectedCategory = 'الكل';

  static const categories = ['الكل', 'الأساسيات', 'الويب', 'التطبيقات', 'الاحتراف'];

  @override
  Widget build(BuildContext context) {
    final topics = selectedCategory == 'الكل'
        ? _visualTopics
        : _visualTopics.where((topic) => topic.category == selectedCategory).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المكتبة الصورية'),
          actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 16), child: Icon(Icons.auto_awesome, color: Color(0xFF087F5B)))],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Color(0xFF075D46), Color(0xFF0D8967)],
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('افهم البرمجة بعينك', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text('Visual learning library', textDirection: TextDirection.ltr, style: TextStyle(color: Color(0xFFD6F3E7), fontSize: 13)),
                      SizedBox(height: 4),
                      Text('مخططات ورسومات مبسطة تشرح المفاهيم قبل أن تكتب الكود بنفسك.', style: TextStyle(color: Colors.white, height: 1.6)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text('اختر المجال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((category) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selectedCategory == category,
                        onSelected: (_) => setState(() => selectedCategory = category),
                      ),
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 700 ? 3 : constraints.maxWidth >= 430 ? 2 : 1;
                    final itemWidth = (constraints.maxWidth - (columns - 1) * 12) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: topics.map((topic) => SizedBox(
                        width: itemWidth,
                        child: _VisualTopicCard(
                          topic: topic,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => VisualTopicDetailsScreen(topic: topic)),
                          ),
                        ),
                      )).toList(),
                    );
                  },
                ),
                const SizedBox(height: 20),
                const _ProjectJourneyCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VisualTopicCard extends StatelessWidget {
  const _VisualTopicCard({required this.topic, required this.onTap});

  final VisualTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 106,
                decoration: BoxDecoration(color: const Color(0xFFF0F7F3), borderRadius: BorderRadius.circular(15)),
                child: _DiagramPreview(type: topic.diagram),
              ),
              const SizedBox(height: 12),
              Text(topic.category, style: const TextStyle(color: Color(0xFF087F5B), fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(topic.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 3),
              Text(topic.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Spacer(),
                  Text('شاهد الشرح', style: TextStyle(color: Color(0xFF087F5B), fontWeight: FontWeight.w600, fontSize: 12)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_back_rounded, color: Color(0xFF087F5B), size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VisualTopicDetailsScreen extends StatelessWidget {
  const VisualTopicDetailsScreen({super.key, required this.topic});

  final VisualTopic topic;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(topic.titleAr, maxLines: 1, overflow: TextOverflow.ellipsis)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(topic.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 5),
                Text(topic.titleAr, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('الرسم التوضيحي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 14),
                        Container(
                          constraints: const BoxConstraints(minHeight: 190),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFFF0F7F3), borderRadius: BorderRadius.circular(18)),
                          child: _DiagramPreview(type: topic.diagram, large: true),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('الفكرة ببساطة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text(topic.explanationEn, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: const TextStyle(color: Colors.blueGrey, height: 1.5)),
                        const SizedBox(height: 6),
                        Text(topic.explanationAr, style: const TextStyle(height: 1.7, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('مثال برمجي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(14)),
                          child: SelectableText(topic.code, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Color(0xFFB8F0D4), height: 1.6)),
                        ),
                        const SizedBox(height: 8),
                        Text(topic.codeAr, style: const TextStyle(height: 1.6)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagramPreview extends StatelessWidget {
  const _DiagramPreview({required this.type, this.large = false});

  final String type;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final scale = large ? 1.0 : 0.64;
    Widget node(String label, IconData icon, Color color) => Container(
      padding: EdgeInsets.symmetric(horizontal: 9 * scale, vertical: 9 * scale),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22 * scale),
          SizedBox(height: 4 * scale),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.bold, color: const Color(0xFF244438))),
        ],
      ),
    );
    Widget arrow() => Icon(Icons.arrow_back_rounded, size: 20 * scale, color: const Color(0xFF7B9A8B));
    Widget labelBox(String text, Color color) => Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 10 * scale),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.4))),
      child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.bold, color: const Color(0xFF244438))),
    );

    switch (type) {
      case 'flow':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 7 * scale, runSpacing: 10, children: [
          node('إدخال', Icons.input, const Color(0xFF2378A5)), arrow(),
          node('معالجة', Icons.settings_suggest, const Color(0xFF087F5B)), arrow(),
          node('إخراج', Icons.output, const Color(0xFFB7791F)),
        ]));
      case 'variables':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 10 * scale, runSpacing: 10, children: [
          labelBox('name\\n"سارة"', const Color(0xFF2378A5)),
          labelBox('age\\n18', const Color(0xFFB7791F)),
          labelBox('isReady\\ntrue', const Color(0xFF087F5B)),
        ]));
      case 'condition':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          labelBox('هل الدرجة ≥ 50 ؟', const Color(0xFF8A55B5)),
          Icon(Icons.call_split, size: 28 * scale, color: const Color(0xFF7B9A8B)),
          Wrap(alignment: WrapAlignment.center, spacing: 18, children: [
            Column(children: [const Text('نعم', style: TextStyle(color: Color(0xFF087F5B), fontWeight: FontWeight.bold)), labelBox('ناجح', const Color(0xFF087F5B))]),
            Column(children: [const Text('لا', style: TextStyle(color: Color(0xFFB34E42), fontWeight: FontWeight.bold)), labelBox('حاول ثانية', const Color(0xFFB34E42))]),
          ]),
        ]));
      case 'loop':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.repeat_rounded, size: 48 * scale, color: const Color(0xFF087F5B)),
          labelBox('1  ←  2  ←  3', const Color(0xFF087F5B)),
          const SizedBox(height: 6),
          Text('تتكرر التعليمات ثم تنتهي', style: TextStyle(fontSize: 11 * scale, color: const Color(0xFF52645C))),
        ]));
      case 'function':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8 * scale, children: [
          labelBox('مدخلات\\n2 ، 3', const Color(0xFF2378A5)), arrow(),
          node('الدالة', Icons.functions, const Color(0xFF8A55B5)), arrow(),
          labelBox('الناتج\\n5', const Color(0xFF087F5B)),
        ]));
      case 'web':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 8 * scale, children: [
          node('HTML\\nالبنية', Icons.account_tree, const Color(0xFFE08035)),
          node('CSS\\nالتنسيق', Icons.palette, const Color(0xFF2378A5)),
          node('JavaScript\\nالتفاعل', Icons.bolt, const Color(0xFFB18A19)),
        ]));
      case 'flutter':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          labelBox('MaterialApp', const Color(0xFF2378A5)),
          Icon(Icons.arrow_downward, color: const Color(0xFF7B9A8B), size: 20 * scale),
          labelBox('Scaffold', const Color(0xFF087F5B)),
          Icon(Icons.arrow_downward, color: const Color(0xFF7B9A8B), size: 20 * scale),
          labelBox('Text  •  Button  •  Image', const Color(0xFF8A55B5)),
        ]));
      case 'architecture':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6 * scale, runSpacing: 8, children: [
          node('التطبيق', Icons.phone_android, const Color(0xFF2378A5)), arrow(),
          node('API', Icons.swap_horiz, const Color(0xFF8A55B5)), arrow(),
          node('الخادم', Icons.dns, const Color(0xFF087F5B)), arrow(),
          node('البيانات', Icons.storage, const Color(0xFFB7791F)),
        ]));
      case 'git':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8 * scale, runSpacing: 8, children: [
          labelBox('تعديل', const Color(0xFF2378A5)), arrow(),
          labelBox('Commit', const Color(0xFF8A55B5)), arrow(),
          labelBox('Push', const Color(0xFF087F5B)),
        ]));
      default:
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8 * scale, runSpacing: 8, children: [
          node('فكرة', Icons.lightbulb_outline, const Color(0xFFB7791F)), arrow(),
          node('تصميم', Icons.design_services, const Color(0xFF2378A5)), arrow(),
          node('كود', Icons.code, const Color(0xFF8A55B5)), arrow(),
          node('اختبار', Icons.bug_report, const Color(0xFF087F5B)), arrow(),
          node('تطبيق', Icons.rocket_launch, const Color(0xFFB7791F)),
        ]));
    }
  }
}

class _ProjectJourneyCard extends StatelessWidget {
  const _ProjectJourneyCard();

  static const steps = [
    '١. اختيار فكرة وحل مشكلة واضحة',
    '٢. رسم الشاشات وتحديد تجربة المستخدم',
    '٣. تصميم البيانات وطريقة حفظها',
    '٤. كتابة الواجهات والمنطق البرمجي',
    '٥. ربط الخدمات وقاعدة البيانات عند الحاجة',
    '٦. اختبار التطبيق وإصلاح الأخطاء',
    '٧. بناء APK وتجربته على الهاتف',
    '٨. تجهيز الإصدار والنشر والصيانة',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('رحلتك من الفكرة إلى التطبيق', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
            const Text('From idea to a real application', textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 12),
            ...steps.asMap().entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.check_circle_outline, color: Color(0xFF087F5B), size: 19),
                const SizedBox(width: 8),
                Expanded(child: Text(entry.value, style: const TextStyle(height: 1.5))),
              ]),
            )),
          ],
        ),
      ),
    );
  }
}
