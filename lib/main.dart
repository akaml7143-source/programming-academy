import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/academy_locale.dart';

import 'data/academy_data.dart';
import 'data/academy_curriculum_extension.dart';
import 'screens/visual_library_screen.dart';
import 'screens/developer_toolbox_screen.dart';
import 'screens/project_workspace_screen.dart';
import 'screens/live_web_preview.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AcademyApp());
}

class AcademyApp extends StatelessWidget {
  const AcademyApp({super.key, this.useNativePreview = true});

  final bool useNativePreview;

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF087F5B),
      brightness: Brightness.light,
    );
    return ValueListenableBuilder<bool>(
      valueListenable: academyEnglish,
      builder: (context, isEnglish, _) => MaterialApp(
      locale: Locale(isEnglish ? 'en' : 'ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: 'Programming Academy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        scaffoldBackgroundColor: const Color(0xFFF4F8F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F8F6),
          foregroundColor: Color(0xFF173B30),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE5EEE9)),
          ),
        ),
      ),
      home: AcademyShell(useNativePreview: useNativePreview),
      ),
    );
  }
}

class AcademyShell extends StatefulWidget {
  const AcademyShell({super.key, this.useNativePreview = true});

  final bool useNativePreview;

  @override
  State<AcademyShell> createState() => _AcademyShellState();
}

class _AcademyShellState extends State<AcademyShell> {
  int selectedIndex = 0;
  Set<String> completed = <String>{};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    academyEnglish.value = prefs.getBool('academy_language_english') ?? false;
    final saved = prefs.getStringList('completed_lessons') ?? <String>[];
    if (!mounted) return;
    setState(() {
      completed = saved.toSet();
      loading = false;
    });
  }

  Future<void> markCompleted(String lessonId) async {
    if (completed.contains(lessonId)) return;
    final updated = <String>{...completed, lessonId};
    setState(() => completed = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('completed_lessons', updated.toList());
  }

  Future<void> changeLanguage(bool english) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('academy_language_english', english);
    academyEnglish.value = english;
    if (mounted) setState(() => selectedIndex = 6);
  }

  void openLesson(AcademyLesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(
          lesson: lesson,
          alreadyCompleted: completed.contains(lesson.id),
          useNativePreview: widget.useNativePreview,
          onCompleted: () => markCompleted(lesson.id),
        ),
      ),
    );
  }

  void openVisualLibrary() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VisualLibraryScreen()),
    );
  }

  void openCourse(AcademyCourse course) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseDetailsScreen(
          course: course,
          completed: completed,
          onOpenLesson: openLesson,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isEnglish = academyEnglish.value;
    final pages = <Widget>[
      HomeScreen(completed: completed, onOpenCourse: openCourse, onOpenLesson: openLesson, onOpenVisualLibrary: openVisualLibrary),
      CoursesScreen(completed: completed, onOpenCourse: openCourse),
      CodeLabScreen(useNativePreview: widget.useNativePreview),
      ProgressScreen(completed: completed),
      const GlossaryScreen(),
      DeveloperToolboxScreen(onOpenLab: () => setState(() => selectedIndex = 2), useNativePreview: widget.useNativePreview),
      LanguageSettingsScreen(isEnglish: isEnglish, onChanged: changeLanguage),
    ];
    return Directionality(
      textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: pages[selectedIndex]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => setState(() => selectedIndex = index),
          destinations: [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: isEnglish ? 'Home' : 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: isEnglish ? 'Courses' : 'الدورات'),
            NavigationDestination(icon: Icon(Icons.code), label: isEnglish ? 'Lab' : 'المختبر'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: isEnglish ? 'Progress' : 'إنجازاتي'),
            NavigationDestination(icon: Icon(Icons.translate), label: isEnglish ? 'Glossary' : 'المصطلحات'),
            NavigationDestination(icon: Icon(Icons.build_circle_outlined), selectedIcon: Icon(Icons.build_circle), label: isEnglish ? 'Tools' : 'الأدوات'),
            NavigationDestination(icon: Icon(Icons.language), selectedIcon: Icon(Icons.language), label: isEnglish ? 'Language' : 'اللغة'),
          ],
        ),
      ),
    );
  }
}

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key, required this.isEnglish, required this.onChanged});
  final bool isEnglish;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => PageFrame(
    child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(isEnglish ? 'Language settings' : 'إعدادات اللغة',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
        const SizedBox(height: 8),
        Text(isEnglish
          ? 'Choose the language used for learning content and main navigation. Your lessons, notes, and projects are kept.'
          : 'اختر لغة محتوى التعلم والتنقل الرئيسي. لن تتأثر الدروس المحفوظة أو الملاحظات أو المشاريع عند تغيير اللغة.',
          textAlign: isEnglish ? TextAlign.left : TextAlign.right,
          style: const TextStyle(height: 1.6, color: Color(0xFF52645C))),
        const SizedBox(height: 20),
        Card(child: ListTile(
          leading: const Icon(Icons.translate, color: Color(0xFF087F5B)),
          title: const AcademyUiText('العربية'), subtitle: const Text('Arabic'),
          trailing: Icon(isEnglish ? Icons.radio_button_unchecked : Icons.radio_button_checked, color: const Color(0xFF087F5B)),
          onTap: () => onChanged(false))),
        Card(child: ListTile(
          leading: const Icon(Icons.language, color: Color(0xFF087F5B)),
          title: const Text('English'), subtitle: const Text('English interface'),
          trailing: Icon(isEnglish ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: const Color(0xFF087F5B)),
          onTap: () => onChanged(true))),
        const SizedBox(height: 12),
        Text(isEnglish
          ? 'The interface is available in Arabic and English. Programming code, filenames, and language keywords remain in their original form.'
          : 'واجهة التطبيق متاحة بالعربية والإنجليزية، وتبقى الأكواد وأسماء الملفات والكلمات البرمجية بلغتها الأصلية.',
          style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.5)),
      ],
    ),
  );
}

class BilingualPair extends StatelessWidget {
  const BilingualPair({super.key, required this.value, this.center = false, this.englishStyle, this.arabicStyle});
  final BilingualText value;
  final bool center;
  final TextStyle? englishStyle;
  final TextStyle? arabicStyle;

  @override
  Widget build(BuildContext context) {
    final english = academyEnglish.value;
    return Text(
      english ? value.en : value.ar,
      textDirection: english ? TextDirection.ltr : TextDirection.rtl,
      textAlign: center ? TextAlign.center : (english ? TextAlign.left : TextAlign.right),
      style: english
        ? (englishStyle ?? const TextStyle(color: Colors.grey, fontSize: 13, height: 1.5))
        : (arabicStyle ?? const TextStyle(color: Color(0xFF243F34), fontSize: 14, height: 1.6)),
    );
  }
}

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: child,
      ),
    );
  }
}

AcademyLesson findNextLesson(Set<String> completed) {
  for (final course in academyCurriculum) {
    for (final lesson in course.lessons) {
      if (!completed.contains(lesson.id)) return lesson;
    }
  }
  return academyCurriculum.first.lessons.first;
}

int get totalLessons => academyCurriculum.fold<int>(0, (sum, course) => sum + course.lessons.length);

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.completed,
    required this.onOpenCourse,
    required this.onOpenLesson,
    required this.onOpenVisualLibrary,
  });

  final Set<String> completed;
  final ValueChanged<AcademyCourse> onOpenCourse;
  final ValueChanged<AcademyLesson> onOpenLesson;
  final VoidCallback onOpenVisualLibrary;

  @override
  Widget build(BuildContext context) {
    final progress = totalLessons == 0 ? 0.0 : completed.length / totalLessons;
    final nextLesson = findNextLesson(completed);
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF075D46), Color(0xFF0D8967)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.school_rounded, color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Text(academyEnglish.value ? 'Programming Academy' : 'أكاديمية البرمجة', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(academyEnglish.value ? 'Your journey from zero to confident coding.' : 'رحلتك من الصفر إلى بناء مشاريعك البرمجية بثقة.', textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(color: Color(0xFFD6F3E7), fontSize: 13)), 
                const SizedBox(height: 4),

                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: HeaderStat(label: academyEnglish.value ? 'Completed lessons' : 'الدروس المكتملة', value: completed.length.toString())), 
                    const SizedBox(width: 10),
                    Expanded(child: HeaderStat(label: academyEnglish.value ? 'Daily goal' : 'الهدف اليومي', value: academyEnglish.value ? '60 minutes' : '60 دقيقة')), 
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 9,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFD88A)),
                  ),
                ),
                const SizedBox(height: 7),
                Text(academyEnglish.value ? '${(progress * 100).round()}% of current lessons' : '${(progress * 100).round()}% من الدروس الموجودة حالياً', style: const TextStyle(color: Colors.white, fontSize: 12)), 
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeading(title: academyEnglish.value ? 'Continue where you left off' : 'أكمل من حيث توقفت', subtitle: academyEnglish.value ? 'Continue learning' : 'أكمل التعلم'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  FilledButton(onPressed: () => onOpenLesson(nextLesson), child: Text(academyEnglish.value ? 'Start lesson' : 'ابدأ الدرس')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(nextLesson.titleAr, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(nextLesson.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(backgroundColor: Color(0xFFE2F3EB), child: Icon(Icons.play_arrow_rounded, color: Color(0xFF087F5B))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenVisualLibrary,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.arrow_back_rounded, color: Color(0xFF087F5B)),
                    Spacer(),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(academyEnglish.value ? 'Visual library' : 'المكتبة الصورية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
                          SizedBox(height: 4),
                          Text(academyEnglish.value ? 'Diagrams that explain programming visually' : 'رسومات ومخططات تشرح البرمجة بصرياً', textAlign: TextAlign.right, style: TextStyle(color: Colors.grey, fontSize: 12)),
                          SizedBox(height: 3),
                          Text('Visual programming library', textDirection: TextDirection.ltr, style: TextStyle(color: Color(0xFF087F5B), fontSize: 11)),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    CircleAvatar(backgroundColor: Color(0xFFE2F3EB), child: Icon(Icons.auto_awesome, color: Color(0xFF087F5B))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SectionHeading(title: academyUi('مسارات الأكاديمية'), subtitle: 'Learning paths'),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 690 ? 2 : 1;
              final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: academyCurriculum.map((course) {
                  return SizedBox(
                    width: width,
                    child: CourseCard(
                      course: course,
                      completed: completed,
                      onTap: () => onOpenCourse(course),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 18),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: BilingualPair(value: BilingualText('Learn one concept, practice it, then explain it in your own words.', 'تعلّم مفهوماً واحداً، وطبّقه، ثم حاول شرحه بكلماتك.')),
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderStat extends StatelessWidget {
  const HeaderStat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Color(0xFFD6F3E7), fontSize: 11)),
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: Text(subtitle, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.grey, fontSize: 11))),
        Text(title, style: const TextStyle(color: Color(0xFF173B30), fontSize: 17, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course, required this.completed, required this.onTap});

  final AcademyCourse course;
  final Set<String> completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = course.lessons.where((lesson) => completed.contains(lesson.id)).length;
    final ratio = course.lessons.isEmpty ? 0.0 : done / course.lessons.length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Expanded(child: Text(academyEnglish.value ? '${course.lessons.length} lessons available' : course.lessons.length.toString() + ' درس متاح حالياً', style: const TextStyle(color: Colors.grey, fontSize: 11))),
                  CircleAvatar(backgroundColor: course.color.withValues(alpha: 0.12), child: Icon(course.icon, color: course.color)),
                ],
              ),
              const SizedBox(height: 12),
              Text(academyEnglish.value ? course.titleEn : course.titleAr, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(academyEnglish.value ? course.titleAr : course.titleEn, textDirection: academyEnglish.value ? TextDirection.rtl : TextDirection.ltr, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              Text(academyEnglish.value ? course.description.en : course.description.ar, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF52645C), height: 1.5, fontSize: 12)),
              const SizedBox(height: 12),
              ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: ratio, minHeight: 6, backgroundColor: const Color(0xFFEAF0EC))),
              const SizedBox(height: 6),
              Text(academyEnglish.value ? '$done of ${course.lessons.length} completed' : done.toString() + ' من ' + course.lessons.length.toString() + ' مكتمل', style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key, required this.completed, required this.onOpenCourse});

  final Set<String> completed;
  final ValueChanged<AcademyCourse> onOpenCourse;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(academyEnglish.value ? 'Learning paths' : 'مسارات التعلم', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
          const SizedBox(height: 4),
          const Text('Courses • English title, then Arabic meaning.', textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          ...academyCurriculum.map((course) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CourseCard(course: course, completed: completed, onTap: () => onOpenCourse(course)),
              )),
        ],
      ),
    );
  }
}

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key, required this.course, required this.completed, required this.onOpenLesson});

  final AcademyCourse course;
  final Set<String> completed;
  final ValueChanged<AcademyLesson> onOpenLesson;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(academyEnglish.value ? course.titleEn : course.titleAr, maxLines: 1, overflow: TextOverflow.ellipsis)),
        body: PageFrame(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              BilingualPair(value: BilingualText(course.titleEn, course.titleAr)),
              const SizedBox(height: 8),
              BilingualPair(value: course.description),
              const SizedBox(height: 18),
              Text(academyEnglish.value ? 'What you will learn' : 'الموضوعات التي ستتعلمها', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ...course.topics.map((topic) => Padding(padding: const EdgeInsets.only(bottom: 10), child: BilingualPair(value: topic))),
              const SizedBox(height: 12),
              Text(academyEnglish.value ? 'Available lessons' : 'الدروس المتاحة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...course.lessons.asMap().entries.map((entry) {
                final index = entry.key;
                final lesson = entry.value;
                final isDone = completed.contains(lesson.id);
                return Card(
                  child: ListTile(
                    onTap: () => onOpenLesson(lesson),
                    leading: CircleAvatar(
                      backgroundColor: isDone ? const Color(0xFFE0F3E8) : const Color(0xFFF0F4F1),
                      child: Icon(isDone ? Icons.check : Icons.play_arrow, color: isDone ? const Color(0xFF087F5B) : Colors.blueGrey),
                    ),
                    title: Text((index + 1).toString() + '. ' + (academyEnglish.value ? lesson.titleEn : lesson.titleAr), textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(academyEnglish.value ? lesson.titleAr : lesson.titleEn, textDirection: academyEnglish.value ? TextDirection.rtl : TextDirection.ltr, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right),
                        Text(academyEnglish.value ? '${lesson.minutes} min • ${isDone ? 'Completed' : 'Not completed'}' : lesson.minutes.toString() + ' دقيقة • ' + (isDone ? 'مكتمل' : 'غير مكتمل')),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_left),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson, required this.alreadyCompleted, required this.onCompleted, this.useNativePreview = true});

  final AcademyLesson lesson;
  final bool alreadyCompleted;
  final Future<void> Function() onCompleted;
  final bool useNativePreview;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int? selectedAnswer;
  bool checked = false;
  bool saved = false;
  int revealedCodeSteps = 1;

  void _revealNextCodeStep() {
    if (revealedCodeSteps >= widget.lesson.codeLines.length) return;
    setState(() => revealedCodeSteps += 1);
  }

  void _revealPreviousCodeStep() {
    if (revealedCodeSteps <= 1) return;
    setState(() => revealedCodeSteps -= 1);
  }

  void _resetCodeSteps() {
    setState(() => revealedCodeSteps = 1);
  }

  String _webPreviewDocument(AcademyLesson lesson) {
    final source = lesson.codeLines.take(revealedCodeSteps).map((line) => line.code).join('\\n');
    const baseStyle = '<meta name="viewport" content="width=device-width, initial-scale=1"><style>body{font-family:Arial,sans-serif;padding:18px;background:#eef6f0;color:#173b30}button{padding:10px 16px;border:0;border-radius:10px;background:#087f5b;color:white}.card{background:white;padding:20px;border-radius:18px;box-shadow:0 8px 24px #173b3020}.toolbar{display:flex;justify-content:space-between;align-items:center;gap:8px}.cards{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}.cards article{background:white;border-radius:12px;padding:16px}@media(max-width:480px){.cards{grid-template-columns:1fr}}</style>';
    if (lesson.id == 'web-02') {
      return '<html><head>$baseStyle<style>$source</style></head><body><article class="card"><h1>Responsive card</h1><p>غيّر عرض الشاشة لملاحظة التكيف.</p></article></body></html>';
    }
    if (lesson.id == 'web-05') {
      return '<html><head>$baseStyle<style>$source</style></head><body><nav class="toolbar"><button>Home</button><button>Lessons</button><button>Profile</button></nav></body></html>';
    }
    if (lesson.id == 'web-06') {
      return '<html><head>$baseStyle<style>$source</style></head><body><section class="cards"><article>Card 1</article><article>Card 2</article><article>Card 3</article></section></body></html>';
    }
    if (lesson.id == 'web-03') {
      return '<html><head>$baseStyle</head><body><button id="save">Save</button><p id="message">Waiting...</p><script>$source</script></body></html>';
    }
    if (lesson.id == 'web-07') {
      return '<html><head>$baseStyle</head><body><button id="hello">Click me</button><p id="message">Waiting...</p><script>$source</script></body></html>';
    }
    if (lesson.id.startsWith('web-')) {
      return '<html><head>$baseStyle</head><body><main>$source</main></body></html>';
    }
    return '';
  }

  Widget _buildGuidedPreview(AcademyLesson lesson) {
    final isWeb = lesson.id.startsWith('web-');
    final complete = revealedCodeSteps >= lesson.codeLines.length;
    if (isWeb) {
      final document = _webPreviewDocument(lesson);
      return SizedBox(
        height: 230,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: widget.useNativePreview
              ? LiveWebPreview(source: document)
              : SafeHtmlPreview(source: document),
        ),
      );
    }
    if (lesson.id.startsWith('flutter-')) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFF0F7F3), borderRadius: BorderRadius.circular(16)),
        child: Center(
          child: Container(
            width: 190,
            constraints: const BoxConstraints(minHeight: 220),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFB8CFC2)), boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 12)]),
            child: Column(
              children: [
                Container(height: 24, decoration: BoxDecoration(color: const Color(0xFFE7F3EC), borderRadius: BorderRadius.circular(10)), child: const Center(child: AcademyUiText('معاينة واجهة', style: TextStyle(fontSize: 10)))),
                const SizedBox(height: 12),
                Text(lesson.titleAr, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(academyEnglish.value ? 'Step $revealedCodeSteps of ${lesson.codeLines.length}' : 'الخطوة $revealedCodeSteps من ${lesson.codeLines.length}', style: const TextStyle(color: Color(0xFF087F5B), fontSize: 11)),
                const SizedBox(height: 12),
                Container(height: 38, width: double.infinity, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFE8F4EC), borderRadius: BorderRadius.circular(10)), child: const AcademyUiText('عنصر واجهة تجريبي', style: TextStyle(fontSize: 11))),
                const SizedBox(height: 8),
                const AcademyUiText('تصور مرئي تعليمي، وليس تشغيل Flutter كاملاً', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.grey)),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(children: [Icon(Icons.terminal, color: Color(0xFFB8F0D4), size: 18), SizedBox(width: 8), AcademyUiText('نموذج المخرجات | Output preview', style: TextStyle(color: Color(0xFFB8F0D4), fontWeight: FontWeight.bold, fontSize: 12))]),
          const SizedBox(height: 10),
          Text(
            complete ? lesson.output : 'تُضاف خطوات الكود بالتتابع. تظهر النتيجة النموذجية بعد إكمال المثال.',
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: Color(0xFFD9F5E4), fontFamily: 'monospace', height: 1.5),
          ),
          const SizedBox(height: 7),
          const AcademyUiText('هذه نتيجة تعليمية مرجعية؛ شغّل Python أو Dart من المختبر للتنفيذ الفعلي.', style: TextStyle(color: Color(0xFF9CBBAA), fontSize: 10, height: 1.4)),
        ],
      ),
    );
  }

  Future<void> checkAnswer() async {
    if (selectedAnswer == null) return;
    setState(() => checked = true);
    final correct = selectedAnswer == widget.lesson.correctIndex;
    if (correct && !widget.alreadyCompleted && !saved) {
      await widget.onCompleted();
      saved = true;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(academyEnglish.value ? (correct ? 'Correct answer! Your progress has been saved.' : 'Review the explanation and try again.') : (correct ? 'إجابة صحيحة! تم حفظ تقدمك.' : 'راجع الشرح وحاول مرة أخرى.')),
        backgroundColor: correct ? const Color(0xFF087F5B) : const Color(0xFF9B493D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    return Directionality(
      textDirection: academyEnglish.value ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(academyEnglish.value ? lesson.titleEn : lesson.titleAr, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            if (widget.alreadyCompleted || saved)
              const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: Icon(Icons.verified, color: Color(0xFF087F5B))),
          ],
        ),
        body: PageFrame(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              Text(academyEnglish.value ? lesson.titleAr : lesson.titleEn, textDirection: academyEnglish.value ? TextDirection.rtl : TextDirection.ltr, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 5),
              Text(academyEnglish.value ? lesson.titleEn : lesson.titleAr, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
              const SizedBox(height: 8),
              Text(academyEnglish.value ? '${lesson.minutes} min' : lesson.minutes.toString() + ' دقيقة', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 14),
              LessonSection(title: academyEnglish.value ? 'Lesson summary' : 'ملخص الدرس', child: BilingualPair(value: lesson.summary)),
              const SizedBox(height: 12),
              LessonSection(
                title: academyEnglish.value ? 'Explanation' : 'الشرح',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: lesson.explanations.map((item) => Padding(padding: const EdgeInsets.only(bottom: 13), child: BilingualPair(value: item))).toList(),
                ),
              ),
              const SizedBox(height: 12),
              LessonSection(
                title: academyEnglish.value ? 'Code example' : 'مثال برمجي • Code example',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: lesson.codeLines.take(revealedCodeSteps).map((line) => Padding(
                              padding: const EdgeInsets.only(bottom: 13),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SelectableText(line.code, textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB8F0D4), fontFamily: 'monospace', fontSize: 13, height: 1.5)),
                                  const SizedBox(height: 5),
                                  Text(line.ar, textAlign: TextAlign.right, style: const TextStyle(color: Color(0xFFE0EBE5), fontSize: 12, height: 1.5)),
                                ],
                              ),
                            )).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Text(academyEnglish.value ? 'Step $revealedCodeSteps of ${lesson.codeLines.length}' : 'الخطوة $revealedCodeSteps من ${lesson.codeLines.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF087F5B)))),
                        TextButton.icon(onPressed: _resetCodeSteps, icon: const Icon(Icons.restart_alt), label: const AcademyUiText('من البداية')),
                      ],
                    ),
                    LinearProgressIndicator(value: revealedCodeSteps / lesson.codeLines.length, minHeight: 6, borderRadius: BorderRadius.circular(8)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: OutlinedButton.icon(onPressed: revealedCodeSteps > 1 ? _revealPreviousCodeStep : null, icon: const Icon(Icons.arrow_forward), label: const AcademyUiText('السابق'))),
                        const SizedBox(width: 8),
                        Expanded(child: FilledButton.icon(onPressed: revealedCodeSteps < lesson.codeLines.length ? _revealNextCodeStep : null, icon: const Icon(Icons.arrow_back), label: Text(revealedCodeSteps < lesson.codeLines.length ? 'الخطوة التالية' : 'اكتمل الكود'))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const AcademyUiText('المعاينة خطوة بخطوة | Step-by-step preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    _buildGuidedPreview(lesson),
                    const SizedBox(height: 10),
                    if (revealedCodeSteps == lesson.codeLines.length) ...[
                      const AcademyUiText('Expected output • النتيجة المتوقعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 5),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFEAF4EE), borderRadius: BorderRadius.circular(12)),
                        child: SelectableText(lesson.output, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFF194B39))),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LessonSection(title: academyUi('تمرين عملي'), child: BilingualPair(value: lesson.exercise)),
              const SizedBox(height: 12),
              LessonSection(
                title: academyUi('اختبر فهمك'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BilingualPair(value: lesson.question),
                    const SizedBox(height: 12),
                    ...lesson.options.asMap().entries.map((entry) {
                      final index = entry.key;
                      final option = entry.value;
                      final isSelected = selectedAnswer == index;
                      Color borderColor = const Color(0xFFE0E9E3);
                      Color fillColor = Colors.white;
                      if (checked && index == lesson.correctIndex) {
                        borderColor = const Color(0xFF087F5B);
                        fillColor = const Color(0xFFE5F4EB);
                      } else if (checked && isSelected) {
                        borderColor = const Color(0xFFB34E42);
                        fillColor = const Color(0xFFFFEFED);
                      } else if (isSelected) {
                        borderColor = const Color(0xFF087F5B);
                        fillColor = const Color(0xFFF0F8F3);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: checked ? null : () => setState(() => selectedAnswer = index),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: fillColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderColor)),
                            child: Row(
                              children: [
                                Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: borderColor),
                                const SizedBox(width: 10),
                                Expanded(child: BilingualPair(value: option)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    FilledButton(onPressed: selectedAnswer == null || checked ? null : checkAnswer, child: const AcademyUiText('تحقق من الإجابة')),
                    if (checked) ...[
                      const SizedBox(height: 12),
                      BilingualPair(value: lesson.answerExplanation),
                      TextButton(
                        onPressed: () => setState(() {
                          selectedAnswer = null;
                          checked = false;
                        }),
                        child: const AcademyUiText('إعادة المحاولة'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LessonSection extends StatelessWidget {
  const LessonSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(academyUi(title), textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
            const SizedBox(height: 13),
            child,
          ],
        ),
      ),
    );
  }
}

class CodeLabScreen extends StatelessWidget {
  const CodeLabScreen({super.key, this.useNativePreview = true});
  final bool useNativePreview;

  @override
  Widget build(BuildContext context) {
    return ProjectWorkspaceScreen(useNativePreview: useNativePreview);
  }
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.completed});

  final Set<String> completed;

  @override
  Widget build(BuildContext context) {
    final ratio = totalLessons == 0 ? 0.0 : completed.length / totalLessons;
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AcademyUiText('إنجازاتي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
          const SizedBox(height: 4),
          const Text('My learning progress', textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    width: 142,
                    height: 142,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(value: ratio, strokeWidth: 12, backgroundColor: const Color(0xFFE5EEE9), color: const Color(0xFF087F5B)),
                        Center(child: Text((ratio * 100).round().toString() + '%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(academyEnglish.value ? '${completed.length} of $totalLessons lessons completed' : completed.length.toString() + ' من ' + totalLessons.toString() + ' درس مكتمل', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(height: 4),
                  const AcademyUiText('يُحفظ تقدمك على هذا الجهاز تلقائياً.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const AcademyUiText('تقدم كل مسار', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 10),
          ...academyCurriculum.map((course) {
            final count = course.lessons.where((lesson) => completed.contains(lesson.id)).length;
            final courseRatio = course.lessons.isEmpty ? 0.0 : count / course.lessons.length;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(academyEnglish.value ? course.titleEn : course.titleAr, textAlign: academyEnglish.value ? TextAlign.left : TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: courseRatio, minHeight: 7)),
                    const SizedBox(height: 5),
                    Text(academyEnglish.value ? '$count of ${course.lessons.length} lessons' : count.toString() + ' من ' + course.lessons.length.toString() + ' دروس', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  static const List<BilingualText> terms = [
    BilingualText('Abstraction', 'التجريد: إخفاء التفاصيل غير الضرورية وإظهار ما يحتاجه المستخدم.'),
    BilingualText('Algorithm', 'خوارزمية: خطوات مرتبة لحل مشكلة.'),
    BilingualText('Application (App)', 'تطبيق: برنامج يؤدي مهمة للمستخدم.'),
    BilingualText('API', 'واجهة برمجية: طريقة تواصل البرامج مع بعضها.'),
    BilingualText('API Endpoint', 'نقطة نهاية API: عنوان محدد يستقبل طلباً أو يعيد بيانات.'),
    BilingualText('Array', 'مصفوفة: مجموعة عناصر مرتبة يمكن الوصول إليها بالفهرس.'),
    BilingualText('Async', 'غير متزامن: عمل قد يكتمل لاحقاً من دون إيقاف بقية التطبيق.'),
    BilingualText('Authentication', 'المصادقة: التحقق من هوية المستخدم.'),
    BilingualText('Authorization', 'تحديد الصلاحيات: تقرير ما يُسمح للمستخدم بالوصول إليه.'),
    BilingualText('Await', 'انتظار النتيجة: انتظار اكتمال عملية غير متزامنة داخل دالة مناسبة.'),
    BilingualText('Backend', 'النظام الخلفي: الجزء الذي يعالج البيانات على الخادم.'),
    BilingualText('Binary', 'ثنائي: نظام تمثيل يعتمد على الصفر والواحد.'),
    BilingualText('Boolean', 'قيمة منطقية: إما true أو false.'),
    BilingualText('Branch', 'فرع Git: مسار مستقل لتطوير تغييرات دون تعديل الفرع الرئيسي مباشرة.'),
    BilingualText('Build', 'بناء: تحويل المشروع إلى نسخة قابلة للتشغيل أو التوزيع.'),
    BilingualText('Bug', 'خطأ برمجي: سلوك غير صحيح أو غير متوقع في البرنامج.'),
    BilingualText('Cache', 'ذاكرة مؤقتة: تخزين مؤقت لتسريع الوصول إلى البيانات.'),
    BilingualText('Class', 'صنف: قالب لإنشاء كائنات برمجية.'),
    BilingualText('Clean Code', 'كود منظم: كتابة واضحة يسهل فهمها واختبارها وصيانتها.'),
    BilingualText('Code', 'كود: تعليمات مكتوبة بلغة برمجية.'),
    BilingualText('Commit', 'حفظ تغييرات: لقطة من تغييرات المشروع في Git.'),
    BilingualText('Condition', 'شرط: تعبير يحدد أي مسار ينفذه البرنامج.'),
    BilingualText('Constructor', 'بنّاء: دالة خاصة تهيئ الكائن عند إنشائه.'),
    BilingualText('CSS', 'تنسيق صفحات الويب: لغة تحدد الألوان والأحجام والتخطيط.'),
    BilingualText('Database', 'قاعدة بيانات: نظام منظم لحفظ المعلومات.'),
    BilingualText('Debugging', 'تصحيح الأخطاء: العثور على الأخطاء البرمجية وإصلاحها.'),
    BilingualText('DOM', 'نموذج عناصر المستند: تمثيل صفحة الويب كعناصر يمكن قراءتها وتعديلها.'),
    BilingualText('Exception', 'استثناء: حدث غير اعتيادي يمكن للبرنامج التعامل معه.'),
    BilingualText('Firebase', 'فايربيس: منصة خدمات تساعد في المصادقة وقواعد البيانات وخدمات التطبيقات.'),
    BilingualText('Flexbox', 'تخطيط مرن: طريقة CSS لترتيب العناصر وتوزيع المساحة بينها.'),
    BilingualText('Flutter', 'فلاتر: إطار عمل لبناء تطبيقات متعددة المنصات.'),
    BilingualText('Frontend', 'الواجهة الأمامية: الجزء الذي يتفاعل معه المستخدم.'),
    BilingualText('Function', 'دالة: مجموعة تعليمات قابلة لإعادة الاستخدام.'),
    BilingualText('Git', 'نظام إدارة الإصدارات: أداة لتتبع تغييرات ملفات المشروع.'),
    BilingualText('GitHub', 'منصة لاستضافة المستودعات والتعاون على المشاريع البرمجية.'),
    BilingualText('HTML', 'لغة بناء صفحات الويب: تحدد محتوى الصفحة وهيكلها.'),
    BilingualText('HTTP', 'بروتوكول نقل النص التشعبي: قواعد تبادل الطلبات والاستجابات عبر الويب.'),
    BilingualText('IDE', 'بيئة تطوير متكاملة: برنامج يجمع محرر الكود وأدوات التطوير.'),
    BilingualText('Index', 'فهرس: رقم أو مفتاح يحدد موضع عنصر داخل مجموعة.'),
    BilingualText('JSON', 'صيغة بيانات نصية: طريقة شائعة لتمثيل البيانات وتبادلها.'),
    BilingualText('Key-Value', 'مفتاح وقيمة: طريقة لربط اسم أو مفتاح بقيمة مقابلة.'),
    BilingualText('List', 'قائمة: مجموعة عناصر مرتبة.'),
    BilingualText('Loop', 'حلقة تكرار: إعادة تنفيذ تعليمات أكثر من مرة.'),
    BilingualText('Machine Learning', 'التعلم الآلي: أساليب تتعلم الأنماط من البيانات.'),
    BilingualText('Map', 'خريطة بيانات: بنية تربط المفاتيح بالقيم.'),
    BilingualText('Method', 'دالة تابعة لكائن أو صنف وتصف سلوكاً مرتبطاً به.'),
    BilingualText('Null Safety', 'سلامة القيم الفارغة: قواعد تقلل أخطاء التعامل مع القيم غير الموجودة.'),
    BilingualText('Object', 'كائن: نسخة من صنف تحمل بيانات وسلوكاً.'),
    BilingualText('Offline-first', 'التصميم المعتمد على العمل المحلي أولاً: استمرار الميزات الأساسية دون إنترنت.'),
    BilingualText('Package', 'حزمة: مجموعة كود جاهزة يمكن إضافتها إلى المشروع.'),
    BilingualText('Parameter', 'معامل: مدخل معلن تستقبله الدالة.'),
    BilingualText('Query', 'استعلام: طلب محدد لقراءة البيانات أو تعديلها.'),
    BilingualText('REST API', 'واجهة REST: أسلوب لتنظيم تبادل البيانات عبر طلبات HTTP.'),
    BilingualText('Repository', 'مستودع: مكان لحفظ ملفات المشروع وتاريخه.'),
    BilingualText('Responsive Design', 'تصميم متجاوب: واجهة تتكيف مع أحجام الشاشات.'),
    BilingualText('SQL', 'لغة الاستعلامات المهيكلة: لغة للتعامل مع قواعد البيانات العلائقية.'),
    BilingualText('State', 'حالة: بيانات تصف الوضع الحالي للواجهة أو التطبيق.'),
    BilingualText('String', 'نص: سلسلة من الأحرف والرموز.'),
    BilingualText('Syntax', 'قواعد الكتابة: القواعد التي يجب أن يلتزم بها الكود.'),
    BilingualText('Test Case', 'حالة اختبار: مدخلات وخطوات ونتيجة متوقعة لفحص سلوك محدد.'),
    BilingualText('Testing', 'اختبار: فحص البرنامج للتأكد من سلوكه الصحيح.'),
    BilingualText('UI', 'واجهة المستخدم: الأجزاء المرئية التي يتعامل معها المستخدم.'),
    BilingualText('UX', 'تجربة المستخدم: جودة وسهولة رحلة المستخدم داخل التطبيق.'),
    BilingualText('Variable', 'متغير: اسم يشير إلى قيمة في البرنامج.'),
    BilingualText('Version Control', 'إدارة الإصدارات: تتبع التغييرات والعودة إلى نسخ سابقة عند الحاجة.'),
    BilingualText('Widget', 'عنصر واجهة: جزء من واجهة Flutter.'),
    BilingualText('Widget Tree', 'شجرة العناصر: بنية توضح تداخل عناصر Flutter وعلاقاتها.'),
    BilingualText('Framework', 'إطار عمل: أدوات وقواعد تساعد على بناء البرامج.'),
  ];

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final normalized = query.trim().toLowerCase();
    final matches = GlossaryScreen.terms.where((term) =>
      normalized.isEmpty ||
      term.en.toLowerCase().contains(normalized) ||
      term.ar.toLowerCase().contains(normalized),
    ).toList(growable: false);
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AcademyUiText('قاموس المصطلحات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
          const SizedBox(height: 4),
          const Text('English programming terms • Arabic meanings', textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 6),
          const AcademyUiText('كل مصطلح إنجليزي وتحته معناه باللغة العربية.', style: TextStyle(color: Color(0xFF52645C))),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: academyUi('ابحث عن مصطلح بالعربي أو بالإنجليزي...'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 8),
          Text(academyEnglish.value ? 'Terms: ${matches.length}' : 'عدد المصطلحات: ${matches.length}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          if (matches.isEmpty)
            const Padding(padding: EdgeInsets.all(22), child: AcademyUiText('لم نعثر على مصطلح مطابق. جرّب كلمة أخرى.', textAlign: TextAlign.center))
          else
            ...matches.map((term) => Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: BilingualPair(
                  value: term,
                  englishStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF087F5B)),
                  arabicStyle: const TextStyle(fontSize: 13, color: Color(0xFF29463B), height: 1.5),
                ),
              ),
            )),
        ],
      ),
    );
  }
}


/// A dependency-free, safe live renderer for the small HTML subset taught first.
class LiveHtmlPreview extends StatelessWidget {
  const LiveHtmlPreview({super.key, required this.source});
  final String source;

  @override
  Widget build(BuildContext context) {
    final tokens = RegExp(r'<(h1|h2|h3|p|div|button|br)\b[^>]*>(.*?)</\1\s*>|<br\s*/?>',
      caseSensitive: false, dotAll: true).allMatches(source);
    final children = <Widget>[];
    for (final match in tokens) {
      final tag = (match.group(1) ?? 'br').toLowerCase();
      final raw = match.group(2) ?? '';
      final value = raw.replaceAll(RegExp(r'<[^>]*>'), '')
          .replaceAll('&amp;', '&').replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>').replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'");
      if (tag == 'br') {
        children.add(const SizedBox(height: 8));
      } else if (tag == 'button') {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: FilledButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(academyEnglish.value ? 'Tapped: $value' : 'تم الضغط على: $value'))),
            child: Text(value.isEmpty ? 'زر' : value),
          ),
        ));
      } else {
        final style = tag == 'h1'
            ? const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF173B30))
            : tag == 'h2' || tag == 'h3'
                ? const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF087F5B))
                : const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF52645C));
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(value, style: style),
        ));
      }
    }
    if (children.isEmpty && source.trim().isNotEmpty) {
      children.add(Text(source, style: const TextStyle(fontSize: 12)));
    }
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
