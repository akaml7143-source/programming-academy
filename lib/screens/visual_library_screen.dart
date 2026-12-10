import '../services/academy_locale.dart';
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
    this.diagramSteps = const <String>[],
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
  final List<String> diagramSteps;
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
    code: 'name = input("Your name: ")\nprint("Hello, " + name)',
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
    code: 'name = "Sara"\nage = 18\nis_learning = True',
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
    code: 'if score >= 50:\n    print("Passed")\nelse:\n    print("Try again")',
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
    code: 'for number in range(1, 4):\n    print(number)',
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
    code: 'def add(a, b):\n    return a + b\n\nprint(add(2, 3))',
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
    code: '<h1>Hello</h1>\n<p>My first page</p>',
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
    code: 'MaterialApp(\n  home: Scaffold(\n    body: Text("Hello"),\n  ),\n)',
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
    code: 'git status\ngit add .\ngit commit -m "My change"\ngit push',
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
    code: 'flutter analyze\nflutter test\nflutter build apk --release',
    codeAr: 'افحص الكود، وشغّل الاختبارات، ثم أنشئ نسخة Android النهائية.',
  ),
  VisualTopic(
    id: 'algorithm',
    category: 'الخوارزميات',
    titleEn: 'Plan an algorithm',
    titleAr: 'خطوات تصميم الخوارزمية',
    explanationEn: 'A reliable algorithm defines the input, ordered actions, decisions, and expected output.',
    explanationAr: 'تحدد الخوارزمية الموثوقة المدخلات والخطوات المرتبة ونقاط القرار والمخرجات المتوقعة.',
    diagram: 'algorithm',
    code: 'INPUT value\\nPROCESS value\\nIF valid\\nOUTPUT result',
    codeAr: 'حدد المدخلات، عالجها، افحص الشروط، ثم اعرض النتيجة.',
  ),
  VisualTopic(
    id: 'arrays',
    category: 'Python',
    titleEn: 'Lists and indexes',
    titleAr: 'القوائم والفهارس',
    explanationEn: 'A list stores ordered items. The first item is at index zero.',
    explanationAr: 'تخزن القائمة عناصر مرتبة، ويكون فهرس أول عنصر صفراً.',
    diagram: 'arrays',
    code: 'colors = ["red", "green", "blue"]\\nprint(colors[0])',
    codeAr: 'أنشئ قائمة ألوان واعرض أول عنصر باستخدام الفهرس صفر.',
  ),
  VisualTopic(
    id: 'oop',
    category: 'Python',
    titleEn: 'Classes and objects',
    titleAr: 'العلاقة بين الصنف والكائن',
    explanationEn: 'A class describes a type; objects are instances created from that class.',
    explanationAr: 'يصف الصنف نوعاً من الكائنات، والكائن نسخة يتم إنشاؤها من ذلك الصنف.',
    diagram: 'oop',
    code: 'class Student:\\n    pass\\nstudent = Student()',
    codeAr: 'عرّف صنف Student ثم أنشئ كائناً منه.',
  ),
  VisualTopic(
    id: 'dart-null',
    category: 'Dart',
    titleEn: 'Nullable values',
    titleAr: 'القيم الاختيارية في Dart',
    explanationEn: 'A nullable type can hold null; a fallback keeps the program prepared for missing values.',
    explanationAr: 'يمكن للنوع الاختياري أن يحمل null، وتوفر القيمة البديلة معالجة عند غياب القيمة.',
    diagram: 'dart-null',
    code: 'String? nickname;\\nfinal name = nickname ?? "Learner";',
    codeAr: 'عرّف قيمة اختيارية واستخدم اسماً افتراضياً عند عدم توفرها.',
  ),
  VisualTopic(
    id: 'async',
    category: 'Dart',
    titleEn: 'Asynchronous tasks',
    titleAr: 'تسلسل العمليات غير المتزامنة',
    explanationEn: 'A Future completes later; async and await make the waiting flow readable.',
    explanationAr: 'تكتمل Future لاحقاً، وتجعل async وawait تسلسل الانتظار أوضح.',
    diagram: 'async',
    code: 'final result = await loadData();\\nshow(result);',
    codeAr: 'انتظر اكتمال تحميل البيانات ثم اعرض النتيجة داخل دالة غير متزامنة.',
  ),
  VisualTopic(
    id: 'flutter-state',
    category: 'Flutter',
    titleEn: 'State and rebuild',
    titleAr: 'تغير الحالة وإعادة بناء الواجهة',
    explanationEn: 'A user action changes state, and Flutter rebuilds the widgets that depend on it.',
    explanationAr: 'يغير تفاعل المستخدم الحالة، ثم يعيد Flutter بناء العناصر التي تعتمد عليها.',
    diagram: 'flutter-state',
    code: 'setState(() {\\n  counter++;\\n});',
    codeAr: 'حدّث قيمة العداد داخل setState حتى تظهر القيمة الجديدة في الواجهة.',
  ),
  VisualTopic(
    id: 'navigation',
    category: 'Flutter',
    titleEn: 'Screen navigation',
    titleAr: 'التنقل بين شاشات التطبيق',
    explanationEn: 'Navigation pushes a new route and pops it when the user returns.',
    explanationAr: 'يفتح التنقل شاشة جديدة، ثم يزيلها عند الرجوع إلى الشاشة السابقة.',
    diagram: 'navigation',
    code: 'Navigator.push(context, route);\\nNavigator.pop(context);',
    codeAr: 'افتح شاشة التفاصيل ثم ارجع إلى الشاشة السابقة.',
  ),
  VisualTopic(
    id: 'responsive',
    category: 'Flutter',
    titleEn: 'Responsive design',
    titleAr: 'التصميم المتجاوب',
    explanationEn: 'A responsive interface changes its layout to suit the available width.',
    explanationAr: 'يغير التصميم المتجاوب ترتيب الواجهة ليلائم العرض المتاح.',
    diagram: 'responsive',
    code: 'if (width > 700) {\\n  return WideLayout();\\n}\\nreturn CompactLayout();',
    codeAr: 'اعرض تخطيطاً واسعاً للشاشات الكبيرة وتخطيطاً مضغوطاً للهاتف.',
  ),
  VisualTopic(
    id: 'forms',
    category: 'الويب',
    titleEn: 'Form and validation',
    titleAr: 'النموذج والتحقق من البيانات',
    explanationEn: 'A form collects input and checks it before accepting a submission.',
    explanationAr: 'يجمع النموذج المدخلات ويفحصها قبل قبول الإرسال.',
    diagram: 'forms',
    code: '<label for="email">Email</label>\\n<input id="email" type="email" required>',
    codeAr: 'اربط التسمية بحقل البريد وحدد نوع الإدخال واجعله مطلوباً.',
  ),
  VisualTopic(
    id: 'sql',
    category: 'قواعد البيانات',
    titleEn: 'A relational database',
    titleAr: 'بنية قاعدة البيانات العلائقية',
    explanationEn: 'Tables store records; columns describe fields and keys identify rows.',
    explanationAr: 'تخزن الجداول السجلات، وتصف الأعمدة الحقول، وتحدد المفاتيح الصفوف.',
    diagram: 'sql',
    code: 'SELECT name FROM students WHERE score >= 50;',
    codeAr: 'اقرأ أسماء الطلاب الذين حصلوا على درجة 50 أو أكثر.',
  ),
  VisualTopic(
    id: 'joins',
    category: 'قواعد البيانات',
    titleEn: 'Joining tables',
    titleAr: 'ربط جداول قاعدة البيانات',
    explanationEn: 'A join combines related records by matching key columns.',
    explanationAr: 'يجمع الربط السجلات المرتبطة عبر مطابقة أعمدة المفاتيح.',
    diagram: 'joins',
    code: 'SELECT users.name, notes.title\\nFROM users\\nJOIN notes ON notes.user_id = users.id;',
    codeAr: 'اربط الملاحظات بصاحبها باستخدام معرف المستخدم.',
  ),
  VisualTopic(
    id: 'api',
    category: 'قواعد البيانات',
    titleEn: 'API request and response',
    titleAr: 'الطلب والاستجابة عبر API',
    explanationEn: 'A client sends a request to an endpoint and receives a response.',
    explanationAr: 'يرسل التطبيق طلباً إلى نقطة API ثم يستقبل استجابة من الخدمة.',
    diagram: 'api',
    code: 'GET /api/lessons\\n200 OK',
    codeAr: 'اطلب قائمة الدروس، ثم اقرأ حالة نجاح الاستجابة.',
  ),
  VisualTopic(
    id: 'auth',
    category: 'الأمان',
    titleEn: 'Identity and permissions',
    titleAr: 'الهوية والصلاحيات',
    explanationEn: 'Authentication identifies a user; authorization checks what the user may access.',
    explanationAr: 'تتحقق المصادقة من هوية المستخدم، وتحدد الصلاحيات ما يستطيع الوصول إليه.',
    diagram: 'auth',
    code: 'SIGN IN → VERIFY IDENTITY → CHECK RULES → ALLOW',
    codeAr: 'تحقق من الهوية ثم افحص قواعد السماح قبل الوصول إلى البيانات.',
  ),
  VisualTopic(
    id: 'ml',
    category: 'الذكاء الاصطناعي',
    titleEn: 'Machine learning stages',
    titleAr: 'مراحل التعلم الآلي',
    explanationEn: 'Models learn from training examples and are checked with unseen data.',
    explanationAr: 'تتعلم النماذج من أمثلة التدريب ثم تُفحص باستخدام بيانات لم ترها.',
    diagram: 'ml',
    code: 'DATA → TRAIN → VALIDATE → TEST',
    codeAr: 'جهّز البيانات ثم درّب النموذج وتحقق من أدائه واختبره.',
  ),
  VisualTopic(
    id: 'prompt',
    category: 'الذكاء الاصطناعي',
    titleEn: 'A strong AI prompt',
    titleAr: 'بناء تعليمة واضحة للذكاء الاصطناعي',
    explanationEn: 'A useful prompt includes context, a task, constraints, and an expected format.',
    explanationAr: 'تتضمن التعليمة المفيدة سياقاً ومهمة وقيوداً وشكلاً متوقعاً للإجابة.',
    diagram: 'prompt',
    code: 'CONTEXT + TASK + CONSTRAINTS + OUTPUT FORMAT',
    codeAr: 'حدد السياق والمهمة والقيود وشكل الإجابة المطلوب.',
  ),
  VisualTopic(
    id: 'git-branch',
    category: 'الاحتراف',
    titleEn: 'Branch-based collaboration',
    titleAr: 'العمل الجماعي باستخدام الفروع',
    explanationEn: 'A feature branch isolates work and a pull request supports review before merging.',
    explanationAr: 'يعزل فرع الميزة التغييرات، ويسمح طلب الدمج بمراجعتها قبل ضمها.',
    diagram: 'git-branch',
    code: 'git switch -c feature/example\\ngit commit -m "Add feature"',
    codeAr: 'أنشئ فرع ميزة ثم احفظ تغييراتها في Commit.',
  ),
  VisualTopic(
    id: 'testing',
    category: 'الاحتراف',
    titleEn: 'Testing pyramid',
    titleAr: 'هرم الاختبارات',
    explanationEn: 'Focused unit tests support broader widget and integration checks.',
    explanationAr: 'تدعم اختبارات الوحدات المحددة اختبارات الواجهات والتكامل الأوسع.',
    diagram: 'testing',
    code: 'UNIT → WIDGET → INTEGRATION',
    codeAr: 'ابدأ باختبار الأجزاء الصغيرة ثم الواجهات وبعدها تكامل التطبيق.',
  ),
  VisualTopic(
    id: 'debugging',
    category: 'الاحتراف',
    titleEn: 'Debugging loop',
    titleAr: 'دورة تصحيح الأخطاء',
    explanationEn: 'Reproduce, inspect, isolate, fix, and verify the issue.',
    explanationAr: 'أعد المشكلة، وافحصها، واعزل سببها، وأصلحها، ثم تحقق من الحل.',
    diagram: 'debugging',
    code: 'REPRODUCE → INSPECT → FIX → VERIFY',
    codeAr: 'اتبع خطوات ثابتة لتحديد سبب الخطأ والتأكد من إصلاحه.',
  ),
  VisualTopic(
    id: 'clean-architecture',
    category: 'الاحتراف',
    titleEn: 'Clean application layers',
    titleAr: 'طبقات بنية التطبيق النظيفة',
    explanationEn: 'Presentation, domain logic, repositories, and data sources have separate responsibilities.',
    explanationAr: 'تتوزع المسؤوليات بين العرض ومنطق العمل والمستودعات ومصادر البيانات.',
    diagram: 'clean-architecture',
    code: 'UI → DOMAIN → REPOSITORY → DATA',
    codeAr: 'مرر الطلب عبر طبقات واضحة بدلاً من جمع جميع المهام في مكان واحد.',
  ),
  VisualTopic(
    id: 'ci-cd',
    category: 'الاحتراف',
    titleEn: 'Automated delivery pipeline',
    titleAr: 'خطوات البناء والاختبار الآلي',
    explanationEn: 'A pipeline can analyze code, run tests, create a build, and publish an artifact.',
    explanationAr: 'يمكن لمسار آلي فحص الكود وتشغيل الاختبارات وإنشاء البناء ورفع ملف الناتج.',
    diagram: 'ci-cd',
    code: 'COMMIT → ANALYZE → TEST → BUILD → ARTIFACT',
    codeAr: 'كل تغيير يمر بفحص واختبارات ثم بناء قبل تسليم النسخة.',
  ),
  VisualTopic(
    id: 'offline-first',
    category: 'التطبيقات',
    titleEn: 'Offline-first application',
    titleAr: 'تصميم التطبيق للعمل دون إنترنت',
    explanationEn: 'Local data keeps core features available; synchronization can happen when a connection returns.',
    explanationAr: 'يحافظ التخزين المحلي على توفر الميزات الأساسية، ويمكن المزامنة عند عودة الاتصال.',
    diagram: 'offline-first',
    code: 'READ LOCAL → WORK OFFLINE → SYNC WHEN AVAILABLE',
    codeAr: 'اقرأ البيانات المحلية واعمل دون اتصال ثم زامن عند توفر الشبكة.',
  ),

  VisualTopic(
    id: 'stack-structure',
    category: 'الأساسيات',
    titleEn: 'Stack data structure',
    titleAr: 'بنية المكدس Stack',
    explanationEn: 'A stack follows Last In, First Out. The most recently added item is removed first.',
    explanationAr: 'يتبع المكدس مبدأ آخر عنصر يدخل هو أول عنصر يخرج، مثل رصّ الكتب فوق بعضها.',
    diagram: 'custom',
    diagramSteps: ['إضافة عنصر | Push', 'العنصر الأعلى | Top', 'إزالة الأعلى | Pop'],
    code: 'stack = []\nstack.append("A")\nstack.append("B")\nprint(stack.pop())',
    codeAr: 'أضف عنصرين إلى القائمة ثم أزل آخر عنصر أضيف إليها.',
  ),
  VisualTopic(
    id: 'queue-structure',
    category: 'الأساسيات',
    titleEn: 'Queue data structure',
    titleAr: 'بنية الطابور Queue',
    explanationEn: 'A queue follows First In, First Out. The earliest item waits at the front.',
    explanationAr: 'يتبع الطابور مبدأ أول عنصر يدخل هو أول عنصر يخرج، مثل الدور في طابور الانتظار.',
    diagram: 'custom',
    diagramSteps: ['دخول أولاً | Enqueue', 'مقدمة الطابور | Front', 'خروج أولاً | Dequeue'],
    code: 'from collections import deque\nqueue = deque(["A", "B"])\nqueue.append("C")\nprint(queue.popleft())',
    codeAr: 'أنشئ طابوراً وأضف إليه عنصراً ثم أخرج أول عنصر.',
  ),
  VisualTopic(
    id: 'sets',
    category: 'Python',
    titleEn: 'Sets and unique values',
    titleAr: 'المجموعات والقيم غير المكررة',
    explanationEn: 'A set stores unique values and is useful when duplicates should be removed.',
    explanationAr: 'تحتفظ المجموعة بالقيم غير المكررة، وتفيد عند إزالة التكرار من البيانات.',
    diagram: 'custom',
    diagramSteps: ['بيانات مكررة', 'تحويل إلى Set', 'قيم فريدة'],
    code: 'numbers = [1, 2, 2, 3, 3]\nunique_numbers = set(numbers)\nprint(sorted(unique_numbers))',
    codeAr: 'حوّل القائمة إلى مجموعة لإزالة التكرار ثم رتّب القيم واعرضها.',
  ),
  VisualTopic(
    id: 'dictionaries',
    category: 'Python',
    titleEn: 'Dictionary key and value',
    titleAr: 'القواميس والمفتاح والقيمة',
    explanationEn: 'A dictionary stores values under unique keys so data can be found by name.',
    explanationAr: 'يخزن القاموس القيم تحت مفاتيح، فتصل إلى المعلومة باسم المفتاح بدلاً من رقم الفهرس.',
    diagram: 'custom',
    diagramSteps: ['المفتاح | Key', 'القيمة | Value', 'استرجاع البيانات'],
    code: 'student = {"name": "Ali", "score": 95}\nprint(student["name"])',
    codeAr: 'أنشئ قاموس طالب يحتوي اسمه ودرجته ثم اقرأ قيمة الاسم.',
  ),
  VisualTopic(
    id: 'binary-search',
    category: 'الخوارزميات',
    titleEn: 'Binary search',
    titleAr: 'البحث الثنائي',
    explanationEn: 'Binary search repeatedly halves a sorted search range to locate a value efficiently.',
    explanationAr: 'يقسم البحث الثنائي نطاقاً مرتباً إلى نصفين في كل خطوة حتى يعثر على القيمة أو يثبت عدم وجودها.',
    diagram: 'custom',
    diagramSteps: ['نطاق مرتب', 'اختيار المنتصف', 'استبعاد نصف', 'تكرار حتى العثور'],
    code: 'values = [2, 4, 6, 8, 10]\ntarget = 8\nleft, right = 0, len(values) - 1\nwhile left <= right:\n    middle = (left + right) // 2\n    if values[middle] == target:\n        print(middle)\n        break\n    if values[middle] < target:\n        left = middle + 1\n    else:\n        right = middle - 1',
    codeAr: 'ابحث عن عنصر في قائمة مرتبة، وقلّص مجال البحث إلى النصف عند كل مقارنة.',
  ),
  VisualTopic(
    id: 'big-o',
    category: 'الخوارزميات',
    titleEn: 'Algorithm growth and Big O',
    titleAr: 'معدل نمو الخوارزمية Big O',
    explanationEn: 'Big O describes how work grows as input size increases. It helps compare approaches.',
    explanationAr: 'يصف Big O كيف يزداد وقت أو حجم العمل مع زيادة المدخلات، ويساعد على مقارنة الحلول.',
    diagram: 'custom',
    diagramSteps: ['حجم المدخلات', 'عدد العمليات', 'مقارنة النمو', 'اختيار أنسب حل'],
    code: 'for item in values:       # O(n)\n    print(item)\n\nfor left in values:       # O(n²)\n    for right in values:\n        print(left, right)',
    codeAr: 'الحلقة الواحدة تمر على العناصر مرة، والحلقتان المتداخلتان قد تنفذان عدداً أكبر من العمليات.',
  ),
  VisualTopic(
    id: 'recursion',
    category: 'الخوارزميات',
    titleEn: 'Recursion and the base case',
    titleAr: 'الاستدعاء الذاتي والحالة الأساسية',
    explanationEn: 'A recursive function calls itself with a smaller problem and must have a base case.',
    explanationAr: 'تستدعي الدالة نفسها بمشكلة أصغر، وتحتاج إلى حالة أساسية توقف الاستدعاءات.',
    diagram: 'custom',
    diagramSteps: ['مشكلة أكبر', 'تصغير المشكلة', 'حالة أساسية', 'عودة النتائج'],
    code: 'def factorial(number):\n    if number <= 1:\n        return 1\n    return number * factorial(number - 1)\n\nprint(factorial(5))',
    codeAr: 'احسب المضروب بالاستدعاء الذاتي، وتوقف عندما يصل العدد إلى واحد أو أقل.',
  ),
  VisualTopic(
    id: 'exceptions',
    category: 'Python',
    titleEn: 'Exceptions and error handling',
    titleAr: 'الاستثناءات ومعالجة الأخطاء',
    explanationEn: 'try and except handle expected runtime problems without hiding every failure.',
    explanationAr: 'تتيح try وexcept معالجة أخطاء متوقعة مثل إدخال نص بدلاً من رقم، مع إبقاء البرنامج واضحاً.',
    diagram: 'custom',
    diagramSteps: ['تنفيذ آمن | Try', 'حدث خطأ', 'معالجة | Except', 'متابعة واضحة'],
    code: 'try:\n    age = int(input("Age: "))\n    print(age)\nexcept ValueError:\n    print("Enter a whole number.")',
    codeAr: 'حاول تحويل المدخل إلى عدد صحيح، واعرض رسالة مفهومة إذا كان الإدخال غير صالح.',
  ),
  VisualTopic(
    id: 'inheritance',
    category: 'Python',
    titleEn: 'Object-oriented inheritance',
    titleAr: 'الوراثة في البرمجة كائنية التوجه',
    explanationEn: 'A child class can reuse and extend behavior from a parent class.',
    explanationAr: 'يسمح الوراثة لصنف فرعي بإعادة استخدام خصائص وسلوك الصنف الأساسي وتوسيعها.',
    diagram: 'custom',
    diagramSteps: ['الصنف الأساسي', 'وراثة السلوك', 'الصنف الفرعي', 'تخصيص إضافي'],
    code: 'class Animal:\n    def speak(self):\n        return "Sound"\n\nclass Dog(Animal):\n    def speak(self):\n        return "Woof"\n\nprint(Dog().speak())',
    codeAr: 'أنشئ صنفاً عاماً ثم صنفاً فرعياً يعيد تعريف الدالة بسلوك مناسب.',
  ),
  VisualTopic(
    id: 'encapsulation',
    category: 'Python',
    titleEn: 'Encapsulation and clear interfaces',
    titleAr: 'التغليف والواجهات الواضحة',
    explanationEn: 'Encapsulation keeps internal details behind a small, controlled public interface.',
    explanationAr: 'يجمع التغليف تفاصيل الكائن الداخلية خلف واجهة محددة حتى لا تتغير البيانات عشوائياً.',
    diagram: 'custom',
    diagramSteps: ['بيانات داخلية', 'واجهة عامة', 'تحقق من القيمة', 'نتيجة مضبوطة'],
    code: 'class Wallet:\n    def __init__(self):\n        self._balance = 0\n\n    def deposit(self, amount):\n        if amount > 0:\n            self._balance += amount\n\n    def balance(self):\n        return self._balance',
    codeAr: 'اجعل الوصول إلى الرصيد عبر دوال واضحة تتحقق من صحة العملية قبل تعديل القيمة.',
  ),
  VisualTopic(
    id: 'composition',
    category: 'الاحتراف',
    titleEn: 'Composition between objects',
    titleAr: 'تركيب الكائنات Composition',
    explanationEn: 'Composition builds a larger object by combining smaller objects with focused roles.',
    explanationAr: 'يبني التركيب كائناً أكبر من أجزاء أصغر، لكل جزء مسؤولية واضحة يمكن إعادة استخدامها.',
    diagram: 'custom',
    diagramSteps: ['كائن رئيسي', 'جزء أول', 'جزء ثانٍ', 'نظام متكامل'],
    code: 'class Battery:\n    def charge(self):\n        return "Ready"\n\nclass Phone:\n    def __init__(self):\n        self.battery = Battery()\n\nphone = Phone()\nprint(phone.battery.charge())',
    codeAr: 'يحتوي الهاتف على كائن بطارية ويستفيد من سلوكه بدلاً من جمع المسؤوليات في صنف واحد.',
  ),
  VisualTopic(
    id: 'async-await',
    category: 'Dart',
    titleEn: 'Async and await flow',
    titleAr: 'تسلسل async و await',
    explanationEn: 'await pauses the current async function until a Future completes, then continues.',
    explanationAr: 'تنتظر await اكتمال Future داخل دالة async ثم تتابع تنفيذ الخطوات التالية.',
    diagram: 'custom',
    diagramSteps: ['بدء الطلب', 'انتظار Future', 'استلام النتيجة', 'تحديث الواجهة'],
    code: 'Future<String> loadName() async {\n  await Future<void>.delayed(const Duration(seconds: 1));\n  return "Learner";\n}\n\nvoid main() async {\n  print(await loadName());\n}',
    codeAr: 'أعد قيمة لاحقاً من دالة غير متزامنة ثم انتظرها قبل طباعة الناتج.',
  ),
  VisualTopic(
    id: 'flutter-layout',
    category: 'Flutter',
    titleEn: 'Flutter layout building blocks',
    titleAr: 'لبنات تخطيط الواجهة في Flutter',
    explanationEn: 'Row, Column, Expanded, and Padding combine to arrange content across screen sizes.',
    explanationAr: 'تتعاون Row وColumn وExpanded وPadding لترتيب عناصر الواجهة بحسب المساحة المتاحة.',
    diagram: 'custom',
    diagramSteps: ['صف أفقي | Row', 'عمود | Column', 'توزيع المساحة', 'حشوات مناسبة'],
    code: 'Row(\n  children: [\n    Expanded(child: Text("Title")),\n    const Icon(Icons.star),\n  ],\n)',
    codeAr: 'استخدم Expanded حتى يأخذ النص المساحة المتبقية بجانب الأيقونة دون تجاوز العرض.',
  ),
  VisualTopic(
    id: 'flutter-state-management',
    category: 'Flutter',
    titleEn: 'State management cycle',
    titleAr: 'دورة إدارة الحالة',
    explanationEn: 'A user action updates state, the state holder notifies the UI, and dependent widgets rebuild.',
    explanationAr: 'يحدّث تفاعل المستخدم الحالة، ثم يصل التغيير إلى الواجهة فتُعاد العناصر المعتمدة على القيمة.',
    diagram: 'custom',
    diagramSteps: ['تفاعل المستخدم', 'تحديث الحالة', 'إشعار الواجهة', 'إعادة البناء'],
    code: 'setState(() {\n  counter += 1;\n});',
    codeAr: 'حدّث الحالة داخل setState حتى يعيد Flutter بناء الواجهة بالقيمة الجديدة.',
  ),
  VisualTopic(
    id: 'flutter-navigation',
    category: 'Flutter',
    titleEn: 'Navigation and routes',
    titleAr: 'التنقل والمسارات بين الشاشات',
    explanationEn: 'A route represents a screen. Push opens a new route and pop returns to the previous one.',
    explanationAr: 'يمثل Route شاشة، ويفتح push شاشة جديدة، بينما يعيد pop المستخدم إلى الشاشة السابقة.',
    diagram: 'custom',
    diagramSteps: ['شاشة رئيسية', 'فتح التفاصيل', 'عرض المسار الجديد', 'الرجوع'],
    code: 'Navigator.of(context).push(\n  MaterialPageRoute<void>(\n    builder: (_) => const DetailsScreen(),\n  ),\n);',
    codeAr: 'افتح شاشة التفاصيل باستخدام MaterialPageRoute ثم استخدم pop للعودة.',
  ),
  VisualTopic(
    id: 'http-lifecycle',
    category: 'الويب',
    titleEn: 'HTTP request lifecycle',
    titleAr: 'دورة طلب HTTP',
    explanationEn: 'A client sends a method and URL, a server processes the request, and a status with data returns.',
    explanationAr: 'يرسل العميل طريقة الطلب والعنوان، ويعالج الخادم الطلب ثم يعيد حالة واستجابة.',
    diagram: 'custom',
    diagramSteps: ['Client', 'Request', 'Server', 'Status + Response'],
    code: 'GET /api/courses\nAccept: application/json\n\nHTTP/1.1 200 OK',
    codeAr: 'يوضح المثال طلب قراءة موارد ثم حالة نجاح الاستجابة.',
  ),
  VisualTopic(
    id: 'rest-api',
    category: 'قواعد البيانات',
    titleEn: 'REST API resources',
    titleAr: 'موارد واجهة REST API',
    explanationEn: 'REST APIs expose resources through URLs and use HTTP methods for common operations.',
    explanationAr: 'تعرض REST API الموارد عبر عناوين واضحة وتستخدم طرق HTTP لقراءة البيانات أو إنشائها أو تعديلها أو حذفها.',
    diagram: 'custom',
    diagramSteps: ['GET قراءة', 'POST إنشاء', 'PUT تعديل', 'DELETE حذف'],
    code: 'GET    /api/lessons\nPOST   /api/lessons\nPUT    /api/lessons/7\nDELETE /api/lessons/7',
    codeAr: 'تختلف طريقة الطلب بحسب العملية المطلوبة على المورد.',
  ),
  VisualTopic(
    id: 'json-structure',
    category: 'قواعد البيانات',
    titleEn: 'JSON data structure',
    titleAr: 'هيكل البيانات بصيغة JSON',
    explanationEn: 'JSON represents structured data using objects, arrays, strings, numbers, booleans, and null.',
    explanationAr: 'تمثل JSON البيانات المنظمة باستخدام الكائنات والمصفوفات والنصوص والأرقام والقيم المنطقية وnull.',
    diagram: 'custom',
    diagramSteps: ['Object', 'Key + Value', 'Array', 'Nested data'],
    code: '{\n  "name": "Ali",\n  "scores": [90, 95],\n  "active": true\n}',
    codeAr: 'يجمع الكائن اسماً وقائمة درجات وحالة منطقية ضمن بنية واحدة.',
  ),
  VisualTopic(
    id: 'db-normalization',
    category: 'قواعد البيانات',
    titleEn: 'Database normalization',
    titleAr: 'تطبيع قاعدة البيانات',
    explanationEn: 'Normalization separates related facts into tables to reduce unnecessary duplication.',
    explanationAr: 'يفصل التطبيع المعلومات المرتبطة إلى جداول مناسبة لتقليل تكرار البيانات وتسهيل تحديثها.',
    diagram: 'custom',
    diagramSteps: ['بيانات متداخلة', 'تحديد العلاقات', 'فصل الجداول', 'ربط بالمفاتيح'],
    code: 'students(id, name)\ncourses(id, title)\nenrollments(student_id, course_id)',
    codeAr: 'افصل الطالب والمقرر والتسجيل في جداول مرتبطة بمعرفات واضحة.',
  ),
  VisualTopic(
    id: 'db-indexes',
    category: 'قواعد البيانات',
    titleEn: 'Database indexes',
    titleAr: 'فهارس قواعد البيانات',
    explanationEn: 'An index can speed up lookups on selected columns, with extra storage and update cost.',
    explanationAr: 'قد يسرّع الفهرس البحث في أعمدة مختارة، لكنه يحتاج مساحة إضافية ويزيد كلفة التحديث.',
    diagram: 'custom',
    diagramSteps: ['جدول البيانات', 'إنشاء فهرس', 'بحث أسرع', 'كلفة تخزين وتحديث'],
    code: 'CREATE INDEX idx_students_name\nON students(name);',
    codeAr: 'أنشئ فهرساً على عمود الاسم لتحسين استعلامات البحث المناسبة.',
  ),
  VisualTopic(
    id: 'db-transactions',
    category: 'قواعد البيانات',
    titleEn: 'Database transactions',
    titleAr: 'المعاملات في قواعد البيانات',
    explanationEn: 'A transaction groups related changes so they can complete together or roll back safely.',
    explanationAr: 'تجمع المعاملة تغييرات مترابطة حتى تنجح معاً أو يتم التراجع عنها عند فشل العملية.',
    diagram: 'custom',
    diagramSteps: ['BEGIN', 'تغييرات مترابطة', 'COMMIT نجاح', 'ROLLBACK عند الفشل'],
    code: 'BEGIN;\nUPDATE accounts SET balance = balance - 10 WHERE id = 1;\nUPDATE accounts SET balance = balance + 10 WHERE id = 2;\nCOMMIT;',
    codeAr: 'اجمع التعديلين في معاملة واحدة حتى لا ينفصل أحدهما عن الآخر.',
  ),
  VisualTopic(
    id: 'input-validation',
    category: 'الأمان',
    titleEn: 'Input validation',
    titleAr: 'التحقق من مدخلات المستخدم',
    explanationEn: 'Validate type, range, and format at the boundary before using submitted data.',
    explanationAr: 'افحص نوع المدخل ومداه وصيغته عند استلامه قبل استخدامه أو حفظه.',
    diagram: 'custom',
    diagramSteps: ['استلام المدخل', 'فحص النوع', 'فحص الحدود', 'قبول أو رفض'],
    code: 'def valid_age(value):\n    return isinstance(value, int) and 0 <= value <= 120\n\nprint(valid_age(25))',
    codeAr: 'تحقق من أن العمر عدد صحيح ضمن مجال محدد قبل قبول القيمة.',
  ),
  VisualTopic(
    id: 'password-storage',
    category: 'الأمان',
    titleEn: 'Safer password storage',
    titleAr: 'تخزين كلمات المرور بصورة آمنة',
    explanationEn: 'Applications should store password verifiers using purpose-built password hashing, not plain text.',
    explanationAr: 'ينبغي تخزين مُتحقّق كلمة المرور باستخدام خوارزميات مخصصة ومكلفة، وليس حفظ كلمة المرور كنص مكشوف.',
    diagram: 'custom',
    diagramSteps: ['كلمة مرور', 'ملح فريد', 'تجزئة مخصصة', 'مقارنة آمنة'],
    code: 'Never store: password = "plain text"\nUse a password-hashing function from a trusted security library.',
    codeAr: 'لا تحفظ كلمة المرور كما هي؛ استخدم مكتبة موثوقة مخصصة لتجزئة كلمات المرور.',
  ),
  VisualTopic(
    id: 'code-review',
    category: 'الاحتراف',
    titleEn: 'Code review workflow',
    titleAr: 'مراحل مراجعة الكود',
    explanationEn: 'Review checks correctness, readability, tests, security boundaries, and maintainability before merging.',
    explanationAr: 'تفحص المراجعة صحة الحل ووضوحه واختباراته وحدوده الأمنية وسهولة صيانته قبل الدمج.',
    diagram: 'custom',
    diagramSteps: ['تغيير صغير', 'مراجعة الفكرة', 'فحص الاختبارات', 'ملاحظات', 'دمج'],
    code: 'git diff\nflutter analyze\nflutter test\ngit status',
    codeAr: 'راجع الفرق، وافحص التحليل، وشغّل الاختبارات، ثم تحقق من حالة الملفات.',
  ),
  VisualTopic(
    id: 'release-checklist',
    category: 'الاحتراف',
    titleEn: 'Release readiness checklist',
    titleAr: 'قائمة التحقق قبل إصدار التطبيق',
    explanationEn: 'A release should pass analysis, tests, permission review, version checks, and installation testing.',
    explanationAr: 'يحتاج الإصدار إلى اجتياز التحليل والاختبارات ومراجعة الصلاحيات ورقم النسخة وتجربة التثبيت.',
    diagram: 'custom',
    diagramSteps: ['تحليل الكود', 'تشغيل الاختبارات', 'مراجعة الصلاحيات', 'تجربة التثبيت', 'تسليم الإصدار'],
    code: 'flutter analyze\nflutter test\nflutter build apk --release',
    codeAr: 'افحص الكود وشغّل الاختبارات ثم ابنِ نسخة الإصدار بعد التأكد من إعداداتها.',
  ),
  VisualTopic(
    id: 'cache-strategy',
    category: 'التطبيقات',
    titleEn: 'Local cache strategy',
    titleAr: 'استراتيجية التخزين المؤقت المحلي',
    explanationEn: 'A cache keeps frequently used data nearby and needs clear freshness and invalidation rules.',
    explanationAr: 'يحتفظ التخزين المؤقت بالبيانات كثيرة الاستخدام بالقرب من التطبيق، ويحتاج قواعد واضحة لتحديثها وإبطال القديم منها.',
    diagram: 'custom',
    diagramSteps: ['طلب البيانات', 'فحص الذاكرة المحلية', 'استخدام المخزون', 'تحديث عند الحاجة'],
    code: 'cached = cache.get("courses")\nif cached is not None:\n    show(cached)\nelse:\n    load_and_store_courses()',
    codeAr: 'افحص وجود نسخة محلية قبل طلب البيانات من مصدر آخر.',
  ),
  VisualTopic(
    id: 'offline-sync',
    category: 'التطبيقات',
    titleEn: 'Offline changes and synchronization',
    titleAr: 'التغييرات دون إنترنت والمزامنة',
    explanationEn: 'An offline-first app records local changes and reconciles them when connectivity returns.',
    explanationAr: 'يسجل التطبيق تغييرات المستخدم محلياً ثم يزامنها عند عودة الاتصال مع معالجة التعارضات المحتملة.',
    diagram: 'custom',
    diagramSteps: ['تعديل محلي', 'قائمة انتظار', 'عودة الاتصال', 'مزامنة', 'حل التعارض'],
    code: 'saveLocally(change)\nqueueForSync(change)\nif connectionAvailable:\n    syncPendingChanges()',
    codeAr: 'احفظ التغيير على الجهاز وضعه في قائمة للمزامنة عند توفر الاتصال.',
  ),
  VisualTopic(
    id: 'software-lifecycle',
    category: 'الاحتراف',
    titleEn: 'Software development lifecycle',
    titleAr: 'دورة حياة تطوير البرمجيات',
    explanationEn: 'Software evolves through discovery, planning, design, implementation, verification, release, and maintenance.',
    explanationAr: 'يمر تطوير البرمجيات بفهم المشكلة والتخطيط والتصميم والتنفيذ والتحقق والإصدار والصيانة.',
    diagram: 'custom',
    diagramSteps: ['اكتشاف المشكلة', 'تخطيط', 'تصميم', 'تنفيذ', 'اختبار وصيانة'],
    code: 'DISCOVER → PLAN → DESIGN → BUILD → VERIFY → IMPROVE',
    codeAr: 'قسّم التطوير إلى مراحل يمكن مراجعتها وتحسينها باستمرار.',
  ),

];

final List<VisualTopic> visualLibraryTopics = List<VisualTopic>.unmodifiable(_visualTopics);

class VisualLibraryScreen extends StatefulWidget {
  const VisualLibraryScreen({super.key});

  @override
  State<VisualLibraryScreen> createState() => _VisualLibraryScreenState();
}

class _VisualLibraryScreenState extends State<VisualLibraryScreen> {
  String selectedCategory = 'الكل';

  static const categories = ['الكل', 'الأساسيات', 'الخوارزميات', 'Python', 'Dart', 'Flutter', 'الويب', 'قواعد البيانات', 'الذكاء الاصطناعي', 'الأمان', 'التطبيقات', 'الاحتراف'];
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final allTopics = visualLibraryTopics;
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final topics = allTopics.where((topic) {
      final categoryMatches = selectedCategory == 'الكل' || topic.category == selectedCategory;
      final textMatches = normalizedQuery.isEmpty ||
          topic.titleAr.toLowerCase().contains(normalizedQuery) ||
          topic.titleEn.toLowerCase().contains(normalizedQuery) ||
          topic.explanationAr.toLowerCase().contains(normalizedQuery) ||
          topic.explanationEn.toLowerCase().contains(normalizedQuery) ||
          topic.code.toLowerCase().contains(normalizedQuery) ||
          topic.category.toLowerCase().contains(normalizedQuery);
      return categoryMatches && textMatches;
    }).toList(growable: false);

    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const AcademyUiText('المكتبة الصورية'),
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
                      AcademyUiText('افهم البرمجة بعينك', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text('Visual learning library', textDirection: TextDirection.ltr, style: TextStyle(color: Color(0xFFD6F3E7), fontSize: 13)),
                      SizedBox(height: 4),
                      AcademyUiText('مخططات ورسومات مبسطة تشرح المفاهيم قبل أن تكتب الكود بنفسك.', style: TextStyle(color: Colors.white, height: 1.6)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const AcademyUiText('ابحث في المكتبة | Search the library', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (value) => setState(() => searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن مفهوم أو رسم أو مصطلح...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE0EAE4))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE0EAE4))),
                  ),
                ),
                const SizedBox(height: 14),
                const AcademyUiText('اختر المجال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((category) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(academyUi(category)),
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
                height: 126,
                decoration: BoxDecoration(color: const Color(0xFFF0F7F3), borderRadius: BorderRadius.circular(15)),
                child: FittedBox(fit: BoxFit.scaleDown, child: _DiagramPreview(type: topic.diagram, labels: topic.diagramSteps)),
              ),
              const SizedBox(height: 12),
              Text(academyUi(topic.category), style: const TextStyle(color: Color(0xFF087F5B), fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(academyEnglish.value ? topic.titleEn : topic.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 3),
              Text(topic.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Spacer(),
                  AcademyUiText('شاهد الشرح', style: TextStyle(color: Color(0xFF087F5B), fontWeight: FontWeight.w600, fontSize: 12)),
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
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(academyEnglish.value ? topic.titleEn : topic.titleAr, maxLines: 1, overflow: TextOverflow.ellipsis)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(topic.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 5),
                Text(academyEnglish.value ? topic.titleEn : topic.titleAr, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AcademyUiText('الرسم التوضيحي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 14),
                        Container(
                          constraints: const BoxConstraints(minHeight: 190),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFFF0F7F3), borderRadius: BorderRadius.circular(18)),
                          child: _DiagramPreview(type: topic.diagram, large: true, labels: topic.diagramSteps),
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
                        const AcademyUiText('الفكرة ببساطة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        if (!academyEnglish.value) Text(topic.explanationEn, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: const TextStyle(color: Colors.blueGrey, height: 1.5)),
                        const SizedBox(height: 6),
                        Text(academyEnglish.value ? topic.explanationEn : topic.explanationAr, style: const TextStyle(height: 1.7, fontSize: 14)),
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
                        const AcademyUiText('مثال برمجي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(14)),
                          child: SelectableText(topic.code, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Color(0xFFB8F0D4), height: 1.6)),
                        ),
                        const SizedBox(height: 8),
                        if (!academyEnglish.value) if (!academyEnglish.value) Text(topic.codeAr, style: const TextStyle(height: 1.6)),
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
  const _DiagramPreview({required this.type, this.large = false, this.labels = const <String>[]});

  final String type;
  final bool large;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final scale = large ? 1.0 : 0.46;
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
          Text(academyUi(label), textAlign: TextAlign.center, style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.bold, color: const Color(0xFF244438))),
        ],
      ),
    );
    Widget arrow() => Icon(Icons.arrow_back_rounded, size: 20 * scale, color: const Color(0xFF7B9A8B));
    Widget labelBox(String text, Color color) => Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 10 * scale),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.4))),
      child: Text(academyUi(text), textAlign: TextAlign.center, style: TextStyle(fontSize: 12 * scale, fontWeight: FontWeight.bold, color: const Color(0xFF244438))),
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
          labelBox('name\n"سارة"', const Color(0xFF2378A5)),
          labelBox('age\n18', const Color(0xFFB7791F)),
          labelBox('isReady\ntrue', const Color(0xFF087F5B)),
        ]));
      case 'condition':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          labelBox('هل الدرجة ≥ 50 ؟', const Color(0xFF8A55B5)),
          Icon(Icons.call_split, size: 28 * scale, color: const Color(0xFF7B9A8B)),
          Wrap(alignment: WrapAlignment.center, spacing: 18, children: [
            Column(children: [const AcademyUiText('نعم', style: TextStyle(color: Color(0xFF087F5B), fontWeight: FontWeight.bold)), labelBox('ناجح', const Color(0xFF087F5B))]),
            Column(children: [const AcademyUiText('لا', style: TextStyle(color: Color(0xFFB34E42), fontWeight: FontWeight.bold)), labelBox('حاول ثانية', const Color(0xFFB34E42))]),
          ]),
        ]));
      case 'loop':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.repeat_rounded, size: 48 * scale, color: const Color(0xFF087F5B)),
          labelBox('1  ←  2  ←  3', const Color(0xFF087F5B)),
          const SizedBox(height: 6),
          AcademyUiText(academyUi('تتكرر التعليمات ثم تنتهي'), style: TextStyle(fontSize: 11 * scale, color: const Color(0xFF52645C))),
        ]));
      case 'function':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8 * scale, children: [
          labelBox('مدخلات\n2 ، 3', const Color(0xFF2378A5)), arrow(),
          node('الدالة', Icons.functions, const Color(0xFF8A55B5)), arrow(),
          labelBox('الناتج\n5', const Color(0xFF087F5B)),
        ]));
      case 'web':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 8 * scale, children: [
          node('HTML\nالبنية', Icons.account_tree, const Color(0xFFE08035)),
          node('CSS\nالتنسيق', Icons.palette, const Color(0xFF2378A5)),
          node('JavaScript\nالتفاعل', Icons.bolt, const Color(0xFFB18A19)),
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
      case 'algorithm':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 5 * scale, runSpacing: 8, children: [
          labelBox('ابدأ', const Color(0xFF2378A5)), arrow(),
          labelBox('مدخلات', const Color(0xFF087F5B)), arrow(),
          labelBox('قرار', const Color(0xFF8A55B5)), arrow(),
          labelBox('نتيجة', const Color(0xFFB7791F)),
        ]));
      case 'arrays':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 4 * scale, children: [
          for (final item in ['0\\nأحمر', '1\\nأخضر', '2\\nأزرق'])
            Container(width: 66 * scale, padding: EdgeInsets.all(8 * scale), decoration: BoxDecoration(color: const Color(0xFFE1F1E8), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF8CB9A0))), child: Text(item, textAlign: TextAlign.center, style: TextStyle(fontSize: 11 * scale, fontWeight: FontWeight.bold))),
        ]));
      case 'oop':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          node('الصنف', Icons.schema, const Color(0xFF8A55B5)),
          Icon(Icons.arrow_downward, size: 22 * scale, color: const Color(0xFF7B9A8B)),
          Wrap(spacing: 8 * scale, children: [labelBox('كائن 1', const Color(0xFF2378A5)), labelBox('كائن 2', const Color(0xFF087F5B))]),
        ]));
      case 'dart-null':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6 * scale, children: [
          labelBox('قيمة null', const Color(0xFFB34E42)), arrow(),
          labelBox('??', const Color(0xFF8A55B5)), arrow(),
          labelBox('قيمة بديلة', const Color(0xFF087F5B)),
        ]));
      case 'async':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          node('طلب المهمة', Icons.play_circle_outline, const Color(0xFF2378A5)),
          Icon(Icons.arrow_downward, size: 20 * scale, color: const Color(0xFF7B9A8B)),
          node('انتظار Future', Icons.hourglass_bottom, const Color(0xFFB7791F)),
          Icon(Icons.arrow_downward, size: 20 * scale, color: const Color(0xFF7B9A8B)),
          node('النتيجة', Icons.check_circle_outline, const Color(0xFF087F5B)),
        ]));
      case 'flutter-state':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 7 * scale, children: [
          node('تفاعل', Icons.touch_app, const Color(0xFF2378A5)), arrow(),
          node('تغيير State', Icons.tune, const Color(0xFF8A55B5)), arrow(),
          node('تحديث الواجهة', Icons.refresh, const Color(0xFF087F5B)),
        ]));
      case 'navigation':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 7 * scale, children: [
          node('الرئيسية', Icons.home, const Color(0xFF2378A5)), arrow(),
          node('التفاصيل', Icons.article_outlined, const Color(0xFF087F5B)), arrow(),
          node('رجوع', Icons.reply, const Color(0xFFB7791F)),
        ]));
      case 'responsive':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 8 * scale, runSpacing: 8, children: [
          node('هاتف', Icons.phone_android, const Color(0xFF2378A5)),
          node('لوحي', Icons.tablet, const Color(0xFF087F5B)),
          node('حاسوب', Icons.desktop_windows, const Color(0xFF8A55B5)),
        ]));
      case 'forms':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          node('تسمية الحقل', Icons.label_outline, const Color(0xFF2378A5)),
          Icon(Icons.arrow_downward, size: 18 * scale, color: const Color(0xFF7B9A8B)),
          node('إدخال البيانات', Icons.edit_note, const Color(0xFF087F5B)),
          Icon(Icons.arrow_downward, size: 18 * scale, color: const Color(0xFF7B9A8B)),
          node('التحقق والإرسال', Icons.verified_outlined, const Color(0xFFB7791F)),
        ]));
      case 'sql':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          node('جدول الطلاب', Icons.table_chart, const Color(0xFF2378A5)),
          Wrap(spacing: 5 * scale, children: [labelBox('id', const Color(0xFF8A55B5)), labelBox('name', const Color(0xFF087F5B)), labelBox('score', const Color(0xFFB7791F))]),
        ]));
      case 'joins':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6 * scale, children: [
          labelBox('المستخدمون', const Color(0xFF2378A5)), arrow(),
          labelBox('مفتاح مشترك', const Color(0xFF8A55B5)), arrow(),
          labelBox('الملاحظات', const Color(0xFF087F5B)),
        ]));
      case 'api':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 7 * scale, children: [
          node('التطبيق', Icons.phone_android, const Color(0xFF2378A5)), arrow(),
          node('API', Icons.swap_horiz, const Color(0xFF8A55B5)), arrow(),
          node('استجابة', Icons.data_object, const Color(0xFF087F5B)),
        ]));
      case 'auth':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6 * scale, children: [
          labelBox('هوية', const Color(0xFF2378A5)), arrow(),
          labelBox('صلاحيات', const Color(0xFF8A55B5)), arrow(),
          labelBox('وصول آمن', const Color(0xFF087F5B)),
        ]));
      case 'ml':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 5 * scale, runSpacing: 8, children: [
          labelBox('تدريب', const Color(0xFF2378A5)), arrow(),
          labelBox('تحقق', const Color(0xFF8A55B5)), arrow(),
          labelBox('اختبار', const Color(0xFF087F5B)),
        ]));
      case 'prompt':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 6 * scale, runSpacing: 8, children: [
          labelBox('السياق', const Color(0xFF2378A5)),
          labelBox('المهمة', const Color(0xFF087F5B)),
          labelBox('القيود', const Color(0xFF8A55B5)),
          labelBox('شكل الإجابة', const Color(0xFFB7791F)),
        ]));
      case 'git-branch':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          node('main', Icons.account_tree, const Color(0xFF2378A5)),
          Icon(Icons.call_split, size: 24 * scale, color: const Color(0xFF7B9A8B)),
          Wrap(spacing: 8 * scale, children: [labelBox('feature', const Color(0xFF8A55B5)), labelBox('مراجعة PR', const Color(0xFF087F5B))]),
        ]));
      case 'testing':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          labelBox('اختبار الوحدة', const Color(0xFF087F5B)),
          Icon(Icons.arrow_downward, size: 18 * scale, color: const Color(0xFF7B9A8B)),
          labelBox('اختبار الواجهة', const Color(0xFF2378A5)),
          Icon(Icons.arrow_downward, size: 18 * scale, color: const Color(0xFF7B9A8B)),
          labelBox('اختبار التكامل', const Color(0xFF8A55B5)),
        ]));
      case 'debugging':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 5 * scale, runSpacing: 8, children: [
          labelBox('إعادة المشكلة', const Color(0xFF2378A5)), arrow(),
          labelBox('الفحص', const Color(0xFF8A55B5)), arrow(),
          labelBox('الإصلاح', const Color(0xFF087F5B)), arrow(),
          labelBox('التحقق', const Color(0xFFB7791F)),
        ]));
      case 'clean-architecture':
        return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          labelBox('واجهة المستخدم', const Color(0xFF2378A5)),
          Icon(Icons.arrow_downward, size: 18 * scale, color: const Color(0xFF7B9A8B)),
          labelBox('منطق العمل', const Color(0xFF8A55B5)),
          Icon(Icons.arrow_downward, size: 18 * scale, color: const Color(0xFF7B9A8B)),
          labelBox('مستودع البيانات', const Color(0xFF087F5B)),
        ]));
      case 'ci-cd':
        return Center(child: Wrap(alignment: WrapAlignment.center, spacing: 5 * scale, runSpacing: 8, children: [
          labelBox('Commit', const Color(0xFF2378A5)), arrow(),
          labelBox('فحص', const Color(0xFF8A55B5)), arrow(),
          labelBox('اختبار', const Color(0xFF087F5B)), arrow(),
          labelBox('Build', const Color(0xFFB7791F)),
        ]));
      case 'offline-first':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6 * scale, children: [
          node('تخزين محلي', Icons.storage, const Color(0xFF087F5B)), arrow(),
          node('عمل دون نت', Icons.wifi_off, const Color(0xFF2378A5)), arrow(),
          node('مزامنة لاحقاً', Icons.sync, const Color(0xFFB7791F)),
        ]));
      case 'release':
        return Center(child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6 * scale, runSpacing: 8, children: [
          node('فكرة', Icons.lightbulb_outline, const Color(0xFFB7791F)), arrow(),
          node('تصميم', Icons.design_services, const Color(0xFF2378A5)), arrow(),
          node('كود', Icons.code, const Color(0xFF8A55B5)), arrow(),
          node('اختبار', Icons.bug_report, const Color(0xFF087F5B)), arrow(),
          node('تطبيق', Icons.rocket_launch, const Color(0xFFB7791F)),
        ]));
      case 'custom':
        const palette = <Color>[
          Color(0xFF2378A5),
          Color(0xFF087F5B),
          Color(0xFF8A55B5),
          Color(0xFFB7791F),
          Color(0xFFB34E42),
        ];
        return Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6 * scale,
            runSpacing: 8 * scale,
            children: [
              for (var index = 0; index < labels.length; index++) ...[
                if (index > 0) arrow(),
                labelBox(labels[index], palette[index % palette.length]),
              ],
            ],
          ),
        );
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
            const AcademyUiText('رحلتك من الفكرة إلى التطبيق', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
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
