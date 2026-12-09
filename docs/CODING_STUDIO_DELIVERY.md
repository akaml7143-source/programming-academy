# Coding Studio and Ten-Tool Delivery Plan | خطة استوديو البرمجة والأدوات العشر

This document tracks implementation truthfully. A visible interface is not proof that a backend capability is complete.

## User-approved target

Build all ten capabilities as one coordinated product plan, plus a responsive coding workspace with a phone/tablet preview beside the editor.

## Current verified first increment

- Responsive code workspace layout: implemented in the Flutter app.
- Editable multiline code area with line-number gutter: implemented (basic editor; syntax coloring and completion are not yet implemented).
- HTML starter template and live preview: implemented for a deliberately small safe subset (h1, p, button text).
- Python, Dart, and Flutter starter templates: available in the editor.
- Local draft persistence and copy: retained.
- Device preview size switch: implemented as a layout preview.
- Actual execution for Python/Dart/Flutter: not implemented.
- Full HTML/CSS/JavaScript browser engine: not implemented.
- APK generation from user-created projects: not implemented by this increment.

## Ten capabilities and honest status

1. Professional editor — foundation started; syntax highlighting, autocomplete, formatting, find/replace and robust line gutter remain.
2. Safe code runner — planned; requires isolated execution, resource limits and output capture.
3. Error tutor — planned; needs compiler/runtime diagnostics and Arabic explanations.
4. App workshop — planned; needs project creation, file tree and guided milestones.
5. Live preview — HTML starter preview implemented; full browser and Flutter device previews remain.
6. APK builder — planned; requires project packaging and a secure build service.
7. Project library — planned; starter templates exist, persistent multi-project management remains.
8. Tests and challenges — existing lesson quizzes remain; coding challenges and automated evaluation planned.
9. Notes and bookmarks — planned.
10. Offline learning — existing lesson content and local progress are available; downloadable project/docs/offline asset management planned.

## Delivery sequence

- Increment A: responsive editor, line gutter, starter templates, local save/copy, HTML preview (this branch).
- Increment B: project/file management, notes, coding challenges, improved editor.
- Increment C: sandbox execution and error diagnostics.
- Increment D: full web preview and Flutter preview workflow.
- Increment E: remote Android APK build pipeline and artifact management.
- Increment F: offline packs, sync boundaries, final device testing.

## Safety and reliability boundaries

Never execute arbitrary user code in the app process or on an unrestricted server. Execution must be isolated with time, memory, filesystem and network limits. A preview placeholder must never be labeled as a running app. APK status is complete only after a real build artifact is produced and verified.

## Compatibility

The app is Flutter and targets Android in the current CI workflow. The coding workspace adapts to narrow phone layouts and wider tablet layouts; a tablet preview control is a visual size mode, not an actual iPad simulator.
