# Offline learning and guided code preview | التعلم دون إنترنت ومعاينة الكود خطوة بخطوة

## Offline behavior | طريقة العمل دون إنترنت

- Lessons, bilingual explanations, code examples, exercises, quizzes, and curriculum data are bundled with the application.
- The visual library is drawn by Flutter widgets inside the app. It does not request remote images or external diagram files.
- The bilingual glossary is included locally and its search works on the device.
- Lesson progress, workspace projects, code drafts, and notes are stored locally on the device.
- The restricted Python teaching runtime is packaged during the Android build. The restricted Dart interpreter is bundled with the app.
- The WebView preview is intended for self-contained code. Its Content Security Policy blocks network connections and external frames; remote resources are not part of the offline learning promise.

الدروس والشروحات والأمثلة والتمارين والاختبارات والقاموس والمخططات مدمجة داخل التطبيق. تُحفظ مسودات الأكواد والمشاريع والملاحظات والتقدم على الجهاز. لا تحتاج هذه الميزات التعليمية الأساسية إلى اتصال بعد تثبيت التطبيق.

## Guided code preview | معاينة الكود خطوة بخطوة

Each lesson shows the first code step, then lets the learner reveal the next step, move backward, or restart. The code panel accumulates the revealed parts so the learner sees how the complete example is assembled.

يعرض كل درس أول خطوة من الكود، ثم يسمح للمتعلم بإظهار الخطوة التالية أو الرجوع أو البدء من جديد. تتجمع الخطوات المعروضة حتى يرى المتعلم كيف يتكون المثال كاملاً.

- HTML, CSS, and JavaScript lessons render inside the local WebView preview as the learner advances.
- Python and Dart lessons show a clearly labelled reference-output panel. Actual execution remains in the coding workspace, where the restricted teaching runtimes are available.
- Flutter lessons show an illustrative screen layout, not a claim that arbitrary Flutter source has been compiled or run.
- The guided preview never creates an APK. The separate GitHub Actions workflow builds the Academy application itself.

تعرض دروس HTML وCSS وJavaScript النتيجة داخل معاينة WebView محلية عند التقدم. وتعرض دروس Python وDart مخرجات مرجعية، بينما يجري التنفيذ الفعلي من المختبر. أما Flutter فيعرض نموذجاً بصرياً توضيحياً لا يدّعي تشغيل أي مشروع Flutter. ولا تنتج شاشة المعاينة ملف APK.

## Runtime boundaries | حدود التشغيل

Python is an allow-listed educational interpreter, not unrestricted CPython. Dart uses a restricted interpreter, not the full Dart SDK. The Flutter preview is experimental. These limits are deliberate and should remain visible in the interface.

يعمل Python ضمن مفسر تعليمي محدود، وليس CPython كاملاً. ويستخدم Dart مفسراً محدوداً وليس حزمة Dart الكاملة. كما أن معاينة Flutter تجريبية. يجب إظهار هذه الحدود بوضوح وعدم وصفها بغير حقيقتها.

## Verification status | حالة التحقق

CI analysis, tests, and APK packaging are required after the final batch. A successful CI run does not replace installing and testing the APK on an actual Android phone. Network independence of all bundled learning resources should also be checked by opening the installed app with connectivity disabled.


## Full language engines | محركات اللغات الكاملة

The workspace has a separate online execution route backed by a configurable Judge0-compatible service. It discovers the service's active language catalog, selects an installed runtime for supported source extensions, sends standard input, and displays compile output, standard output, and standard error. Supporting project files are sent as an archive alongside the selected entry file. Each remote job requests CPU, wall-time, memory, and no-network limits.

يتضمن المختبر مسار تشغيل منفصلاً عبر الإنترنت يعتمد على خادم متوافق مع Judge0. يكتشف قائمة اللغات المتاحة على الخادم، ويختار المحرك المثبت للامتدادات المدعومة، ويرسل stdin ويعرض أخطاء الترجمة ومخرجات البرنامج. تُرسل الملفات المساندة بجانب الملف المحدد، مع طلب حدود للمعالج والوقت والذاكرة ومنع وصول برنامج المتعلم إلى الشبكة.

- Default endpoint: `https://ce.judge0.com`; a different HTTPS-compatible endpoint and optional auth token can be saved in the editor settings.
- Online runtime is not offline; lessons, notes, local project storage, diagrams, and the WebView preview remain local.
- A remote runner is a real language compiler/runtime on the configured server, but its installed language versions and quota are controlled by that server.
- Flutter framework apps need an actual Flutter SDK build and device/emulator pipeline; the Dart console runtime does not compile Flutter UI.
- Code and supporting files are transmitted to the configured server. Never include passwords, API keys, or private personal data in practice projects.
- A successful Android APK build verifies the Academy app package only. It does not prove that every remote language server is reachable or that a real device has been tested.
