import 'package:material_ui/material_ui.dart' as flutter;
import 'package:flutter/foundation.dart';

/// Persisted language preference for the Academy interface.
final ValueNotifier<bool> academyEnglish = ValueNotifier<bool>(false);

String academyText(String arabic, String english) =>
    academyEnglish.value ? english : arabic;

String academyUi(String arabic) =>
    academyEnglish.value ? (_academyEnglishUi[arabic] ?? arabic) : arabic;

class AcademyUiText extends flutter.StatelessWidget {
  const AcademyUiText(this.arabic, {
    super.key, this.english, this.style, this.textAlign, this.textDirection,
    this.maxLines, this.overflow, this.softWrap, this.semanticsLabel,
  });
  final String arabic;
  final String? english;
  final flutter.TextStyle? style;
  final flutter.TextAlign? textAlign;
  final flutter.TextDirection? textDirection;
  final int? maxLines;
  final flutter.TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;
  @override
  flutter.Widget build(flutter.BuildContext context) =>
      flutter.ValueListenableBuilder<bool>(
        valueListenable: academyEnglish,
        builder: (context, isEnglish, _) => flutter.Text(
          isEnglish ? english ?? _academyEnglishUi[arabic] ?? arabic : arabic,
          style: style, textAlign: textAlign,
          textDirection: textDirection ??
              (isEnglish ? flutter.TextDirection.ltr : flutter.TextDirection.rtl),
          maxLines: maxLines, overflow: overflow, softWrap: softWrap,
          semanticsLabel: semanticsLabel,
        ),
      );
}
const Map<String, String> _academyEnglishUi = {
  "مركز التحديات والاختبارات | Challenge Center": "Challenges and quizzes",
  "أكملت التحدي! | Challenge completed": "Challenge completed",
  "إعادة التحدي": "Restart challenge",
  "السؤال التالي": "Next question",
  "عرض النتيجة": "Show results",
  "مشروع جديد": "New project",
  "إنشاء مشروع جديد": "Create new project",
  "حفظ المشروع": "Save project",
  "اسم الملف ومساره": "File name and path",
  "مثال: scripts/app.js": "Example: scripts/app.js",
  "مكتبة مشاريعي": "My projects",
  "إضافة ملف": "Add file",
  "ملف": "file",
  "إضافة": "Add",
  "تطبيقي الأول": "My first app",
  "مرحباً بك": "Welcome",
  "استبدال الكل": "Replace all",
  "أضف class AcademyPreview extends StatelessWidget حتى تعرض واجهتك هنا.": "Add class AcademyPreview extends StatelessWidget to display your interface here.",
  "مكتبة المشاريع": "Project library",
  "تصدير": "Export",
  "قالب Flutter": "Flutter template",
  "حذف الملف": "Delete file",
  "المعاينة فقط": "Preview only",
  "ويب": "Web",
  "هذه الشاشة لعرض وتجربة الكود فقط، ولا تنشئ ملفات APK.": "This screen is for viewing and trying code only. It does not create APK files.",
  "المكتبة الصورية": "Visual learning library",
  "افهم البرمجة بعينك": "Understand programming visually",
  "مخططات ورسومات مبسطة تشرح المفاهيم قبل أن تكتب الكود بنفسك.": "Simple diagrams explain concepts before you write the code yourself.",
  "ابحث في المكتبة | Search the library": "Search the library",
  "اختر المجال": "Choose a topic",
  "شاهد الشرح": "View explanation",
  "الرسم التوضيحي": "Diagram",
  "الفكرة ببساطة": "The idea, simply explained",
  "مثال برمجي": "Code example",
  "نعم": "Yes",
  "لا": "No",
  "ناجح": "Passed",
  "حاول ثانية": "Try again",
  "تتكرر التعليمات ثم تنتهي": "The instructions repeat and then stop.",
  "رحلتك من الفكرة إلى التطبيق": "From idea to app",
  "الكل": "All",
  "مسارات الأكاديمية": "Academy learning paths",
  "مسح المخرجات": "Clear output",
  "النص المطلوب البحث عنه": "Text to find",
  "استبدال بـ": "Replace with",
  "عشر أدوات تعليمية وعملية مترابطة؛ حالة كل ميزة موضحة داخلها.": "Ten connected learning and development tools, with each tool clearly describing its capabilities.",
  "مدرس الأخطاء البرمجية": "Code error tutor",
  "الصق الكود هنا، وسأبحث عن بعض الأخطاء الشائعة.": "Paste your code here to check for common issues.",
  "ملاحظة جديدة": "New note",
  "تعديل الملاحظة": "Edit note",
  "حفظ التعديل": "Save changes",
  "إلغاء": "Cancel",
  "حفظ": "Save",
  "إغلاق": "Close",
  "افحص الكود": "Check code",
  "حسناً": "OK",
  "مختبرك البرمجي": "Your coding lab",
  "المحرر ومعاينة HTML موجودان في تبويب المختبر. احفظ ملاحظاتك ومشاريعك هنا.": "The editor and HTML preview are in the Lab tab. Save your notes and projects here.",
  "مشغّل Dart محدود الصلاحيات": "Restricted Dart runner",
  "يشغّل main() ويعرض print() والقيمة الراجعة، مع حد للوقت والخطوات ومن دون صلاحيات ملفات أو شبكة أو عمليات نظام.": "Runs main() and displays print() output and the return value, with time and step limits and no file, network, or system access.",
  "تشغيل Dart": "Run Dart",
  "مشغّل Python التعليمي": "Educational Python runner",
  "يدعم المتغيرات والحسابات والشروط والحلقات والدوال وinput() وprint(). لا يسمح باستيراد المكتبات أو الوصول للملفات والشبكة.": "Supports variables, calculations, conditions, loops, functions, input(), and print(). Imports, file access, and network access are blocked.",
  "تشغيل": "Run",
  "إيقاف": "Stop",
  "أدخل قيمة:": "Enter a value:",
  "اكتب الإدخال هنا": "Type input here",
  "ستظهر مخرجات البرنامج هنا.": "Program output will appear here.",
  "من البداية": "Start over",
  "السابق": "Previous",
  "الخطوة التالية": "Next step",
  "اكتمل الكود": "Code complete",
  "ماذا يخزن المتغير؟": "What does a variable store?",
  "ما وظيفة الشرط؟": "What is the purpose of a condition?",
};
