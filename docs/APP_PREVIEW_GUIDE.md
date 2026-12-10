# App preview guide | دليل معاينة التطبيق

The workspace has three different preview routes. Choose the route that matches what the source code actually represents.

## 1. Real web rendering | معاينة الويب الحقيقية

Edit `index.html`, `style.css`, and `app.js` / `app.mjs`. The workspace combines those project files and renders the result inside the virtual phone with the embedded WebView.

This is the real HTML/CSS/JavaScript rendering path. It is not a screenshot of the source code.

## 2. Flutter widget rendering | معاينة Flutter

For a Dart file, the workspace detects a supported Flutter widget when it finds a class derived from `StatelessWidget` or `StatefulWidget`, a `Widget build(BuildContext context)` method, and supported app UI elements such as `Scaffold` or `MaterialApp`.

The preview uses a restricted evaluator. It is not the full Dart SDK, the Flutter build system, or a complete Android/iOS emulator. Some packages, plugins, native APIs, generated code, and advanced widgets will not run in this preview.

A console-style Dart program can instead be run with the restricted Dart runner and its output appears in the run panel.

## 3. Python UI toolkit | أدوات واجهة Python

The restricted Python teaching runner includes a small set of safe UI-description functions. Use these functions to describe a screen; `ui_app` sends the generated layout to the virtual phone.

```python
screen = ui_app(
    "Kivo",
    ui_column(
        ui_text("Welcome to Kivo", size=26, bold=True),
        ui_text("Sign in to continue"),
        ui_input("Email address", "name@example.com"),
        ui_input("Password", "Enter your password"),
        ui_button("Create Account"),
        ui_button("Log In", variant="outlined"),
    ),
    direction="ltr",
)
```

Available functions:

- `ui_app(title, body, background="#F5F7F6", direction="rtl")`
- `ui_text(text, size=16, color="#26352E", bold=False, align="center")`
- `ui_button(text, variant="primary", color="#087F5B")`
- `ui_input(label, placeholder="")`
- `ui_column(*children, spacing=12)`
- `ui_row(*children, spacing=8)`
- `ui_card(*children, background="#FFFFFF", padding=14, radius=16)`
- `ui_spacer(height=16)`

Python remains an educational, restricted interpreter. Imports, filesystem access, network access, and arbitrary Python GUI frameworks are not enabled. The current preview buttons are mock interactions displayed in the phone; they do not invoke arbitrary callbacks from the learner's Python code.

## 4. Any-language UI manifest | مخطط واجهة موحد لأي لغة

For a project written in a language that has no compiler/runtime bundled in the app, add or edit a file named `app.preview.json`. The manifest is independent of the source language and describes the UI that the phone renderer should draw.

Example:

```json
{
  "title": "My App",
  "direction": "ltr",
  "background": "#F4F6F3",
  "body": {
    "type": "column",
    "spacing": 12,
    "children": [
      {
        "type": "text",
        "text": "Welcome",
        "size": 26,
        "bold": true
      },
      {
        "type": "input",
        "label": "Email",
        "placeholder": "name@example.com"
      },
      {
        "type": "button",
        "text": "Continue",
        "variant": "primary",
        "action": "Continue"
      },
      {
        "type": "button",
        "text": "Cancel",
        "variant": "outlined"
      }
    ]
  }
}
```

Supported manifest node types:

- `text`: `text`, `size`, `color`, `bold`, `align`
- `button`: `text`, `variant`, `color`, `textColor`, `action`
- `input`: `label`, `placeholder`
- `column` / `row`: `children`, `spacing`
- `card` / `container`: `children`, `background`, `padding`, `radius`
- `spacer`: `height`
- `divider`
- `icon`: `name`, `size`, `color`

The renderer limits manifest size, nesting depth, number of nodes, text length, and layout values. Unsupported nodes are shown as preview errors rather than being silently ignored.

Important: `app.preview.json` renders a visual UI specification. It does not compile, interpret, or execute Java, Kotlin, C, C++, C#, PHP, Ruby, Go, Rust, Swift, SQL, shell, or another source language. To execute those languages, a separate compatible runtime/compiler and security boundary must be packaged and tested.

## What each route means | معنى كل مسار

| Source | What appears in the phone |
|---|---|
| HTML/CSS/JavaScript | Actual rendered web UI |
| Supported Flutter/Dart widget | Restricted Flutter widget rendering |
| Python using `ui_*` functions | UI tree emitted by the Python runner |
| Python/Dart console program | Run controls and terminal output |
| Other source files | Source view, or a separate `app.preview.json` UI manifest |

The workspace remains preview-only. It does not build APKs from learner projects. GitHub Actions builds the Academy application itself.

## 5. Offline SQL runner | مشغّل SQL دون إنترنت

Open a .sql file and run it in the workspace. The app uses an embedded SQLite database in memory; statements in one run share that temporary database. The database is closed after the run, so it starts clean the next time. No SQL source is sent to a server.

افتح ملفاً بامتداد .sql وشغّل أوامره من مساحة العمل. يستخدم التطبيق قاعدة SQLite مضمّنة في الذاكرة؛ تتشارك الأوامر داخل التشغيل الواحد القاعدة المؤقتة نفسها، ثم تُغلق بعد اكتمال التشغيل لتبدأ نظيفة في المرة التالية. لا يُرسل كود SQL إلى أي خادم.

The runner limits source size, statement count, result rows, and output size. External database attachment, extension loading, file-backed databases, recursive CTEs, and selected high-risk SQLite operations are blocked.

يحدّ المشغّل حجم الكود وعدد الأوامر والصفوف والمخرجات. تُمنع أوامر ربط قواعد خارجية وتحميل الإضافات والوصول إلى قواعد ملفات خارجية وبعض العمليات التي قد تؤثر في استقرار التشغيل.

## C and C++ offline status | حالة C وC++ دون إنترنت

C and C++ files remain editable and can use app.preview.json to render a separate UI design in the virtual phone. This is a visual preview contract only; this release does not bundle a native C/C++ compiler, so those source files are not executed locally.

تبقى ملفات C وC++ قابلة للتحرير، ويمكنها استخدام app.preview.json لعرض تصميم واجهة مستقل داخل الهاتف الافتراضي. هذا عقد للمعاينة البصرية فقط؛ لا تتضمن هذه النسخة مترجماً محلياً مضمّناً للغتي C وC++، لذلك لا يتم تنفيذ كود المصدر الخاص بهما على الجهاز.
