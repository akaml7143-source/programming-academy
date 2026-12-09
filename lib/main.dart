import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/academy_data.dart';
import 'screens/visual_library_screen.dart';
import 'screens/developer_toolbox_screen.dart';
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
    return MaterialApp(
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

  void openLesson(AcademyLesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(
          lesson: lesson,
          alreadyCompleted: completed.contains(lesson.id),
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
    final pages = <Widget>[
      HomeScreen(completed: completed, onOpenCourse: openCourse, onOpenLesson: openLesson, onOpenVisualLibrary: openVisualLibrary),
      CoursesScreen(completed: completed, onOpenCourse: openCourse),
      CodeLabScreen(useNativePreview: widget.useNativePreview),
      ProgressScreen(completed: completed),
      const GlossaryScreen(),
      DeveloperToolboxScreen(onOpenLab: () => setState(() => selectedIndex = 2)),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: pages[selectedIndex]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => setState(() => selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'الدورات'),
            NavigationDestination(icon: Icon(Icons.code), label: 'المختبر'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'إنجازاتي'),
            NavigationDestination(icon: Icon(Icons.translate), label: 'المصطلحات'),
            NavigationDestination(icon: Icon(Icons.build_circle_outlined), selectedIcon: Icon(Icons.build_circle), label: 'الأدوات'),
          ],
        ),
      ),
    );
  }
}

class BilingualPair extends StatelessWidget {
  const BilingualPair({
    super.key,
    required this.value,
    this.center = false,
    this.englishStyle,
    this.arabicStyle,
  });

  final BilingualText value;
  final bool center;
  final TextStyle? englishStyle;
  final TextStyle? arabicStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.end,
      children: [
        Text(
          value.en,
          textDirection: TextDirection.ltr,
          textAlign: center ? TextAlign.center : TextAlign.right,
          style: englishStyle ?? const TextStyle(color: Colors.grey, fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 4),
        Text(
          value.ar,
          textAlign: center ? TextAlign.center : TextAlign.right,
          style: arabicStyle ?? const TextStyle(color: Color(0xFF243F34), fontSize: 14, height: 1.6),
        ),
      ],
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
  for (final course in academyCourses) {
    for (final lesson in course.lessons) {
      if (!completed.contains(lesson.id)) return lesson;
    }
  }
  return academyCourses.first.lessons.first;
}

int get totalLessons => academyCourses.fold<int>(0, (sum, course) => sum + course.lessons.length);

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
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.school_rounded, color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Text('أكاديمية البرمجة', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Your journey from zero to confident coding.', textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: TextStyle(color: Color(0xFFD6F3E7), fontSize: 13)),
                const SizedBox(height: 4),
                const Text('رحلتك من الصفر إلى فهم البرمجة وبناء مشاريعك بنفسك.', style: TextStyle(color: Colors.white, fontSize: 15, height: 1.5), textAlign: TextAlign.right),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: HeaderStat(label: 'الدروس المكتملة', value: completed.length.toString())),
                    const SizedBox(width: 10),
                    const Expanded(child: HeaderStat(label: 'الهدف اليومي', value: '60 دقيقة')),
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
                Text((progress * 100).round().toString() + '% من الدروس الموجودة حالياً', style: const TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeading(title: 'أكمل من حيث توقفت', subtitle: 'Continue learning'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  FilledButton(onPressed: () => onOpenLesson(nextLesson), child: const Text('ابدأ الدرس')),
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
              child: const Padding(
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
                          Text('المكتبة الصورية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
                          SizedBox(height: 4),
                          Text('رسومات ومخططات تشرح البرمجة بصرياً', textAlign: TextAlign.right, style: TextStyle(color: Colors.grey, fontSize: 12)),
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
          const SectionHeading(title: 'مسارات الأكاديمية', subtitle: 'Learning paths'),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 690 ? 2 : 1;
              final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: academyCourses.map((course) {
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
                  Expanded(child: Text(course.lessons.length.toString() + ' درس متاح حالياً', style: const TextStyle(color: Colors.grey, fontSize: 11))),
                  CircleAvatar(backgroundColor: course.color.withValues(alpha: 0.12), child: Icon(course.icon, color: course.color)),
                ],
              ),
              const SizedBox(height: 12),
              Text(course.titleAr, textAlign: TextAlign.right, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(course.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              Text(course.description.ar, textAlign: TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF52645C), height: 1.5, fontSize: 12)),
              const SizedBox(height: 12),
              ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: ratio, minHeight: 6, backgroundColor: const Color(0xFFEAF0EC))),
              const SizedBox(height: 6),
              Text(done.toString() + ' من ' + course.lessons.length.toString() + ' مكتمل', style: const TextStyle(color: Colors.grey, fontSize: 11)),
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
          const Text('مسارات التعلم', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
          const SizedBox(height: 4),
          const Text('Courses • English title, then Arabic meaning.', textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          ...academyCourses.map((course) => Padding(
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(course.titleAr, maxLines: 1, overflow: TextOverflow.ellipsis)),
        body: PageFrame(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              BilingualPair(value: BilingualText(course.titleEn, course.description.ar)),
              const SizedBox(height: 18),
              const Text('الموضوعات التي ستتعلمها', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ...course.topics.map((topic) => Padding(padding: const EdgeInsets.only(bottom: 10), child: BilingualPair(value: topic))),
              const SizedBox(height: 12),
              const Text('الدروس المتاحة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
                    title: Text((index + 1).toString() + '. ' + lesson.titleAr, textAlign: TextAlign.right),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(lesson.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                        Text(lesson.minutes.toString() + ' دقيقة • ' + (isDone ? 'مكتمل' : 'غير مكتمل')),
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
  const LessonScreen({super.key, required this.lesson, required this.alreadyCompleted, required this.onCompleted});

  final AcademyLesson lesson;
  final bool alreadyCompleted;
  final Future<void> Function() onCompleted;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int? selectedAnswer;
  bool checked = false;
  bool saved = false;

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
        content: Text(correct ? 'إجابة صحيحة! تم حفظ تقدمك.' : 'راجع الشرح وحاول مرة أخرى.'),
        backgroundColor: correct ? const Color(0xFF087F5B) : const Color(0xFF9B493D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(lesson.titleAr, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            if (widget.alreadyCompleted || saved)
              const Padding(padding: EdgeInsetsDirectional.only(end: 16), child: Icon(Icons.verified, color: Color(0xFF087F5B))),
          ],
        ),
        body: PageFrame(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              Text(lesson.titleEn, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 5),
              Text(lesson.titleAr, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
              const SizedBox(height: 8),
              Text(lesson.minutes.toString() + ' دقيقة', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 14),
              LessonSection(title: 'ملخص الدرس', child: BilingualPair(value: lesson.summary)),
              const SizedBox(height: 12),
              LessonSection(
                title: 'الشرح',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: lesson.explanations.map((item) => Padding(padding: const EdgeInsets.only(bottom: 13), child: BilingualPair(value: item))).toList(),
                ),
              ),
              const SizedBox(height: 12),
              LessonSection(
                title: 'مثال برمجي • Code example',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(color: const Color(0xFF14251F), borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: lesson.codeLines.map((line) => Padding(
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
                    const SizedBox(height: 10),
                    const Text('Expected output • النتيجة المتوقعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 5),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFFEAF4EE), borderRadius: BorderRadius.circular(12)),
                      child: SelectableText(lesson.output, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'monospace', color: Color(0xFF194B39))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LessonSection(title: 'تمرين عملي', child: BilingualPair(value: lesson.exercise)),
              const SizedBox(height: 12),
              LessonSection(
                title: 'اختبر فهمك',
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
                    FilledButton(onPressed: selectedAnswer == null || checked ? null : checkAnswer, child: const Text('تحقق من الإجابة')),
                    if (checked) ...[
                      const SizedBox(height: 12),
                      BilingualPair(value: lesson.answerExplanation),
                      TextButton(
                        onPressed: () => setState(() {
                          selectedAnswer = null;
                          checked = false;
                        }),
                        child: const Text('إعادة المحاولة'),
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
            Text(title, textAlign: TextAlign.right, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
            const SizedBox(height: 13),
            child,
          ],
        ),
      ),
    );
  }
}

class CodeLabScreen extends StatefulWidget {
  const CodeLabScreen({super.key, this.useNativePreview = true});

  final bool useNativePreview;
  @override
  State<CodeLabScreen> createState() => _CodeLabScreenState();
}

class _CodeLabScreenState extends State<CodeLabScreen> {
  final TextEditingController controller = TextEditingController(
    text: '<h1>My first app</h1>\n<p>I am learning to build apps.</p>\n<button>Start</button>',
  );
  String selectedLanguage = 'HTML';
  int device = 0;

  @override
  void initState() {
    super.initState();
    controller.addListener(_refresh);
    loadDraft();
  }

  void _refresh() { if (mounted) setState(() {}); }

  Future<void> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('code_lab_draft');
    final language = prefs.getString('code_lab_language') ?? 'HTML';
    if (!mounted) return;
    setState(() {
      if (saved != null) controller.text = saved;
      selectedLanguage = language;
    });
  }

  Future<void> saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('code_lab_draft', controller.text);
    await prefs.setString('code_lab_language', selectedLanguage);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ المشروع على هذا الجهاز.')));
  }

  void useTemplate(String language, String code) {
    setState(() {
      selectedLanguage = language;
      controller.value = TextEditingValue(
        text: code, selection: TextSelection.collapsed(offset: code.length));
    });
    saveDraft();
  }

  Widget _phone() {
    final html = selectedLanguage == 'HTML';
    return Center(
      child: Container(
        width: device == 0 ? 238 : 270,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: const Color(0xFF17231F),
          borderRadius: BorderRadius.circular(34),
          boxShadow: const [BoxShadow(color: Color(0x26000000),
            blurRadius: 16, offset: Offset(0, 7))]),
        child: Container(
          height: 420, clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: const Color(0xFFF7FBF8),
            borderRadius: BorderRadius.circular(27)),
          child: Column(children: [
            Container(height: 26, alignment: Alignment.center,
              child: Container(width: 62, height: 13,
                decoration: BoxDecoration(color: const Color(0xFF17231F),
                  borderRadius: BorderRadius.circular(12)))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: html
                    ? (widget.useNativePreview
                        ? LiveWebPreview(source: controller.text)
                        : LiveHtmlPreview(source: controller.text))
                    : _codePreview(),
              ),
            ),

            Container(height: 5, width: 76, margin: const EdgeInsets.only(bottom: 7),
              decoration: BoxDecoration(color: const Color(0xFF263A32),
                borderRadius: BorderRadius.circular(8))),
          ]),
        ),
      ),
    );
  }

  Widget _codePreview() {
    final isPython = selectedLanguage == 'Python';
    final heading = isPython ? 'مخرجات البرنامج' : 'معاينة الكود';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCEAE2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading, style: const TextStyle(
            color: Color(0xFF173B30), fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SelectableText(
            controller.text,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontFamily: 'monospace', fontSize: 11,
              color: Color(0xFF52645C), height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            isPython
              ? 'هذه معاينة للكود المكتوب. محرك تنفيذ Python التفاعلي قيد التطوير.'
              : 'تظهر تغييرات الكود هنا مباشرة. تشغيل Dart وFlutter فعلياً يحتاج محرك بناء مخصص.',
            style: const TextStyle(fontSize: 11, color: Color(0xFF687A72)),
          ),
        ],
      ),
    );
  }

  Widget _editor() {
    final count = '\n'.allMatches(controller.text).length + 1;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101B18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF29473D)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF1B2B25),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 9, color: Color(0xFFFF6B6B)),
                const SizedBox(width: 5),
                const Icon(Icons.circle, size: 9, color: Color(0xFFFFD166)),
                const SizedBox(width: 5),
                const Icon(Icons.circle, size: 9, color: Color(0xFF55C98A)),
                const Spacer(),
                Text(
                  '$selectedLanguage  •  main',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Color(0xFFC3D7CE), fontSize: 11),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 300,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  padding: const EdgeInsets.only(top: 12),
                  color: const Color(0xFF15231E),
                  child: Column(
                    children: List.generate(
                      count,
                      (i) => SizedBox(
                        height: 22,
                        child: Text(
                          '${i + 1}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Color(0xFF6E8A7D),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: null,
                    maxLines: null,
                    expands: true,
                    keyboardType: TextInputType.multiline,
                    textAlign: TextAlign.left,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.7,
                      color: Color(0xFFE0F2E9),
                    ),
                    cursorColor: const Color(0xFF66D6A7),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                      border: InputBorder.none,
                      hintText: 'Write your code here...',
                      hintStyle: TextStyle(color: Color(0xFF71877D)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.removeListener(_refresh);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(child: LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 760;
      final editor = Column(crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _editor(),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton.icon(onPressed: saveDraft,
              icon: const Icon(Icons.save_outlined), label: const Text('حفظ المشروع')),
            OutlinedButton.icon(onPressed: () async {
              await Clipboard.setData(ClipboardData(text: controller.text));
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ الكود.')));
            }, icon: const Icon(Icons.copy), label: const Text('نسخ الكود')),
            OutlinedButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(
                'التشغيل الفعلي للغات قيد التجهيز؛ المعاينة المباشرة تعرض HTML المدعوم أثناء الكتابة. تشغيل Python وDart وFlutter الفعلي قيد التطوير.'))),
              icon: const Icon(Icons.play_arrow), label: const Text('تشغيل')),
          ]),
        ]);
      final preview = Column(children: [
        Row(children: [
          const Expanded(child: Text('معاينة الهاتف',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, icon: Icon(Icons.phone_android, size: 16)),
              ButtonSegment(value: 1, icon: Icon(Icons.tablet_android, size: 16)),
            ],
            selected: {device},
            onSelectionChanged: (v) => setState(() => device = v.first),
            showSelectedIcon: false),
        ]),
        const SizedBox(height: 12),
        _phone(),
        const SizedBox(height: 8),
        const Text('تُعرض عناصر HTML المدعومة وتتحدث فور كل تعديل',
          style: TextStyle(color: Color(0xFF087F5B), fontSize: 11)),
      ]);
      return ListView(padding: const EdgeInsets.all(16), children: [
        const Text('استوديو صناعة التطبيقات',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold,
            color: Color(0xFF173B30))),
        const SizedBox(height: 4),
        const Text('Code editor + live device preview',
          textDirection: TextDirection.ltr,
          style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 12),
        const BilingualPair(value: BilingualText(
          'Write code and see supported previews update as you type.',
          'اكتب الكود وشاهد المعاينة المدعومة تتحدث أثناء الكتابة.')),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(label: const Text('HTML'), selected: selectedLanguage == 'HTML',
            onSelected: (_) => useTemplate('HTML',
              '<h1>My first app</h1>\n<p>I am learning to build apps.</p>\n<button>Start</button>')),
          ChoiceChip(label: const Text('Python'), selected: selectedLanguage == 'Python',
            onSelected: (_) => useTemplate('Python',
              'name = "Learner"\nprint("Hello, " + name)')),
          ChoiceChip(label: const Text('Dart'), selected: selectedLanguage == 'Dart',
            onSelected: (_) => useTemplate('Dart',
              'void main() {\n  print("Hello, world!");\n}')),
          ChoiceChip(label: const Text('Flutter'), selected: selectedLanguage == 'Flutter',
            onSelected: (_) => useTemplate('Flutter',
              'MaterialApp(\n  home: Scaffold(\n    body: Center(\n      child: Text("Hello app!"),\n    ),\n  ),\n)')),
        ]),
        const SizedBox(height: 12),
        if (wide) Row(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: editor),
            const SizedBox(width: 18),
            Expanded(flex: 5, child: preview),
          ])
        else ...[editor, const SizedBox(height: 22), preview],
        const SizedBox(height: 18),
        const Card(child: Padding(padding: EdgeInsets.all(14),
          child: BilingualPair(value: BilingualText(
            'The live preview currently renders a safe HTML subset. Running Python, Dart, and Flutter, diagnostics, project packaging, and APK builds need dedicated execution and build services.',
            'المعاينة المباشرة الحالية تدعم جزءاً آمناً من HTML. تشغيل Python وDart وFlutter وتشخيص الأخطاء وتجميع المشاريع وبناء APK تحتاج بيئات تشغيل وبناء مخصصة ضمن مراحل التطوير.')))),
      ]);
    }));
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
          const Text('إنجازاتي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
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
                  Text(completed.length.toString() + ' من ' + totalLessons.toString() + ' درس مكتمل', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  const SizedBox(height: 4),
                  const Text('يُحفظ تقدمك على هذا الجهاز تلقائياً.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('تقدم كل مسار', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 10),
          ...academyCourses.map((course) {
            final count = course.lessons.where((lesson) => completed.contains(lesson.id)).length;
            final courseRatio = course.lessons.isEmpty ? 0.0 : count / course.lessons.length;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(course.titleAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: courseRatio, minHeight: 7)),
                    const SizedBox(height: 5),
                    Text(count.toString() + ' من ' + course.lessons.length.toString() + ' دروس', style: const TextStyle(color: Colors.grey, fontSize: 12)),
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

class GlossaryScreen extends StatelessWidget {
  const GlossaryScreen({super.key});

  static const List<BilingualText> terms = [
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

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('قاموس المصطلحات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF173B30))),
          const SizedBox(height: 4),
          const Text('English programming terms • Arabic meanings', textDirection: TextDirection.ltr, style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 6),
          const Text('كل مصطلح إنجليزي وتحته معناه باللغة العربية.', style: TextStyle(color: Color(0xFF52645C))),
          const SizedBox(height: 14),
          ...terms.map((term) => Card(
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
              SnackBar(content: Text('تم الضغط على: $value'))),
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
