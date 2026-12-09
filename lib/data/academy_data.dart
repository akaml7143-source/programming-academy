import 'package:material_ui/material_ui.dart';

class BilingualText {
  const BilingualText(this.en, this.ar);
  final String en;
  final String ar;
}

class CodeLine {
  const CodeLine(this.code, this.ar);
  final String code;
  final String ar;
}

class AcademyLesson {
  const AcademyLesson({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.minutes,
    required this.summary,
    required this.explanations,
    required this.codeLines,
    required this.output,
    required this.exercise,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.answerExplanation,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final int minutes;
  final BilingualText summary;
  final List<BilingualText> explanations;
  final List<CodeLine> codeLines;
  final String output;
  final BilingualText exercise;
  final BilingualText question;
  final List<BilingualText> options;
  final int correctIndex;
  final BilingualText answerExplanation;
}

class AcademyCourse {
  const AcademyCourse({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.description,
    required this.icon,
    required this.color,
    required this.topics,
    required this.lessons,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final BilingualText description;
  final IconData icon;
  final Color color;
  final List<BilingualText> topics;
  final List<AcademyLesson> lessons;
}

const List<AcademyCourse> academyCourses = [
  AcademyCourse(
    id: 'foundations',
    titleEn: 'Programming Foundations',
    titleAr: 'أساسيات البرمجة والتفكير المنطقي',
    description: BilingualText('Learn how programs work and how to solve problems step by step.', 'تعلّم كيف تعمل البرامج وكيف تحل المشكلات خطوة بخطوة.'),
    icon: Icons.lightbulb_outline,
    color: Color(0xFF087F5B),
    topics: [
      BilingualText('Computational thinking', 'التفكير الحاسوبي'),
      BilingualText('Algorithms and flowcharts', 'الخوارزميات والمخططات الانسيابية'),
      BilingualText('Input, process, and output', 'الإدخال والمعالجة والإخراج'),
      BilingualText('Variables, conditions, and loops', 'المتغيرات والشروط والحلقات'),
    ],
    lessons: [
      AcademyLesson(
        id: 'foundations-01',
        titleEn: 'What Is Programming?',
        titleAr: 'ما هي البرمجة؟',
        minutes: 15,
        summary: BilingualText('Programming is writing clear instructions that a computer can follow.', 'البرمجة هي كتابة تعليمات واضحة يستطيع الحاسوب تنفيذها.'),
        explanations: [
          BilingualText('A program is a set of instructions designed to complete a task.', 'البرنامج مجموعة تعليمات صُممت لإنجاز مهمة معينة.'),
          BilingualText('A computer follows instructions written in a programming language.', 'ينفذ الحاسوب التعليمات المكتوبة بلغة برمجية.'),
          BilingualText('Programmers break large problems into small steps.', 'يقسّم المبرمجون المشكلات الكبيرة إلى خطوات صغيرة.'),
        ],
        codeLines: [
          CodeLine('print("Hello, world!")', 'اعرض على الشاشة العبارة: Hello, world!'),
        ],
        output: 'Hello, world!',
        exercise: BilingualText('Change the text inside print to: I am learning programming.', 'غيّر النص داخل print إلى: I am learning programming.'),
        question: BilingualText('What is programming?', 'ما المقصود بالبرمجة؟'),
        options: [
          BilingualText('Writing instructions for a computer', 'كتابة تعليمات للحاسوب'),
          BilingualText('Drawing pictures only', 'رسم الصور فقط'),
          BilingualText('Using the internet', 'استخدام الإنترنت'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('A program is a set of instructions a computer can execute.', 'البرنامج مجموعة تعليمات يستطيع الحاسوب تنفيذها.'),
      ),
      AcademyLesson(
        id: 'foundations-02',
        titleEn: 'Algorithms and Steps',
        titleAr: 'الخوارزميات وترتيب الخطوات',
        minutes: 20,
        summary: BilingualText('An algorithm is an ordered set of steps for solving a problem.', 'الخوارزمية مجموعة خطوات مرتبة لحل مشكلة.'),
        explanations: [
          BilingualText('An algorithm describes how to reach a result.', 'تصف الخوارزمية كيفية الوصول إلى نتيجة.'),
          BilingualText('Each step should be clear and placed in the correct order.', 'يجب أن تكون كل خطوة واضحة وفي ترتيبها الصحيح.'),
          BilingualText('A good algorithm considers what happens when something goes wrong.', 'تراعي الخوارزمية الجيدة ما يحدث عندما لا تسير الأمور كما هو متوقع.'),
        ],
        codeLines: [
          CodeLine('1. Start', 'ابدأ تنفيذ المهمة.'),
          CodeLine('2. Read the two numbers', 'اقرأ العددين اللذين أدخلهما المستخدم.'),
          CodeLine('3. Add the numbers', 'اجمع العددين معاً.'),
          CodeLine('4. Show the result', 'اعرض ناتج الجمع.'),
        ],
        output: 'The result is the sum of the two numbers.',
        exercise: BilingualText('Write the steps for making a cup of tea in the correct order.', 'اكتب خطوات إعداد كوب شاي بالترتيب الصحيح.'),
        question: BilingualText('What does an algorithm describe?', 'ماذا تصف الخوارزمية؟'),
        options: [
          BilingualText('A random collection of words', 'مجموعة كلمات عشوائية'),
          BilingualText('Ordered steps to solve a problem', 'خطوات مرتبة لحل مشكلة'),
          BilingualText('The color of an application', 'لون التطبيق'),
        ],
        correctIndex: 1,
        answerExplanation: BilingualText('An algorithm is a clear sequence of steps.', 'الخوارزمية تسلسل واضح من الخطوات.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'python',
    titleEn: 'Python Programming',
    titleAr: 'لغة Python من الصفر',
    description: BilingualText('Build programming skills with readable Python examples.', 'ابنِ مهاراتك البرمجية من خلال أمثلة Python سهلة القراءة.'),
    icon: Icons.code,
    color: Color(0xFF2563A6),
    topics: [
      BilingualText('Syntax and print', 'قواعد الكتابة والطباعة'),
      BilingualText('Variables and data types', 'المتغيرات وأنواع البيانات'),
      BilingualText('Conditions and loops', 'الشروط والحلقات'),
      BilingualText('Functions and collections', 'الدوال ومجموعات البيانات'),
    ],
    lessons: [
      AcademyLesson(
        id: 'python-01',
        titleEn: 'Your First Python Program',
        titleAr: 'أول برنامج لك بلغة Python',
        minutes: 20,
        summary: BilingualText('Use print to display text on the screen.', 'استخدم print لعرض نص على الشاشة.'),
        explanations: [
          BilingualText('Python is a general-purpose programming language.', 'بايثون لغة برمجة متعددة الاستخدامات.'),
          BilingualText('The print function displays information.', 'الدالة print تعرض المعلومات على الشاشة.'),
          BilingualText('Text values are written inside quotation marks.', 'تُكتب النصوص بين علامتي اقتباس.'),
        ],
        codeLines: [
          CodeLine('print("I am learning Python")', 'اعرض الجملة: I am learning Python.'),
          CodeLine('print("I will build useful apps")', 'اعرض الجملة: I will build useful apps.'),
        ],
        output: 'I am learning Python\nI will build useful apps',
        exercise: BilingualText('Write a print statement that displays your own sentence.', 'اكتب تعليمة print تعرض جملة من اختيارك.'),
        question: BilingualText('Which command displays text in Python?', 'أي تعليمة تعرض النص في Python؟'),
        options: [
          BilingualText('show()', 'الأمر show()'),
          BilingualText('print()', 'الأمر print()'),
          BilingualText('display_text()', 'الأمر display_text()'),
        ],
        correctIndex: 1,
        answerExplanation: BilingualText('print() writes a value to the program output.', 'تعرض print() القيمة ضمن مخرجات البرنامج.'),
      ),
      AcademyLesson(
        id: 'python-02',
        titleEn: 'Variables and Values',
        titleAr: 'المتغيرات والقيم',
        minutes: 25,
        summary: BilingualText('A variable gives a name to a value stored by a program.', 'المتغير اسم نطلقه على قيمة يخزنها البرنامج.'),
        explanations: [
          BilingualText('A variable is a named place for a value.', 'المتغير اسم لمكان تُحفظ فيه قيمة.'),
          BilingualText('Use meaningful names to make code easier to read.', 'استخدم أسماء واضحة حتى يسهل فهم الكود.'),
          BilingualText('A value can be text, a number, or another kind of data.', 'قد تكون القيمة نصاً أو عدداً أو نوعاً آخر من البيانات.'),
        ],
        codeLines: [
          CodeLine('student_name = "Ali"', 'أنشئ متغيراً باسم student_name وخزّن فيه النص Ali.'),
          CodeLine('student_age = 18', 'أنشئ متغيراً باسم student_age وخزّن فيه العدد 18.'),
          CodeLine('print(student_name)', 'اعرض القيمة المخزنة في student_name.'),
        ],
        output: 'Ali',
        exercise: BilingualText('Create a variable named city and store a city name in it.', 'أنشئ متغيراً باسم city وخزّن فيه اسم مدينة.'),
        question: BilingualText('What does a variable store?', 'ماذا يخزن المتغير؟'),
        options: [
          BilingualText('A value', 'قيمة'),
          BilingualText('Only an image', 'صورة فقط'),
          BilingualText('Nothing', 'لا شيء'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('A variable refers to a value used by a program.', 'يشير المتغير إلى قيمة يستخدمها البرنامج.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'dart',
    titleEn: 'Dart Programming',
    titleAr: 'لغة Dart',
    description: BilingualText('Learn the language used to build Flutter applications.', 'تعلّم اللغة المستخدمة في بناء تطبيقات Flutter.'),
    icon: Icons.terminal,
    color: Color(0xFF1677B8),
    topics: [
      BilingualText('Variables and types', 'المتغيرات والأنواع'),
      BilingualText('Functions and classes', 'الدوال والأصناف'),
      BilingualText('Null safety and async code', 'سلامة القيم الفارغة والعمليات غير المتزامنة'),
    ],
    lessons: [
      AcademyLesson(
        id: 'dart-01',
        titleEn: 'Dart Variables',
        titleAr: 'المتغيرات في Dart',
        minutes: 25,
        summary: BilingualText('Use variables to store information in a Dart program.', 'استخدم المتغيرات لتخزين المعلومات داخل برنامج Dart.'),
        explanations: [
          BilingualText('Dart is the main language used to write Flutter app logic.', 'تُستخدم Dart لكتابة منطق تطبيقات Flutter.'),
          BilingualText('String stores text and int stores whole numbers.', 'يخزن String النصوص، بينما يخزن int الأعداد الصحيحة.'),
          BilingualText('Choose a type that matches the data.', 'اختر نوعاً يناسب البيانات التي تريد تخزينها.'),
        ],
        codeLines: [
          CodeLine('String learnerName = "Ali";', 'أنشئ متغيراً نصياً باسم learnerName وقيمته Ali.'),
          CodeLine('int completedLessons = 3;', 'أنشئ متغيراً صحيحاً لعدد الدروس المكتملة.'),
          CodeLine('print(learnerName);', 'اعرض اسم المتعلم.'),
        ],
        output: 'Ali',
        exercise: BilingualText('Create a String variable named favoriteLanguage.', 'أنشئ متغيراً من نوع String باسم favoriteLanguage.'),
        question: BilingualText('Which Dart type stores text?', 'أي نوع في Dart يخزن النص؟'),
        options: [
          BilingualText('int', 'int للأعداد الصحيحة'),
          BilingualText('String', 'String للنصوص'),
          BilingualText('bool', 'bool للقيم المنطقية'),
        ],
        correctIndex: 1,
        answerExplanation: BilingualText('String represents text.', 'يمثل String البيانات النصية.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'flutter',
    titleEn: 'Flutter App Development',
    titleAr: 'تطوير التطبيقات باستخدام Flutter',
    description: BilingualText('Design responsive mobile applications for Android and iOS.', 'صمّم تطبيقات متجاوبة لأجهزة Android وiOS.'),
    icon: Icons.phone_android,
    color: Color(0xFF087F9C),
    topics: [
      BilingualText('Widgets and layouts', 'العناصر وترتيب الواجهات'),
      BilingualText('Navigation and state', 'التنقل وإدارة الحالة'),
      BilingualText('Responsive and accessible design', 'التصميم المتجاوب وسهولة الوصول'),
    ],
    lessons: [
      AcademyLesson(
        id: 'flutter-01',
        titleEn: 'What Is a Widget?',
        titleAr: 'ما هو Widget؟',
        minutes: 25,
        summary: BilingualText('Widgets are the building blocks of a Flutter interface.', 'تُعد Widgets اللبنات الأساسية لواجهة Flutter.'),
        explanations: [
          BilingualText('Almost every visible part of a Flutter screen is a widget.', 'تقريباً كل جزء ظاهر في شاشة Flutter هو Widget.'),
          BilingualText('Text, buttons, icons, and layouts are widgets.', 'النصوص والأزرار والأيقونات وترتيبات الواجهة كلها Widgets.'),
          BilingualText('Widgets can be combined to build complete screens.', 'يمكن دمج العناصر لبناء شاشات متكاملة.'),
        ],
        codeLines: [
          CodeLine('const Text("Welcome")', 'أنشئ عنصر نص يعرض كلمة Welcome.'),
          CodeLine('const Icon(Icons.home)', 'أنشئ أيقونة المنزل.'),
          CodeLine('const SizedBox(height: 16)', 'أضف مساحة عمودية مقدارها 16 وحدة منطقية.'),
        ],
        output: 'A text label, a home icon, and spacing.',
        exercise: BilingualText('Name three widgets you can see on a mobile app screen.', 'اذكر ثلاثة عناصر Widget تراها في شاشة تطبيق هاتف.'),
        question: BilingualText('What is a Flutter widget?', 'ما المقصود بـ Widget في Flutter؟'),
        options: [
          BilingualText('A building block of the interface', 'لبنة أساسية في الواجهة'),
          BilingualText('A database server', 'خادم قاعدة بيانات'),
          BilingualText('A programming keyboard', 'لوحة مفاتيح برمجية'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('Flutter interfaces are composed of widgets.', 'تتكون واجهات Flutter من عناصر Widgets.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'web',
    titleEn: 'Web Development',
    titleAr: 'تطوير مواقع الإنترنت',
    description: BilingualText('Learn the structure, style, and behavior of websites.', 'تعلّم بنية مواقع الإنترنت وتنسيقها وسلوكها.'),
    icon: Icons.language,
    color: Color(0xFF8A55B5),
    topics: [
      BilingualText('HTML structure', 'بنية HTML'),
      BilingualText('CSS styling', 'تنسيق CSS'),
      BilingualText('JavaScript interaction', 'التفاعل باستخدام JavaScript'),
    ],
    lessons: [
      AcademyLesson(
        id: 'web-01',
        titleEn: 'HTML Structure',
        titleAr: 'بنية صفحات HTML',
        minutes: 25,
        summary: BilingualText('HTML describes the content and structure of a web page.', 'تصف HTML محتوى صفحة الإنترنت وبنيتها.'),
        explanations: [
          BilingualText('HTML uses elements to organize page content.', 'تستخدم HTML العناصر لتنظيم محتوى الصفحة.'),
          BilingualText('Headings describe sections and paragraphs hold text.', 'تصف العناوين الأقسام، وتحتوي الفقرات على النصوص.'),
          BilingualText('Elements are written using tags.', 'تُكتب العناصر باستخدام الوسوم.'),
        ],
        codeLines: [
          CodeLine('<h1>My First Website</h1>', 'أنشئ عنواناً رئيسياً للنص My First Website.'),
          CodeLine('<p>I am learning HTML.</p>', 'أنشئ فقرة تحتوي على جملة تعلم HTML.'),
        ],
        output: 'A heading followed by a paragraph.',
        exercise: BilingualText('Write one heading and one paragraph for a personal page.', 'اكتب عنواناً وفقرة لصفحة شخصية بسيطة.'),
        question: BilingualText('What does HTML describe?', 'ماذا تصف HTML؟'),
        options: [
          BilingualText('The structure of page content', 'بنية محتوى الصفحة'),
          BilingualText('Only database storage', 'تخزين قواعد البيانات فقط'),
          BilingualText('The phone battery', 'بطارية الهاتف'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('HTML provides the structure of a web page.', 'توفر HTML البنية الأساسية لصفحة الإنترنت.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'data',
    titleEn: 'Databases and Backend',
    titleAr: 'قواعد البيانات والأنظمة الخلفية',
    description: BilingualText('Store information and connect applications to online services.', 'خزّن المعلومات واربط التطبيقات بالخدمات والأنظمة.'),
    icon: Icons.storage,
    color: Color(0xFFB7791F),
    topics: [
      BilingualText('Data modeling and SQL', 'نمذجة البيانات وSQL'),
      BilingualText('Firebase Authentication and Firestore', 'المصادقة وFirestore في Firebase'),
      BilingualText('Security and synchronization', 'الأمان ومزامنة البيانات'),
    ],
    lessons: [
      AcademyLesson(
        id: 'data-01',
        titleEn: 'What Is a Database?',
        titleAr: 'ما هي قاعدة البيانات؟',
        minutes: 25,
        summary: BilingualText('A database stores information in an organized way.', 'قاعدة البيانات تحفظ المعلومات بطريقة منظمة.'),
        explanations: [
          BilingualText('Applications often need to save information after they close.', 'تحتاج التطبيقات غالباً إلى حفظ المعلومات حتى بعد إغلاقها.'),
          BilingualText('A database helps store, find, update, and remove records.', 'تساعد قاعدة البيانات على حفظ السجلات والبحث عنها وتحديثها وحذفها.'),
          BilingualText('Choose a data structure that matches the application needs.', 'اختر بنية بيانات تناسب احتياجات التطبيق.'),
        ],
        codeLines: [
          CodeLine('SELECT name FROM students;', 'اطلب قراءة عمود name من جدول students.'),
        ],
        output: 'A list of student names.',
        exercise: BilingualText('List three kinds of information a learning app may need to save.', 'اذكر ثلاثة أنواع من المعلومات التي قد يحتاج تطبيق تعليمي إلى حفظها.'),
        question: BilingualText('Why does an app use a database?', 'لماذا يستخدم التطبيق قاعدة بيانات؟'),
        options: [
          BilingualText('To store and manage information', 'لحفظ المعلومات وإدارتها'),
          BilingualText('To change screen brightness only', 'لتغيير سطوع الشاشة فقط'),
          BilingualText('To replace the operating system', 'لاستبدال نظام التشغيل'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('Databases organize application data.', 'تنظم قواعد البيانات المعلومات التي يستخدمها التطبيق.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'ai',
    titleEn: 'Artificial Intelligence',
    titleAr: 'الذكاء الاصطناعي',
    description: BilingualText('Understand AI concepts and how applications use AI services.', 'افهم مفاهيم الذكاء الاصطناعي وكيف تستخدم التطبيقات خدماته.'),
    icon: Icons.psychology,
    color: Color(0xFF9B4D8B),
    topics: [
      BilingualText('AI and machine learning basics', 'أساسيات الذكاء الاصطناعي وتعلم الآلة'),
      BilingualText('AI APIs and evaluation', 'واجهات الذكاء الاصطناعي وتقييم النتائج'),
      BilingualText('Responsible AI use', 'الاستخدام المسؤول للذكاء الاصطناعي'),
    ],
    lessons: [
      AcademyLesson(
        id: 'ai-01',
        titleEn: 'What Is Artificial Intelligence?',
        titleAr: 'ما هو الذكاء الاصطناعي؟',
        minutes: 25,
        summary: BilingualText('AI is a broad field that builds systems for tasks such as recognition and prediction.', 'الذكاء الاصطناعي مجال واسع لبناء أنظمة تنفذ مهاماً مثل التعرف والتنبؤ.'),
        explanations: [
          BilingualText('Machine learning is one approach within AI.', 'تعلم الآلة أحد الأساليب المستخدمة ضمن الذكاء الاصطناعي.'),
          BilingualText('AI results should be checked for accuracy and safety.', 'يجب التحقق من دقة نتائج الذكاء الاصطناعي وسلامتها.'),
        ],
        codeLines: [
          CodeLine('user_question = "Explain loops"', 'خزّن سؤال المستخدم في متغير نصي.'),
          CodeLine('answer = ask_ai(user_question)', 'مثال تصوري: أرسل السؤال إلى خدمة ذكاء اصطناعي واستقبل الإجابة.'),
        ],
        output: 'The exact output depends on the AI service and the question.',
        exercise: BilingualText('Name one task where an AI assistant can help a learner.', 'اذكر مهمة واحدة يستطيع المساعد الذكي مساعدة المتعلم فيها.'),
        question: BilingualText('Which statement about AI is correct?', 'أي عبارة عن الذكاء الاصطناعي صحيحة؟'),
        options: [
          BilingualText('AI is a broad field of computer science', 'الذكاء الاصطناعي مجال واسع من علوم الحاسوب'),
          BilingualText('AI never makes mistakes', 'الذكاء الاصطناعي لا يخطئ أبداً'),
          BilingualText('AI is only a screen color', 'الذكاء الاصطناعي مجرد لون للشاشة'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('AI includes many methods and applications, and its output must be checked.', 'يشمل الذكاء الاصطناعي أساليب وتطبيقات متعددة، ويجب مراجعة نتائجه.'),
      ),
    ],
  ),
  AcademyCourse(
    id: 'engineering',
    titleEn: 'Professional Software Engineering',
    titleAr: 'هندسة البرمجيات والاحتراف',
    description: BilingualText('Learn professional workflows for testing, maintaining, and releasing software.', 'تعلّم أساليب العمل الاحترافية لاختبار البرامج وصيانتها ونشرها.'),
    icon: Icons.rocket_launch,
    color: Color(0xFF475569),
    topics: [
      BilingualText('Git and GitHub', 'Git وGitHub'),
      BilingualText('Testing and debugging', 'الاختبار واكتشاف الأخطاء'),
      BilingualText('Architecture, security, and release', 'هندسة الأنظمة والأمان والإصدار'),
    ],
    lessons: [
      AcademyLesson(
        id: 'engineering-01',
        titleEn: 'Git and Version Control',
        titleAr: 'Git وإدارة إصدارات المشروع',
        minutes: 25,
        summary: BilingualText('Version control records changes and helps developers work safely.', 'يسجل نظام إدارة الإصدارات التغييرات ويساعد المطورين على العمل بأمان.'),
        explanations: [
          BilingualText('Git records changes to files over time.', 'يسجل Git التغييرات التي تطرأ على الملفات بمرور الوقت.'),
          BilingualText('A commit saves a meaningful snapshot of your work.', 'يحفظ Commit لقطة مهمة من عملك البرمجي.'),
          BilingualText('A branch lets you work on a change separately.', 'يسمح Branch بالعمل على تعديل بصورة منفصلة عن الفرع الأساسي.'),
        ],
        codeLines: [
          CodeLine('git status', 'اعرض حالة الملفات والتغييرات في المستودع.'),
          CodeLine('git add .', 'جهّز التغييرات لإضافتها إلى عملية الحفظ.'),
          CodeLine('git commit -m "Add lesson"', 'احفظ التغييرات في Commit مع رسالة توضح العمل.'),
        ],
        output: 'Git records a new commit in the project history.',
        exercise: BilingualText('Explain why saving project history is useful.', 'اشرح لماذا يفيد الاحتفاظ بتاريخ تغييرات المشروع.'),
        question: BilingualText('What does a Git commit do?', 'ماذا تفعل عملية Git commit؟'),
        options: [
          BilingualText('Records a snapshot of changes', 'تحفظ لقطة من التغييرات'),
          BilingualText('Deletes the repository', 'تحذف المستودع'),
          BilingualText('Changes the programming language', 'تغيّر لغة البرمجة'),
        ],
        correctIndex: 0,
        answerExplanation: BilingualText('A commit records a point in the project history.', 'يسجل Commit نقطة محددة في تاريخ المشروع.'),
      ),
    ],
  ),
];

const List<BilingualText> glossaryTerms = [
  BilingualText('Algorithm', 'خوارزمية: خطوات مرتبة لحل مشكلة.'),
  BilingualText('Application (App)', 'تطبيق: برنامج يؤدي مهمة للمستخدم.'),
  BilingualText('API', 'واجهة برمجية: طريقة تواصل البرامج مع بعضها.'),
  BilingualText('Backend', 'النظام الخلفي: الجزء الذي يعالج البيانات على الخادم.'),
  BilingualText('Boolean', 'قيمة منطقية: إما true أو false.'),
  BilingualText('Class', 'صنف: قالب لإنشاء كائنات برمجية.'),
  BilingualText('Code', 'كود: تعليمات مكتوبة بلغة برمجية.'),
  BilingualText('Commit', 'حفظ تغييرات: لقطة من تغييرات المشروع في Git.'),
  BilingualText('Condition', 'شرط: تعبير يحدد أي مسار ينفذه البرنامج.'),
  BilingualText('Database', 'قاعدة بيانات: نظام منظم لحفظ المعلومات.'),
  BilingualText('Debugging', 'تصحيح الأخطاء: العثور على الأخطاء البرمجية وإصلاحها.'),
  BilingualText('Function', 'دالة: مجموعة تعليمات قابلة لإعادة الاستخدام.'),
  BilingualText('Frontend', 'الواجهة الأمامية: الجزء الذي يتفاعل معه المستخدم.'),
  BilingualText('Loop', 'حلقة تكرار: إعادة تنفيذ تعليمات أكثر من مرة.'),
  BilingualText('Variable', 'متغير: اسم يشير إلى قيمة في البرنامج.'),
  BilingualText('Widget', 'عنصر واجهة: جزء من واجهة Flutter.'),
  BilingualText('Framework', 'إطار عمل: أدوات وقواعد تساعد على بناء البرامج.'),
  BilingualText('Repository', 'مستودع: مكان لحفظ ملفات المشروع وتاريخه.'),
  BilingualText('Responsive Design', 'تصميم متجاوب: واجهة تتكيف مع أحجام الشاشات.'),
  BilingualText('Testing', 'اختبار: فحص البرنامج للتأكد من سلوكه الصحيح.'),
];
