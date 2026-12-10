# Coding Studio and Ten-Tool Status | حالة استوديو البرمجة والأدوات العشر

This document distinguishes implemented behavior from limited or unavailable capabilities.

## Implemented

- The main lab tab opens the multi-file Project Workspace.
- Editor: syntax highlighting, line numbers, folding gutter, language-aware completion words, find/replace, indentation increase/decrease, line duplication, trailing-space cleanup, copy, and local autosave.
- Projects: multiple HTML, CSS, JavaScript, Dart, and Python files; create, add, delete, switch, reopen, and export JSON.
- Guided lessons reveal code chunks one step at a time, retain the completed code above, and show a progressive preview. HTML/CSS/JavaScript lessons use the in-app WebView; non-web lessons show clearly labelled reference output, while Flutter lessons show an illustrative mock screen.\n- Web preview: Android WebView with a restrictive Content Security Policy blocking network connections, frames, and form submission. It is a preview surface only; it does not build APK files.
- Python: embedded educational runtime with an AST allow-listed interpreter supporting a limited subset, interactive input(), print(), basic values, arithmetic, conditions, bounded loops, simple functions, and dictionary get(). An active run is cancelled when the learner leaves the workspace.
- Dart: D4rt interpreter with time/step limits and no user filesystem imports.
- Challenges: 30 offline questions with explanations, progress, and saved best score. The tools screen reports the same count.
- Local lesson progress, drafts, projects, and notes.
- 64 bilingual lessons across eight paths after the current expansion batch.

## Limitations

1. Python is a restricted educational subset, not unrestricted CPython. Modules, filesystem, network, and many language features are unavailable by design.
2. Dart is an interpreter, not the complete Dart SDK or Flutter toolchain. Package imports and external project files are blocked.
3. Flutter preview is experimental and interpreter-backed for a limited subset; it is not a full Android/iOS emulator and will not run every Flutter app.
4. Web preview is a real in-app WebView, with deliberately constrained browser capabilities.
5. The APK workflow builds this Academy app only. It does not package learner-created projects.
6. Error tutor uses heuristic beginner checks; it is not connected to full compiler diagnostics.
7. Notes and projects are local; cloud sync and managed offline course packs are not implemented.
8. The complete professional curriculum is still expanding; the roadmap contains future topics and capstone work not yet in the app.

## Ten tools

1. Professional editor — Project Workspace.
2. Restricted code runner — Project Workspace.
3. Arabic error tutor — heuristic diagnostics.
4. App workshop — multi-file Project Workspace.
5. Live preview — WebView for web projects and experimental Flutter preview.
6. APK build — GitHub Actions builds the Academy app only.
7. Project library — local multi-project library.
8. Tests and challenges — 30-question offline Challenge Centre.
9. Notes — locally saved.
10. Offline learning — bundled lessons and local progress.

## Safety and validation

User code has no arbitrary system shell, user file, or network access. Time, step, source-size, and output limits apply to the restricted teaching interpreters. Never label text rendering as code execution, the experimental Flutter view as a full simulator, or the Academy APK as a learner-project APK.

Build #116 passed: the restricted Python interpreter tests, Flutter analysis, Flutter tests, Android release APK packaging, and artifact upload all completed successfully. Physical Android device installation and interaction remain unverified.


## Precise runtime and preview support matrix — current release candidate

| Language or format | Current behavior | What it does not mean |
|---|---|---|
| HTML | Rendered in the local Android WebView or safe preview. | Not a native app build. |
| CSS | Applied to the HTML preview when included in the project. | Not an independent executable program. |
| JavaScript | Runs inside the constrained WebView page. | Not Node.js, npm, or unrestricted browser/network access. |
| Python | Bundled SeriousPython bridge to the project's AST allow-list teaching interpreter. | Not full CPython; not every standard-library module or package. |
| Dart | D4rt interpreter with time/step limits and restricted imports. | Not the complete Dart SDK, package ecosystem, analyzer, or compiler. |
| Flutter | Experimental flutter_eval preview for a limited subset/template. | Not a complete Flutter compiler, Android/iOS emulator, or guarantee that arbitrary Flutter projects run. |
| Java, Kotlin, C/C++, C#, PHP, Ruby, Go, Rust, Swift, SQL, JSON, XML, YAML, Markdown, shell, and other added file types | Can be stored/edited as project files where supported by the editor. | File extension support does not install a parser, compiler, interpreter, database server, or runtime. |

Preview-only means exactly that: preview surfaces do not package APKs for learner projects. The Actions workflow packages this Academy app only.

## Device validation

GitHub Actions can verify source analysis, automated tests, and APK packaging. It cannot prove that this APK installs and behaves correctly on a physical phone, nor can it establish airplane-mode behavior on that phone. Those two checks remain **not verified** until the release candidate is installed and exercised on a real Android device with connectivity disabled. Do not report them as passed based on CI alone.

## Data preservation

The existing local preference keys and project data schema are retained: `completed_lessons`, `academy_workspace_projects`, and `academy_toolbox_notes`. Language selection uses `academy_language_english`; switching the interface language must not clear course progress, projects, or notes.



## Release-candidate verification — build #116

- Build #116 completed successfully for commit `a36c6906b5410da8c4051e00f8711d5abbcf7538`.
- Python teaching-interpreter tests, Flutter analysis, Flutter tests, Android release APK packaging, and artifact upload passed in GitHub Actions.
- The workflow artifact is `programming-academy-android`; this is the Academy app APK, not a learner-project APK.
- The current UI pass extends Arabic/English coverage across the developer toolbox, editor controls, interpreter diagnostics, preview messages, lesson/progress views, and the visual library. Python and Dart runtime error messages are translated in the selected interface language. User-authored code, filenames, notes, and saved project names remain unchanged when the interface language changes.
- Build #116 does not prove installation or behavior on a physical Android device, and does not prove airplane-mode behavior. Those remain unverified until device testing.
