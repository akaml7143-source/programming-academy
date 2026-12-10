# Coding Studio and Ten-Tool Status | حالة استوديو البرمجة والأدوات العشر

This document distinguishes implemented behavior from limited or unavailable capabilities.

## Implemented

- The main lab tab opens the multi-file Project Workspace.
- Editor: syntax highlighting, line numbers, folding gutter, language-aware completion words, find/replace, indentation increase/decrease, line duplication, trailing-space cleanup, copy, and local autosave.
- Projects: multiple HTML, CSS, JavaScript, Dart, and Python files; create, add, delete, switch, reopen, and export JSON.
- Guided lessons reveal code chunks one step at a time, retain the completed code above, and show a progressive preview. HTML/CSS/JavaScript lessons use the in-app WebView; non-web lessons show clearly labelled reference output, while Flutter lessons show an illustrative mock screen.\n- Web preview: Android WebView with a restrictive Content Security Policy blocking network connections, frames, and form submission. It is a preview surface only; it does not build APK files.
- Python: embedded educational runtime with an AST allow-listed interpreter supporting a limited subset, interactive input(), print(), basic values, arithmetic, conditions, bounded loops, simple functions, and dictionary get().
- Dart: D4rt interpreter with time/step limits and no user filesystem imports.
- Challenges: 12 offline questions with explanations, progress, and saved best score.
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
8. Tests and challenges — 12-question offline Challenge Centre.
9. Notes — locally saved.
10. Offline learning — bundled lessons and local progress.

## Safety and validation

User code has no arbitrary system shell, user file, or network access. Time, step, source-size, and output limits apply to the restricted teaching interpreters. Never label text rendering as code execution, the experimental Flutter view as a full simulator, or the Academy APK as a learner-project APK.

Build #77 passed the previous foundation. The expanded 64-lesson curriculum, progressive code walkthrough, searchable 31-diagram library, and glossary search are being validated together in the current finalization batch. Physical Android device installation and interaction remain unverified.
