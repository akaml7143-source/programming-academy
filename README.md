# Programming Academy | أكاديمية البرمجة

An Arabic-first bilingual learning application for studying programming from beginner level toward professional software development.

تطبيق تعليمي عربي يبدأ بالمتعلم من الصفر، ويعرض كل مصطلح أو شرح إنجليزي ثم يضع معناه العربي تحته مباشرة.

## What is included in this foundation | محتويات التأسيس الحالي

- Flutter application with an emerald Material 3 interface.
- Responsive layouts designed for phones and tablets.
- Eight learning paths: foundations, Python, Dart, Flutter, web, databases/backend, AI, and software engineering.
- 64 bilingual lessons across eight learning paths, with examples, expected output, exercises, and quizzes.
- Local lesson progress saved on the device.
- Searchable bilingual glossary with 68 English/Arabic terms.
- Guided lesson code walkthroughs with previous/next/restart controls and progressive preview.
- Multi-file workspace with syntax highlighting, line numbers, autocomplete, find/replace, indentation tools, and local project storage.
- Phone-framed live HTML/CSS/JavaScript/ES-module rendering; HTML, CSS, and JS edits are composed into one rendered page.
- Automatic Flutter widget preview for supported `StatelessWidget`/`StatefulWidget` examples through a restricted evaluator; this is not a full iOS/Android emulator.
- A language-neutral `app.preview.json` UI contract that renders interactive mobile mockups independently of the implementation language.
- A small safe Python UI toolkit (`ui_app`, `ui_column`, `ui_text`, `ui_button`, `ui_input`, `ui_card`) that sends a real preview tree to the phone.
- Restricted educational Python and Dart console runners; console-only code shows a terminal, while unsupported source languages are explicitly marked as not executable in this build.
- Searchable offline visual library with 59 locally rendered diagrams across algorithms, Python, Dart, Flutter, web, databases, AI, security, and engineering.
- An eight-step visual roadmap from an app idea to an Android APK.
- GitHub Actions workflow for Android APK checks and build.

- تطبيق Flutter بواجهة زمردية.
- واجهات متجاوبة للموبايل والآيباد.
- ثمانية مسارات من الأساسيات إلى هندسة البرمجيات.
- دروس تأسيسية مع شرح ثنائي اللغة وأمثلة وتمارين واختبارات.
- حفظ التقدم محلياً على الجهاز.
- قاموس مصطلحات إنجليزي وعربي.
- مختبر كتابة أكواد متعدد الملفات مع معاينة HTML/CSS/JavaScript فعلية داخل إطار هاتف.
- اكتشاف تلقائي لمكوّنات واجهة Flutter المدعومة في ملفات Dart وعرضها داخل الهاتف باستخدام محرك محدود، وليس محاكياً كاملاً.
- مخطط واجهة موحد باسم app.preview.json يمكن استخدامه مع أي لغة لرسم واجهة تطبيق تفاعلية داخل الهاتف، دون الادعاء بأنه يشغّل لغة المصدر.
- أدوات واجهة آمنة في Python ترسل عناصر الواجهة إلى الهاتف بعد تشغيل الكود.
- تشغيل تعليمي محدود لـ Python وDart؛ البرامج النصية تعرض المخرجات، واللغات التي لا تملك محركاً لا يُدّعى تشغيلها.
- مسار GitHub Actions لفحص وبناء APK.

## Complete curriculum | المنهج الكامل

The planned beginner-to-professional sequence is documented in [docs/COMPLETE_CURRICULUM.md](docs/COMPLETE_CURRICULUM.md). It distinguishes what exists in the app now from what remains planned.

خارطة المنهج من الصفر إلى الاحتراف موجودة في [docs/COMPLETE_CURRICULUM.md](docs/COMPLETE_CURRICULUM.md)، مع توضيح المنفذ حالياً وما زال ضمن الخطة.

## Bilingual rule | قاعدة اللغتين

Every English learning sentence is followed immediately by its Arabic meaning.

تأتي كل جملة تعليمية باللغة الإنجليزية ويتبعها معناها العربي مباشرة.

Source code must remain valid. The Arabic explanation is displayed below each related code line instead of being inserted into executable code.

يجب أن يبقى الكود البرمجي صحيحاً؛ لذلك يظهر الشرح العربي تحت السطر المرتبط به، ولا نضع ترجمة تكسر صياغة الكود.

## Run locally | التشغيل محلياً

```bash
flutter pub get
flutter run
```

## Android build | بناء Android

```bash
flutter build apk --release
```

The GitHub Actions workflow generates the Android platform scaffold in its build environment, runs analysis and tests, then uploads the release APK as an artifact.

ينشئ مسار GitHub Actions ملفات منصة Android داخل بيئة البناء، ويشغّل الفحص والاختبارات، ثم يرفع ملف APK الناتج كأثر قابل للتنزيل.

## Scope note | ملاحظة حول نطاق الإصدار

The current branch contains eight learning paths, 64 bilingual lessons, 59 offline diagrams, 68 searchable bilingual terms, and guided step-by-step code previews; the complete professional curriculum remains a staged expansion, not a finished catalogue. HTML/CSS/JavaScript are rendered in an embedded WebView. Supported Flutter widget classes in Dart are detected and previewed through a restricted evaluator, not a full device emulator. Python and Dart keep their existing offline educational runners and Python UI toolkit. A separate full-runtime runner sends the selected source file and supporting project files to a configurable Judge0-compatible server over HTTPS. It discovers active language IDs from the server and maps common source extensions to real compiler/runtime entries including Python, Dart, JavaScript/Node, TypeScript, C/C++, Java, Kotlin, C#, Go, Rust, PHP, Ruby, Swift, R, SQL, Bash, Lua, Scala, Haskell, Fortran, D, Elixir, Erlang, Clojure, F#, Groovy, OCaml, Pascal, Perl, Prolog, Assembly, Basic, COBOL, Visual Basic and other languages when available on that server. It passes stdin, captures compiler output/stdout/stderr and requests CPU, memory, wall-time, and no-network limits. This online route requires connectivity and a reachable Judge0-compatible host; the default host may enforce its own quota or access policy, and users can configure a private HTTPS instance plus an optional auth token. Source code and sidecar files are sent to that host, so learners should not submit secrets. The server's installed language catalog determines what can run; this is not literally every programming language. Flutter UI projects still require a real Flutter SDK build/emulator service and are not compiled by the plain Dart console runner. The preview workspace does not create APKs. The GitHub workflow builds the Academy app itself; packaging learner-created projects, cloud synchronization, automated iOS builds, and real-device validation remain future work.

يحتوي فرع العمل الحالي على ثمانية مسارات و64 درساً ثنائي اللغة و59 مخططاً محلياً و68 مصطلحاً قابلاً للبحث، لكن المنهج الاحترافي الكامل ما زال يتوسع على مراحل. يعرض HTML/CSS/JavaScript داخل WebView، ويكتشف واجهات Flutter المدعومة في Dart ويعرضها بمحرك محدود وليس محاكياً كاملاً للجهاز. مشغّلا Python وDart محدودان للأغراض التعليمية، ويمكن لـ Python إنشاء واجهات عبر أدوات أكاديمية آمنة. كما يمكن لأي لغة استخدام app.preview.json لرسم واجهة موحدة؛ وهذا عرض لمخطط الواجهة وليس تشغيلاً أو ترجمة للغة المصدر. لا توجد حالياً toolchains كاملة لـ Java وKotlin وC/C++ وC# وPHP وRuby وGo وRust وSwift وSQL وShell داخل التطبيق. مساحة المعاينة لا تنتج APK. مسار GitHub يبني تطبيق الأكاديمية نفسه؛ أما تحويل مشاريع المتعلم إلى APK، والمزامنة السحابية، وبناء iOS الآلي، والاختبار على الأجهزة الفعلية فما زالت أعمالاً لاحقة.
