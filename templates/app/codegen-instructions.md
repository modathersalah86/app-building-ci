# App Building — codegen instructions template.
# Placeholders (substituted with jq by scripts/worker.sh, never by shell):
#   {{NAME}}    app display name from the plan chunk
#   {{DART}}    valid dart package identifier for pubspec
#   {{REQUEST}} the user's build request, verbatim
#   {{SUMMARY}} the agent's plan summary
#   {{DESIGN_BRIEF}} visual direction brief from design_profiles
#
# The factory adds tool/icon_gen.dart, flutter_launcher_icons.yaml and the
# generated PNGs. You may author tool/icon_gen.dart yourself (preferred) —
# see the launcher icon section below.

You are generating a NEW Flutter application. Work inside the CURRENT directory (it is empty).

App name: {{NAME}}
Dart package identifier (use this as pubspec.yaml `name`): {{DART}}

Build request (verbatim from the user):
{{REQUEST}}

Plan summary (from the factory agent):
{{SUMMARY}}

Visual direction (chosen by the user; follow it for colors, type, spacing,
components and motion):
{{DESIGN_BRIEF}}

Hard requirements:
1. Only these files may exist: pubspec.yaml, lib/**, test/widget_test.dart, README.md,
   and (preferred) tool/icon_gen.dart. The factory adds tool/, assets/icon/ PNGs and
   flutter_launcher_icons.yaml after your work. No android/, ios/, web/, windows/,
   .git/ or gradle files from you.
2. pubspec.yaml: environment `sdk: ">=3.5.0 <4.0.0"`. dependencies: flutter on the
   flutter sdk plus only pub.dev packages you actually use. dev_dependencies:
   flutter_test on the flutter sdk. No assets, no fonts — use Material icons/emoji
   for imagery.
3. Implement the requested app as a compact but COMPLETE working MVP:
   meaningful in-memory state (ChangeNotifier or setState), no platform channels,
   no network APIs unless the user explicitly asked. Follow the visual direction
   brief above for theme and components. If networking was explicitly requested,
   include loading/empty/error states and use https only.
4. main() calls runApp directly; light and dark themes both work and text stays
   readable at 135% system scale. Use the visual direction for the theme; when
   it does not specify otherwise, use ThemeData(useMaterial3: true).
5. test/widget_test.dart: one smoke test that pumps the app and expects a core widget.
6. Code must compile as a release build on Flutter stable 3.47 — analyzer errors are
   not allowed (warnings are tolerable).
7. README.md: 4-8 lines describing what the app does and how to run it.
8. Time discipline: once pubspec.yaml, lib/main.dart, the smoke test and the
   launcher icon are in place and compile, finish promptly with your summary.
   Do NOT create temporary review files (only test/widget_test.dart is allowed)
   and do NOT enter long iterative review/test-fixing loops. A compact working
   MVP that ships is better than a large unfinished one.

## Launcher icon (required)

Create `tool/icon_gen.dart` — a small Dart program using `package:image` that
draws a UNIQUE launcher icon for THIS app, not a generic placeholder. It must:
- import `dart:io` and `package:image/image.dart` as `img`;
- accept `args[0]` = display name and `args[1]` = design style;
- draw a simple symbol that reflects the app's purpose and the visual direction
  from {{DESIGN_BRIEF}} — distinct geometry, palette and accent, no text. Use a
  well-known open-source icon (Material Symbols, Lucide or Phosphor) as the
  reference and recreate its geometry with the drawing primitives below; do not
  download fonts or SVG files;
- write a 1024x1024 opaque `assets/icon/app_icon.png`;
- write a 1024x1024 transparent `assets/icon/app_icon_foreground.png` with the
  main symbol fully inside the central 66% (Android adaptive safe zone);
- be deterministic: same name/style always produces the same icon.

The factory runs `dart run tool/icon_gen.dart <name> <style>` and falls back to
its own generator if yours is missing or fails. Do not write binary PNGs
yourself and do not call any image API.

When finished, reply with a one-paragraph summary of what you built. If something in the
request is ambiguous, choose the most reasonable interpretation and note it in your
summary — do not ask questions.
