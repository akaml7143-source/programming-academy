# Programming Academy | أكاديمية البرمجة

An Arabic-first bilingual learning application for studying programming from beginner level toward professional software development.

تطبيق تعليمي عربي يبدأ بالمتعلم من الصفر، ويعرض كل مصطلح أو شرح إنجليزي ثم يضع معناه العربي تحته مباشرة.

## What is included in this foundation | محتويات التأسيس الحالي

- Flutter application with an emerald Material 3 interface.
- Responsive layouts designed for phones and tablets.
- Eight learning paths: foundations, Python, Dart, Flutter, web, databases/backend, AI, and software engineering.
- Starter lessons with bilingual explanations, code examples, expected output, exercises, and quizzes.
- Local lesson progress saved on the device.
- English-to-Arabic programming glossary.
- Code-writing workspace with copy support.
- Illustrated visual library with 10 diagrams covering programming basics, web, Flutter, app architecture, Git, and release workflow.
- Code practice workspace with Python, Dart, and HTML starter templates plus locally saved drafts.
- An eight-step visual roadmap from an app idea to an Android APK.
- The current code workspace does not execute programs yet; a secure execution environment is a separately planned feature.
- GitHub Actions workflow for Android APK checks and build.

- تطبيق Flutter بواجهة زمردية.
- واجهات متجاوبة للموبايل والآيباد.
- ثمانية مسارات من الأساسيات إلى هندسة البرمجيات.
- دروس تأسيسية مع شرح ثنائي اللغة وأمثلة وتمارين واختبارات.
- حفظ التقدم محلياً على الجهاز.
- قاموس مصطلحات إنجليزي وعربي.
- مختبر كتابة أكواد مع إمكانية النسخ.
- مسار GitHub Actions لفحص وبناء APK.

## Complete curriculum | المنهج الكامل

The planned beginner-to-professional sequence is documented in [docs/COMPLETE_CURRICULUM.md](docs/COMPLETE_CURRICULUM.md). It distinguishes what exists in the app now from what remains planned.

خارطة المنهج من الصفر إلى الاحتراف موجودة في [docs/COMPLETE_CURRICULUM.md](docs/COMPLETE_CURRICULUM.md)، مع توضيح المنفذ حالياً وما زال ضمن الخطة.

## Bilingual rule | قاعدة اللغتين

Every English learning sentence is followed immediately by its Arabic meaning.

تأتي كل جملة تعليمية باللغة الإنجليزية ويتبعها معناها باللغة العربية مباشرة.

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

This commit creates the app foundation and a reviewed starter lesson set. The eight learning paths and full curriculum roadmap are present, but the complete professional course library is not finished yet. More lesson batches, a real code execution engine, cloud synchronization, and iOS build automation remain future development tasks.

يؤسس هذا الإصدار التطبيق ويضيف مجموعة أولية من الدروس. المسارات الثمانية وخارطة المنهج موجودة، لكن مكتبة الدورات الاحترافية الكاملة لم تكتمل بعد. ما زالت هناك مهام لاحقة مثل إضافة دفعات دروس، ومحرك حقيقي لتشغيل الأكواد، والمزامنة السحابية، وأتمتة بناء iOS.
