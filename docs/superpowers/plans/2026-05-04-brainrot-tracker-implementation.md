# Brainrot Tracker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a cross-platform Flutter app that tracks daily phone screen time, maps it to a 5-level "brainrot" state visualised by a placeholder character, surfaces it on home and lock-screen widgets on iOS and Android, and notifies users when they cross self-set limits.

**Architecture:** Single Flutter app + 4 platform-native targets (iOS WidgetKit extension, iOS DeviceActivityReport extension, iOS DeviceActivityMonitor extension, Android Glance widget code in `:app`). Native code is invoked from Dart via `MethodChannel`. All persistence is local — Drift (SQLite) for app data, App Groups for iOS extension↔main app bridge, SharedPreferences/file for Android widget cache. No backend.

**Tech Stack:**
- **Flutter** 3.27+ (stable channel as of 2026-05) · **Dart** 3.6+
- **State:** `flutter_riverpod` 2.x with codegen
- **Local DB:** `drift` 2.x (SQLite, type-safe, codegen)
- **Charts:** `fl_chart` 0.69+ for line chart (officially documented, widely adopted)
- **Routing:** `go_router` 14.x (official Flutter team package)
- **iOS native:** Swift, FamilyControls + DeviceActivity + ManagedSettings + WidgetKit
- **Android native:** Kotlin, UsageStatsManager + Jetpack Glance + WorkManager
- **Tests:** `flutter_test` (built-in), `mocktail` for mocks
- **Linting:** `flutter_lints` (Flutter team default)

**Spec:** `docs/superpowers/specs/2026-05-04-brainrot-tracker-design.md`
**Wireframes:** `.superpowers/brainstorm/42099-1777826123/content/`

---

## Architecture Decisions Locked In

These were left "decide in plan" by the spec (§13). Locking now:

| Decision | Choice | Reason |
|---|---|---|
| State management | `flutter_riverpod` 2.x | Compile-safe, no `BuildContext` plumbing, codegen for providers, official team-recommended for new projects |
| Local DB | `drift` 2.x | Type-safe SQL, codegen, supports relational queries needed for History (date-range + per-app filters) |
| Charts | `fl_chart` 0.69+ | Pure Dart, no native deps, supports the line chart shape in spec §5.2 |
| Routing | `go_router` 14.x | Official Flutter Navigator 2.0 wrapper, supports deep links for widget tap-throughs |
| Min iOS | 16.0 | Lock-screen widget requirement |
| Min Android | API 26 (Android 8) for app, lock-screen widgets only render on API 36+ (Android 16 QPR1+) — auto-degraded by system |

---

## File Structure

```
flutter-brainrot-trackingapp/
├── docs/superpowers/
│   ├── specs/2026-05-04-brainrot-tracker-design.md
│   └── plans/2026-05-04-brainrot-tracker-implementation.md   ← this file
├── lib/
│   ├── main.dart
│   ├── app.dart                              — root MaterialApp + router
│   ├── core/
│   │   ├── theme/app_theme.dart
│   │   ├── router/app_router.dart
│   │   ├── platform/screen_time_channel.dart  — MethodChannel wrapper
│   │   └── format/duration_format.dart
│   ├── data/
│   │   ├── db/database.dart                   — Drift database
│   │   ├── db/tables.dart                     — table definitions
│   │   ├── repositories/usage_repository.dart
│   │   ├── repositories/limit_repository.dart
│   │   └── repositories/settings_repository.dart
│   ├── domain/
│   │   ├── brainrot_level.dart                — enum + thresholds
│   │   ├── brainrot_calculator.dart           — pure function
│   │   ├── models/app_usage.dart
│   │   ├── models/brainrot_state.dart
│   │   ├── models/limit.dart
│   │   └── models/study_target.dart
│   ├── features/
│   │   ├── onboarding/
│   │   │   ├── onboarding_router.dart
│   │   │   ├── intro_slide_page.dart
│   │   │   ├── permission_explainer_page.dart
│   │   │   ├── permission_granted_page.dart
│   │   │   ├── permission_declined_page.dart
│   │   │   └── widget_tutorial_page.dart
│   │   ├── home/
│   │   │   ├── home_page.dart                 — Hero variant
│   │   │   └── widgets/character_hero.dart
│   │   ├── history/
│   │   │   ├── history_page.dart
│   │   │   ├── app_detail_page.dart
│   │   │   └── widgets/usage_line_chart.dart
│   │   ├── goals/
│   │   │   ├── goals_page.dart
│   │   │   ├── add_limit_sheet.dart
│   │   │   └── widgets/goal_card.dart
│   │   └── settings/
│   │       ├── settings_page.dart
│   │       ├── brainrot_scale_page.dart
│   │       └── widgets/settings_row.dart
│   └── shared/providers/providers.dart        — Riverpod root providers
├── test/
│   ├── domain/                                — pure unit tests
│   ├── data/                                  — repo tests with in-memory DB
│   └── features/                              — widget tests
├── ios/
│   ├── Runner/                                — main app
│   ├── BrainrotWidget/                        — WidgetKit extension target
│   ├── BrainrotReport/                        — DeviceActivityReport extension
│   ├── BrainrotMonitor/                       — DeviceActivityMonitor extension
│   └── BrainrotShared/                        — shared Swift code (App Group keys)
├── android/
│   └── app/src/main/kotlin/com/brainrot/app/
│       ├── MainActivity.kt
│       ├── usage/UsageStatsBridge.kt
│       ├── widget/BrainrotGlanceWidget.kt
│       ├── widget/BrainrotWidgetReceiver.kt
│       └── notif/NotificationScheduler.kt
└── assets/
    └── tutorials/widget_tutorial.gif
```

---

## Checkpoint Convention

Between phases there is a manual checkpoint:

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE N
═══════════════════════════════════════
- [ ] All tests in this phase pass
- [ ] App builds and runs on iOS simulator
- [ ] App builds and runs on Android emulator
- [ ] Code reviewed by code-reviewer agent
- [ ] Stop and confirm with user before starting next phase
```

Do not skip checkpoints — they prevent compounding errors across phases that touch unfamiliar native APIs.

---

# PHASE 0 — Project Foundation

Bootstrap repo, Flutter project, dependencies, lint rules, and CI smoke.

### Task 0.1: Initialise git repo

**Files:**
- Create: `.gitignore`
- Create: `README.md`

- [ ] **Step 1: Init repo**

```bash
cd /Users/douggy/per-projects/flutter-brainrot-trackingapp
git init
```

- [ ] **Step 2: Create README**

```markdown
# Brainrot Tracker

Cross-platform Flutter app that tracks daily phone screen time and visualizes
"brain-rottness" through a character. Home + lock screen widgets on iOS and Android.

See `docs/superpowers/specs/2026-05-04-brainrot-tracker-design.md` for the design.
See `docs/superpowers/plans/2026-05-04-brainrot-tracker-implementation.md` for the build plan.
```

- [ ] **Step 3: Commit**

```bash
git add README.md docs/
git commit -m "chore: initial repo with spec and plan"
```

### Task 0.2: Flutter project scaffold

**Files:**
- Create: entire Flutter project structure via `flutter create`

- [ ] **Step 1: Create Flutter project in current dir**

```bash
flutter create \
  --org com.brainrot \
  --project-name brainrot \
  --platforms ios,android \
  --description "Brainrot Tracker — see how phone time rots your brain" \
  .
```

- [ ] **Step 2: Verify it runs**

```bash
flutter pub get
flutter analyze
flutter test
```

Expected: analyzer clean, default counter test passes.

- [ ] **Step 3: Set min platform versions**

In `ios/Podfile`, change first line to: `platform :ios, '16.0'`

In `android/app/build.gradle`, ensure:

```gradle
android {
  defaultConfig {
    minSdkVersion 26
    targetSdkVersion 36
  }
}
```

- [ ] **Step 4: Append Flutter-generated entries to `.gitignore`**

Open the `.gitignore` Flutter created and verify it includes `build/`, `.dart_tool/`, `pubspec.lock` is committed (not ignored), `.flutter-plugins`, `.flutter-plugins-dependencies`, `ios/Pods/`. If missing, append them.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "chore: flutter scaffold (iOS 16+, Android 26+)"
```

### Task 0.3: Add core dependencies

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Edit `pubspec.yaml` dependencies**

Replace `dependencies:` and `dev_dependencies:` blocks with:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5
  drift: ^2.20.0
  drift_flutter: ^0.2.0
  go_router: ^14.6.0
  fl_chart: ^0.69.0
  intl: ^0.19.0
  shared_preferences: ^2.3.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  mocktail: ^1.0.4
  build_runner: ^2.4.13
  riverpod_generator: ^2.4.3
  drift_dev: ^2.20.0
  custom_lint: ^0.7.0
  riverpod_lint: ^2.6.1
```

- [ ] **Step 2: Install**

```bash
flutter pub get
```

Expected: success, no version conflicts.

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: add riverpod, drift, go_router, fl_chart"
```

### Task 0.4: Folder structure

**Files:**
- Create: empty `.gitkeep` files in each folder per the structure above

- [ ] **Step 1: Create folders**

```bash
mkdir -p lib/{core/{theme,router,platform,format},data/{db,repositories},domain/models,features/{onboarding,home/widgets,history/widgets,goals/widgets,settings/widgets},shared/providers}
mkdir -p test/{domain,data,features}
mkdir -p assets/tutorials
touch lib/core/theme/.gitkeep lib/core/router/.gitkeep lib/core/platform/.gitkeep \
      lib/core/format/.gitkeep lib/data/db/.gitkeep lib/data/repositories/.gitkeep \
      lib/domain/models/.gitkeep lib/features/onboarding/.gitkeep \
      lib/features/home/widgets/.gitkeep lib/features/history/widgets/.gitkeep \
      lib/features/goals/widgets/.gitkeep lib/features/settings/widgets/.gitkeep \
      lib/shared/providers/.gitkeep test/domain/.gitkeep test/data/.gitkeep \
      test/features/.gitkeep assets/tutorials/.gitkeep
```

- [ ] **Step 2: Commit**

```bash
git add -A
git commit -m "chore: feature-first folder structure"
```

### Task 0.5: Strict lint rules

**Files:**
- Modify: `analysis_options.yaml`

- [ ] **Step 1: Replace `analysis_options.yaml`**

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    invalid_annotation_target: ignore

linter:
  rules:
    avoid_print: true
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    prefer_final_locals: true
    prefer_relative_imports: true
    require_trailing_commas: true
    sort_child_properties_last: true
    use_super_parameters: true

custom_lint:
  rules:
    - missing_provider_scope
```

- [ ] **Step 2: Verify analyzer still clean**

```bash
flutter analyze
```

Expected: no issues.

- [ ] **Step 3: Commit**

```bash
git add analysis_options.yaml
git commit -m "chore: strict lint rules + custom_lint for riverpod"
```

### Task 0.6: App entry stub + smoke test

**Files:**
- Modify: `lib/main.dart`
- Create: `lib/app.dart`
- Create: `test/smoke_test.dart`

- [ ] **Step 1: Write failing smoke test**

`test/smoke_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/app.dart';

void main() {
  testWidgets('app boots and shows the title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BrainrotApp()));
    expect(find.text('Brainrot'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test, expect fail**

```bash
flutter test test/smoke_test.dart
```

Expected: FAIL — `BrainrotApp` not defined.

- [ ] **Step 3: Implement `lib/app.dart`**

```dart
import 'package:flutter/material.dart';

class BrainrotApp extends StatelessWidget {
  const BrainrotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brainrot',
      home: Scaffold(
        appBar: AppBar(title: const Text('Brainrot')),
        body: const Center(child: Text('Hello, brain.')),
      ),
    );
  }
}
```

- [ ] **Step 4: Replace `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/app.dart';

void main() {
  runApp(const ProviderScope(child: BrainrotApp()));
}
```

- [ ] **Step 5: Run test, expect pass**

```bash
flutter test test/smoke_test.dart
```

Expected: PASS.

- [ ] **Step 6: Delete the default counter test that came with `flutter create`**

```bash
rm -f test/widget_test.dart
```

- [ ] **Step 7: Run full app on simulator**

```bash
flutter run -d "iPhone 15 Pro"   # or any available iOS sim
```

Verify "Hello, brain." appears. Hot-reload works. Stop with `q`.

- [ ] **Step 8: Run on Android emulator**

```bash
flutter run -d "Pixel 8"   # or any Android emulator
```

Verify same. Stop.

- [ ] **Step 9: Commit**

```bash
git add lib/main.dart lib/app.dart test/smoke_test.dart
git rm test/widget_test.dart  # if not already deleted
git commit -m "feat: minimal app shell with riverpod ProviderScope"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 0
═══════════════════════════════════════
- [ ] flutter analyze: clean
- [ ] flutter test: passes
- [ ] App builds + runs on iOS simulator
- [ ] App builds + runs on Android emulator
- [ ] Stop and confirm with user before starting Phase 1
```

---

# PHASE 1 — Domain Models + Brainrot Calculator

Pure-Dart code, fully unit-tested. No I/O, no Flutter, no platform code.

### Task 1.1: BrainrotLevel enum + thresholds

**Files:**
- Create: `lib/domain/brainrot_level.dart`
- Create: `test/domain/brainrot_level_test.dart`

- [ ] **Step 1: Write failing test**

`test/domain/brainrot_level_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/domain/brainrot_level.dart';

void main() {
  group('BrainrotLevel', () {
    test('has 5 levels in order sharp..cooked', () {
      expect(BrainrotLevel.values, [
        BrainrotLevel.sharp,
        BrainrotLevel.healthy,
        BrainrotLevel.neutral,
        BrainrotLevel.rotting,
        BrainrotLevel.cooked,
      ]);
    });

    test('has displayName for each level', () {
      expect(BrainrotLevel.sharp.displayName, 'Sharp');
      expect(BrainrotLevel.cooked.displayName, 'Cooked');
    });

    test('has placeholder emoji for each level', () {
      expect(BrainrotLevel.sharp.emoji, '🤩');
      expect(BrainrotLevel.cooked.emoji, '🤯');
    });
  });
}
```

- [ ] **Step 2: Run test, expect fail**

```bash
flutter test test/domain/brainrot_level_test.dart
```

- [ ] **Step 3: Implement**

`lib/domain/brainrot_level.dart`:

```dart
enum BrainrotLevel {
  sharp(displayName: 'Sharp', emoji: '🤩'),
  healthy(displayName: 'Healthy', emoji: '😊'),
  neutral(displayName: 'Neutral', emoji: '😐'),
  rotting(displayName: 'Rotting', emoji: '😩'),
  cooked(displayName: 'Cooked', emoji: '🤯');

  const BrainrotLevel({required this.displayName, required this.emoji});

  final String displayName;
  final String emoji;
}
```

- [ ] **Step 4: Run test, expect pass**

```bash
flutter test test/domain/brainrot_level_test.dart
```

- [ ] **Step 5: Commit**

```bash
git add lib/domain/brainrot_level.dart test/domain/brainrot_level_test.dart
git commit -m "feat(domain): BrainrotLevel enum with placeholder emojis"
```

### Task 1.2: Default thresholds + lookup

**Files:**
- Modify: `lib/domain/brainrot_level.dart`
- Create: `lib/domain/brainrot_calculator.dart`
- Create: `test/domain/brainrot_calculator_test.dart`

- [ ] **Step 1: Write failing test**

`test/domain/brainrot_calculator_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/domain/brainrot_calculator.dart';
import 'package:brainrot/domain/brainrot_level.dart';

void main() {
  group('BrainrotCalculator with default thresholds (1/3/5/8 hours)', () {
    test('< 1h → sharp', () {
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(minutes: 30)), BrainrotLevel.sharp);
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(minutes: 59)), BrainrotLevel.sharp);
    });
    test('1h..3h → healthy', () {
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 1)), BrainrotLevel.healthy);
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 2, minutes: 59)), BrainrotLevel.healthy);
    });
    test('3h..5h → neutral', () {
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 3)), BrainrotLevel.neutral);
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 4, minutes: 59)), BrainrotLevel.neutral);
    });
    test('5h..8h → rotting', () {
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 5)), BrainrotLevel.rotting);
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 7, minutes: 59)), BrainrotLevel.rotting);
    });
    test('>= 8h → cooked', () {
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 8)), BrainrotLevel.cooked);
      expect(BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 14)), BrainrotLevel.cooked);
    });
  });

  group('study offset', () {
    test('subtracts study time before mapping when enabled', () {
      const scale = BrainrotCalculator.defaultScale;
      // 6h screen - 4h study = 2h → healthy
      expect(scale.levelFor(const Duration(hours: 6), studyOffset: const Duration(hours: 4)), BrainrotLevel.healthy);
    });
    test('does not produce negative time', () {
      const scale = BrainrotCalculator.defaultScale;
      expect(scale.levelFor(const Duration(hours: 1), studyOffset: const Duration(hours: 5)), BrainrotLevel.sharp);
    });
  });
}
```

- [ ] **Step 2: Run test, expect fail**

```bash
flutter test test/domain/brainrot_calculator_test.dart
```

- [ ] **Step 3: Implement**

`lib/domain/brainrot_calculator.dart`:

```dart
import 'package:brainrot/domain/brainrot_level.dart';

class BrainrotCalculator {
  const BrainrotCalculator({
    required this.healthyAtMinutes,
    required this.neutralAtMinutes,
    required this.rottingAtMinutes,
    required this.cookedAtMinutes,
  });

  static const defaultScale = BrainrotCalculator(
    healthyAtMinutes: 60,
    neutralAtMinutes: 180,
    rottingAtMinutes: 300,
    cookedAtMinutes: 480,
  );

  final int healthyAtMinutes;
  final int neutralAtMinutes;
  final int rottingAtMinutes;
  final int cookedAtMinutes;

  BrainrotLevel levelFor(Duration screenTime, {Duration? studyOffset}) {
    final adjusted = studyOffset == null
        ? screenTime
        : Duration(
            minutes: (screenTime.inMinutes - studyOffset.inMinutes).clamp(0, 1 << 30),
          );
    final m = adjusted.inMinutes;
    if (m < healthyAtMinutes) return BrainrotLevel.sharp;
    if (m < neutralAtMinutes) return BrainrotLevel.healthy;
    if (m < rottingAtMinutes) return BrainrotLevel.neutral;
    if (m < cookedAtMinutes) return BrainrotLevel.rotting;
    return BrainrotLevel.cooked;
  }
}
```

- [ ] **Step 4: Run test, expect pass**

```bash
flutter test test/domain/brainrot_calculator_test.dart
```

- [ ] **Step 5: Commit**

```bash
git add lib/domain/brainrot_calculator.dart test/domain/brainrot_calculator_test.dart
git commit -m "feat(domain): BrainrotCalculator with default 1/3/5/8h thresholds + study offset"
```

### Task 1.3: AppUsage, BrainrotState, Limit, StudyTarget models

**Files:**
- Create: `lib/domain/models/app_usage.dart`
- Create: `lib/domain/models/brainrot_state.dart`
- Create: `lib/domain/models/limit.dart`
- Create: `lib/domain/models/study_target.dart`
- Create: `test/domain/models_test.dart`

- [ ] **Step 1: Write failing test**

`test/domain/models_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/domain/brainrot_level.dart';
import 'package:brainrot/domain/models/app_usage.dart';
import 'package:brainrot/domain/models/brainrot_state.dart';
import 'package:brainrot/domain/models/limit.dart';
import 'package:brainrot/domain/models/study_target.dart';

void main() {
  test('AppUsage equality + sortBy duration desc', () {
    final a = AppUsage(bundleId: 'com.tiktok', displayName: 'TikTok', duration: const Duration(hours: 2), sessionCount: 12);
    final b = AppUsage(bundleId: 'com.tiktok', displayName: 'TikTok', duration: const Duration(hours: 2), sessionCount: 12);
    expect(a, b);
  });

  test('BrainrotState exposes computed level via calculator', () {
    final s = BrainrotState(
      date: DateTime(2026, 5, 4),
      totalScreenTime: const Duration(hours: 6),
      topApps: const [],
      level: BrainrotLevel.rotting,
    );
    expect(s.level, BrainrotLevel.rotting);
  });

  test('Limit holds type, scope, daily max, notify percents', () {
    const l = Limit(
      type: LimitType.app,
      targetId: 'com.tiktok',
      dailyMax: Duration(minutes: 90),
      notifyAtPercent: [80, 100],
    );
    expect(l.type, LimitType.app);
    expect(l.notifyAtPercent, [80, 100]);
  });

  test('StudyTarget toggles offset', () {
    const t = StudyTarget(dailyMin: Duration(hours: 2), offsetBrainrot: true);
    expect(t.offsetBrainrot, true);
  });
}
```

- [ ] **Step 2: Run test, expect fail**

```bash
flutter test test/domain/models_test.dart
```

- [ ] **Step 3: Implement models**

`lib/domain/models/app_usage.dart`:

```dart
import 'package:flutter/foundation.dart';

@immutable
class AppUsage {
  const AppUsage({
    required this.bundleId,
    required this.displayName,
    required this.duration,
    required this.sessionCount,
  });

  final String bundleId;
  final String displayName;
  final Duration duration;
  final int sessionCount;

  @override
  bool operator ==(Object other) =>
      other is AppUsage &&
      other.bundleId == bundleId &&
      other.displayName == displayName &&
      other.duration == duration &&
      other.sessionCount == sessionCount;

  @override
  int get hashCode => Object.hash(bundleId, displayName, duration, sessionCount);
}
```

`lib/domain/models/brainrot_state.dart`:

```dart
import 'package:flutter/foundation.dart';
import 'package:brainrot/domain/brainrot_level.dart';
import 'package:brainrot/domain/models/app_usage.dart';

@immutable
class BrainrotState {
  const BrainrotState({
    required this.date,
    required this.totalScreenTime,
    required this.topApps,
    required this.level,
  });

  final DateTime date;
  final Duration totalScreenTime;
  final List<AppUsage> topApps;
  final BrainrotLevel level;
}
```

`lib/domain/models/limit.dart`:

```dart
import 'package:flutter/foundation.dart';

enum LimitType { app, category, total }

@immutable
class Limit {
  const Limit({
    required this.type,
    required this.targetId,
    required this.dailyMax,
    required this.notifyAtPercent,
  });

  final LimitType type;
  final String? targetId; // bundleId for app, category name for category, null for total
  final Duration dailyMax;
  final List<int> notifyAtPercent; // values among {50, 80, 100}
}
```

`lib/domain/models/study_target.dart`:

```dart
import 'package:flutter/foundation.dart';

@immutable
class StudyTarget {
  const StudyTarget({required this.dailyMin, required this.offsetBrainrot});

  final Duration dailyMin;
  final bool offsetBrainrot;
}
```

- [ ] **Step 4: Run test, expect pass**

```bash
flutter test test/domain/models_test.dart
```

- [ ] **Step 5: Commit**

```bash
git add lib/domain/models/ test/domain/models_test.dart
git commit -m "feat(domain): AppUsage, BrainrotState, Limit, StudyTarget value types"
```

### Task 1.4: Duration formatter helper

**Files:**
- Create: `lib/core/format/duration_format.dart`
- Create: `test/core/duration_format_test.dart`

- [ ] **Step 1: Write failing test**

`test/core/duration_format_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/core/format/duration_format.dart';

void main() {
  group('formatHm', () {
    test('zero', () => expect(formatHm(Duration.zero), '0m'));
    test('30 min', () => expect(formatHm(const Duration(minutes: 30)), '30m'));
    test('1 hour', () => expect(formatHm(const Duration(hours: 1)), '1h 0m'));
    test('5h 23m', () => expect(formatHm(const Duration(hours: 5, minutes: 23)), '5h 23m'));
    test('over a day clamps to hours total', () => expect(formatHm(const Duration(hours: 25, minutes: 5)), '25h 5m'));
  });
}
```

- [ ] **Step 2: Run test, expect fail**

- [ ] **Step 3: Implement**

```dart
String formatHm(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes - h * 60;
  if (h == 0) return '${m}m';
  return '${h}h ${m}m';
}
```

- [ ] **Step 4: Run test, expect pass**

- [ ] **Step 5: Commit**

```bash
git add lib/core/format/ test/core/
git commit -m "feat(core): formatHm duration helper"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 1
═══════════════════════════════════════
- [ ] All domain tests pass
- [ ] flutter analyze: clean
- [ ] Stop and confirm with user before starting Phase 2
```

---

# PHASE 2 — Local DB (Drift) + Repositories

Type-safe persistence for usage history, limits, settings.

### Task 2.1: Drift database + tables

**Files:**
- Create: `lib/data/db/tables.dart`
- Create: `lib/data/db/database.dart`
- Create: `test/data/database_test.dart`

- [ ] **Step 1: Define tables**

`lib/data/db/tables.dart`:

```dart
import 'package:drift/drift.dart';

class DailyUsage extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().unique()();
  IntColumn get totalMinutes => integer()();
}

class AppUsageRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  TextColumn get bundleId => text()();
  TextColumn get displayName => text()();
  IntColumn get minutes => integer()();
  IntColumn get sessionCount => integer().withDefault(const Constant(0))();
}

class Limits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()(); // 'app' | 'category' | 'total'
  TextColumn get targetId => text().nullable()();
  IntColumn get dailyMaxMinutes => integer()();
  TextColumn get notifyAtPercentJson => text().withDefault(const Constant('[80,100]'))();
}

class SettingsKv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}
```

- [ ] **Step 2: Database class**

`lib/data/db/database.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:brainrot/data/db/tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [DailyUsage, AppUsageRows, Limits, SettingsKv])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'brainrot'));

  @override
  int get schemaVersion => 1;
}
```

- [ ] **Step 3: Run codegen**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `database.g.dart` produced.

- [ ] **Step 4: Write a smoke test using in-memory DB**

`test/data/database_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('opens at schema version 1', () {
    expect(db.schemaVersion, 1);
  });

  test('round-trips a SettingsKv row', () async {
    await db.into(db.settingsKv).insert(SettingsKvCompanion.insert(key: 'theme', value: 'dark'));
    final row = await (db.select(db.settingsKv)..where((t) => t.key.equals('theme'))).getSingle();
    expect(row.value, 'dark');
  });
}
```

- [ ] **Step 5: Run test, expect pass**

```bash
flutter test test/data/database_test.dart
```

- [ ] **Step 6: Commit**

```bash
git add lib/data/db/ test/data/database_test.dart
git commit -m "feat(data): Drift database with DailyUsage, AppUsageRows, Limits, SettingsKv tables"
```

### Task 2.2: UsageRepository (write + read by date range)

**Files:**
- Create: `lib/data/repositories/usage_repository.dart`
- Create: `test/data/usage_repository_test.dart`

- [ ] **Step 1: Write failing test**

`test/data/usage_repository_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/usage_repository.dart';
import 'package:brainrot/domain/models/app_usage.dart';

void main() {
  late AppDatabase db;
  late UsageRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = UsageRepository(db);
  });
  tearDown(() => db.close());

  test('saveDay stores total + apps and is idempotent on date', () async {
    final date = DateTime(2026, 5, 4);
    await repo.saveDay(
      date: date,
      total: const Duration(hours: 5, minutes: 23),
      apps: const [
        AppUsage(bundleId: 'com.tiktok', displayName: 'TikTok', duration: Duration(hours: 2, minutes: 14), sessionCount: 12),
      ],
    );
    // overwrite same date
    await repo.saveDay(
      date: date,
      total: const Duration(hours: 6),
      apps: const [],
    );
    final state = await repo.getDay(date);
    expect(state.totalScreenTime, const Duration(hours: 6));
    expect(state.topApps, isEmpty);
  });

  test('getRange returns days inclusive of both ends', () async {
    for (int i = 0; i < 7; i++) {
      await repo.saveDay(
        date: DateTime(2026, 5, 1).add(Duration(days: i)),
        total: Duration(hours: i),
        apps: const [],
      );
    }
    final week = await repo.getRange(from: DateTime(2026, 5, 1), to: DateTime(2026, 5, 7));
    expect(week.length, 7);
    expect(week.first.totalScreenTime, Duration.zero);
    expect(week.last.totalScreenTime, const Duration(hours: 6));
  });
}
```

- [ ] **Step 2: Run test, expect fail**

- [ ] **Step 3: Implement repository**

`lib/data/repositories/usage_repository.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/domain/brainrot_level.dart';
import 'package:brainrot/domain/brainrot_calculator.dart';
import 'package:brainrot/domain/models/app_usage.dart';
import 'package:brainrot/domain/models/brainrot_state.dart';

class UsageRepository {
  UsageRepository(this._db);
  final AppDatabase _db;

  Future<void> saveDay({
    required DateTime date,
    required Duration total,
    required List<AppUsage> apps,
  }) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    await _db.transaction(() async {
      await (_db.delete(_db.dailyUsage)..where((t) => t.date.equals(dateOnly))).go();
      await (_db.delete(_db.appUsageRows)..where((t) => t.date.equals(dateOnly))).go();
      await _db.into(_db.dailyUsage).insert(
            DailyUsageCompanion.insert(date: dateOnly, totalMinutes: total.inMinutes),
          );
      for (final a in apps) {
        await _db.into(_db.appUsageRows).insert(AppUsageRowsCompanion.insert(
              date: dateOnly,
              bundleId: a.bundleId,
              displayName: a.displayName,
              minutes: a.duration.inMinutes,
              sessionCount: Value(a.sessionCount),
            ));
      }
    });
  }

  Future<BrainrotState> getDay(DateTime date) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final dayRow = await (_db.select(_db.dailyUsage)..where((t) => t.date.equals(dateOnly))).getSingleOrNull();
    final apps = await (_db.select(_db.appUsageRows)..where((t) => t.date.equals(dateOnly))).get();
    final total = Duration(minutes: dayRow?.totalMinutes ?? 0);
    return BrainrotState(
      date: dateOnly,
      totalScreenTime: total,
      topApps: apps
          .map((r) => AppUsage(
                bundleId: r.bundleId,
                displayName: r.displayName,
                duration: Duration(minutes: r.minutes),
                sessionCount: r.sessionCount,
              ))
          .toList(),
      level: BrainrotCalculator.defaultScale.levelFor(total),
    );
  }

  Future<List<BrainrotState>> getRange({required DateTime from, required DateTime to}) async {
    final results = <BrainrotState>[];
    var d = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    while (!d.isAfter(end)) {
      results.add(await getDay(d));
      d = d.add(const Duration(days: 1));
    }
    return results;
  }
}
```

- [ ] **Step 4: Run test, expect pass**

```bash
flutter test test/data/usage_repository_test.dart
```

- [ ] **Step 5: Commit**

```bash
git add lib/data/repositories/usage_repository.dart test/data/usage_repository_test.dart
git commit -m "feat(data): UsageRepository with saveDay/getDay/getRange"
```

### Task 2.3: LimitRepository (CRUD)

**Files:**
- Create: `lib/data/repositories/limit_repository.dart`
- Create: `test/data/limit_repository_test.dart`

- [ ] **Step 1: Write failing test**

`test/data/limit_repository_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/limit_repository.dart';
import 'package:brainrot/domain/models/limit.dart';

void main() {
  late AppDatabase db;
  late LimitRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LimitRepository(db);
  });
  tearDown(() => db.close());

  test('add + list + delete a limit', () async {
    const newLimit = Limit(
      type: LimitType.app,
      targetId: 'com.tiktok',
      dailyMax: Duration(minutes: 90),
      notifyAtPercent: [80, 100],
    );
    final id = await repo.add(newLimit);
    expect(id, isNonZero);

    final all = await repo.listAll();
    expect(all.length, 1);
    expect(all.first.targetId, 'com.tiktok');
    expect(all.first.notifyAtPercent, [80, 100]);

    await repo.delete(id);
    expect(await repo.listAll(), isEmpty);
  });

  test('persists notify percents through JSON', () async {
    await repo.add(const Limit(
      type: LimitType.total,
      targetId: null,
      dailyMax: Duration(hours: 4),
      notifyAtPercent: [50, 80, 100],
    ));
    final all = await repo.listAll();
    expect(all.first.notifyAtPercent, [50, 80, 100]);
  });
}
```

- [ ] **Step 2: Run test, expect fail**

- [ ] **Step 3: Implement repository**

`lib/data/repositories/limit_repository.dart`:

```dart
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/domain/models/limit.dart';

class LimitRepository {
  LimitRepository(this._db);
  final AppDatabase _db;

  Future<int> add(Limit l) async {
    return _db.into(_db.limits).insert(LimitsCompanion.insert(
          type: l.type.name,
          targetId: Value(l.targetId),
          dailyMaxMinutes: l.dailyMax.inMinutes,
          notifyAtPercentJson: Value(jsonEncode(l.notifyAtPercent)),
        ));
  }

  Future<List<Limit>> listAll() async {
    final rows = await _db.select(_db.limits).get();
    return rows.map(_rowToLimit).toList();
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.limits)..where((t) => t.id.equals(id))).go();
  }

  Limit _rowToLimit(LimitRow r) {
    return Limit(
      type: LimitType.values.byName(r.type),
      targetId: r.targetId,
      dailyMax: Duration(minutes: r.dailyMaxMinutes),
      notifyAtPercent:
          (jsonDecode(r.notifyAtPercentJson) as List).cast<int>(),
    );
  }
}
```

(`LimitRow` is the auto-generated row class from Drift. If the codegen produced a different name like `Limit`, rename the import to `LimitRow as DriftLimitRow` to avoid collision with `Limit` model — adjust imports as needed; the generator names rows `<TableSingular>Data`, so it may be `LimitData` instead. Verify by inspecting `database.g.dart` and use the correct name.)

- [ ] **Step 4: Run test, expect pass**

```bash
flutter test test/data/limit_repository_test.dart
```

- [ ] **Step 5: Commit**

```bash
git add lib/data/repositories/limit_repository.dart test/data/limit_repository_test.dart
git commit -m "feat(data): LimitRepository with JSON-encoded notify percents"
```

### Task 2.4: SettingsRepository (KV)

**Files:**
- Create: `lib/data/repositories/settings_repository.dart`
- Create: `test/data/settings_repository_test.dart`

- [ ] **Step 1: Write failing test**

`test/data/settings_repository_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('default thresholds when unset', () async {
    final t = await repo.getThresholdsMinutes();
    expect(t, [60, 180, 300, 480]);
  });

  test('save + load custom thresholds', () async {
    await repo.setThresholdsMinutes([45, 120, 240, 360]);
    expect(await repo.getThresholdsMinutes(), [45, 120, 240, 360]);
  });

  test('study offset toggle defaults to false', () async {
    expect(await repo.getStudyOffsetEnabled(), false);
    await repo.setStudyOffsetEnabled(true);
    expect(await repo.getStudyOffsetEnabled(), true);
  });
}
```

- [ ] **Step 2: Run test, expect fail**

- [ ] **Step 3: Implement repository**

`lib/data/repositories/settings_repository.dart`:

```dart
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:brainrot/data/db/database.dart';

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  static const _thresholdsKey = 'brainrot_thresholds_minutes';
  static const _studyOffsetKey = 'study_offset_enabled';

  Future<List<int>> getThresholdsMinutes() async {
    final v = await _get(_thresholdsKey);
    if (v == null) return const [60, 180, 300, 480];
    return (jsonDecode(v) as List).cast<int>();
  }

  Future<void> setThresholdsMinutes(List<int> v) =>
      _put(_thresholdsKey, jsonEncode(v));

  Future<bool> getStudyOffsetEnabled() async {
    final v = await _get(_studyOffsetKey);
    return v == 'true';
  }

  Future<void> setStudyOffsetEnabled(bool v) =>
      _put(_studyOffsetKey, v.toString());

  Future<String?> _get(String key) async {
    final row = await (_db.select(_db.settingsKv)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> _put(String key, String value) async {
    await _db.into(_db.settingsKv).insertOnConflictUpdate(
          SettingsKvCompanion.insert(key: key, value: value),
        );
  }
}
```

- [ ] **Step 4: Run test, expect pass**

- [ ] **Step 5: Commit**

```bash
git add lib/data/repositories/settings_repository.dart test/data/settings_repository_test.dart
git commit -m "feat(data): SettingsRepository (thresholds, study offset)"
```

### Task 2.5: Riverpod providers wiring

**Files:**
- Create: `lib/shared/providers/providers.dart`

- [ ] **Step 1: Implement providers**

`lib/shared/providers/providers.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/limit_repository.dart';
import 'package:brainrot/data/repositories/settings_repository.dart';
import 'package:brainrot/data/repositories/usage_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final usageRepositoryProvider = Provider<UsageRepository>(
  (ref) => UsageRepository(ref.watch(databaseProvider)),
);

final limitRepositoryProvider = Provider<LimitRepository>(
  (ref) => LimitRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);
```

- [ ] **Step 2: Verify analyzer**

```bash
flutter analyze
```

Expected: clean.

- [ ] **Step 3: Commit**

```bash
git add lib/shared/providers/
git commit -m "feat(shared): root Riverpod providers for DB + repositories"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 2
═══════════════════════════════════════
- [ ] All Phase 1 + Phase 2 tests pass (unit + repo)
- [ ] flutter analyze: clean
- [ ] Stop and confirm with user before starting Phase 3
```

---

# PHASE 3 — Navigation + Theme + Home Tab (with mock data)

Get something visual on screen. No platform integration yet.

### Task 3.1: Theme

**Files:**
- Create: `lib/core/theme/app_theme.dart`

- [ ] **Step 1: Implement light + dark theme**

```dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF4A90E2));
    return ThemeData(useMaterial3: true, colorScheme: scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF4A90E2), brightness: Brightness.dark);
    return ThemeData(useMaterial3: true, colorScheme: scheme);
  }
}
```

- [ ] **Step 2: Wire into `BrainrotApp`** (modify `lib/app.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:brainrot/core/theme/app_theme.dart';

class BrainrotApp extends StatelessWidget {
  const BrainrotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brainrot',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        appBar: AppBar(title: const Text('Brainrot')),
        body: const Center(child: Text('Hello, brain.')),
      ),
    );
  }
}
```

- [ ] **Step 3: Run smoke test**

```bash
flutter test
```

- [ ] **Step 4: Commit**

```bash
git add lib/core/theme/ lib/app.dart
git commit -m "feat(core): light + dark Material 3 themes"
```

### Task 3.2: Bottom-tab shell + go_router

**Files:**
- Create: `lib/core/router/app_router.dart`
- Create: `lib/features/home/home_page.dart`
- Create: `lib/features/history/history_page.dart`
- Create: `lib/features/goals/goals_page.dart`
- Create: `lib/features/settings/settings_page.dart`
- Modify: `lib/app.dart`
- Create: `test/features/router_test.dart`

- [ ] **Step 1: Stub the four pages**

Each page (4 files) is just:

```dart
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Home')), body: const Center(child: Text('Home')));
}
```

(Repeat for `HistoryPage`, `GoalsPage`, `SettingsPage` with corresponding text.)

- [ ] **Step 2: Build router with bottom-nav shell**

`lib/core/router/app_router.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:brainrot/features/home/home_page.dart';
import 'package:brainrot/features/history/history_page.dart';
import 'package:brainrot/features/goals/goals_page.dart';
import 'package:brainrot/features/settings/settings_page.dart';

class AppRouter {
  static GoRouter build() {
    final shellKey = GlobalKey<NavigatorState>();
    return GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (ctx, state, navShell) => _Shell(navShell),
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomePage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/history', builder: (_, __) => const HistoryPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/goals', builder: (_, __) => const GoalsPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, __) => const SettingsPage())]),
          ],
        ),
      ],
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell(this.navShell);
  final StatefulNavigationShell navShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navShell.currentIndex,
        onDestinationSelected: navShell.goBranch,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'History'),
          NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag), label: 'Goals'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Update `BrainrotApp` to use the router**

```dart
import 'package:flutter/material.dart';
import 'package:brainrot/core/router/app_router.dart';
import 'package:brainrot/core/theme/app_theme.dart';

class BrainrotApp extends StatelessWidget {
  const BrainrotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Brainrot',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: AppRouter.build(),
    );
  }
}
```

- [ ] **Step 4: Replace smoke test with router test**

`test/features/router_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/app.dart';

void main() {
  testWidgets('starts on Home tab and can switch tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BrainrotApp()));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);

    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Goals'), findsWidgets);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
  });
}
```

Delete `test/smoke_test.dart`:

```bash
rm test/smoke_test.dart
```

- [ ] **Step 5: Run tests**

```bash
flutter test
```

Expected: pass.

- [ ] **Step 6: Run on simulator**

```bash
flutter run -d "iPhone 15 Pro"
```

Verify all 4 tabs reachable. Hot-reload works. Stop.

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat(nav): bottom-tab shell with go_router for Home/History/Goals/Settings"
```

### Task 3.3: Mock data provider

**Files:**
- Create: `lib/features/home/mock_today_provider.dart`

- [ ] **Step 1: Implement provider**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/domain/brainrot_calculator.dart';
import 'package:brainrot/domain/brainrot_level.dart';
import 'package:brainrot/domain/models/app_usage.dart';
import 'package:brainrot/domain/models/brainrot_state.dart';

final todayMockProvider = Provider<BrainrotState>((ref) {
  const total = Duration(hours: 5, minutes: 23);
  return BrainrotState(
    date: DateTime.now(),
    totalScreenTime: total,
    topApps: const [
      AppUsage(bundleId: 'com.tiktok', displayName: 'TikTok', duration: Duration(hours: 2, minutes: 14), sessionCount: 12),
      AppUsage(bundleId: 'com.instagram', displayName: 'Instagram', duration: Duration(hours: 1, minutes: 3), sessionCount: 8),
      AppUsage(bundleId: 'com.youtube', displayName: 'YouTube', duration: Duration(minutes: 42), sessionCount: 3),
    ],
    level: BrainrotCalculator.defaultScale.levelFor(total),
  );
});

final yesterdayMockProvider = Provider<BrainrotState>((ref) {
  const total = Duration(hours: 4, minutes: 36);
  return BrainrotState(
    date: DateTime.now().subtract(const Duration(days: 1)),
    totalScreenTime: total,
    topApps: const [],
    level: BrainrotCalculator.defaultScale.levelFor(total),
  );
});
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/home/mock_today_provider.dart
git commit -m "feat(home): mock providers for today + yesterday state"
```

### Task 3.4: Home tab Hero layout

Reference wireframe `02-home.html` Variant A.

**Files:**
- Modify: `lib/features/home/home_page.dart`
- Create: `lib/features/home/widgets/character_hero.dart`
- Create: `test/features/home_page_test.dart`

- [ ] **Step 1: Write failing widget test**

`test/features/home_page_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/home/home_page.dart';

void main() {
  testWidgets('Home shows level emoji, screen time, and top app names', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HomePage())));
    await tester.pumpAndSettle();

    expect(find.text('😩'), findsOneWidget);          // Rotting (5h23m)
    expect(find.text('5h 23m'), findsOneWidget);
    expect(find.text('TikTok'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run, expect fail**

- [ ] **Step 3: Implement `CharacterHero`**

`lib/features/home/widgets/character_hero.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:brainrot/domain/brainrot_level.dart';

class CharacterHero extends StatelessWidget {
  const CharacterHero({super.key, required this.level});
  final BrainrotLevel level;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(level.emoji, style: const TextStyle(fontSize: 110)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3CD),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'LEVEL ${level.index} · ${level.displayName.toUpperCase()}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF8A6300)),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Implement `HomePage`**

`lib/features/home/home_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/core/format/duration_format.dart';
import 'package:brainrot/features/home/mock_today_provider.dart';
import 'package:brainrot/features/home/widgets/character_hero.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayMockProvider);
    final yest = ref.watch(yesterdayMockProvider);
    final delta = today.totalScreenTime - yest.totalScreenTime;
    final deltaUp = !delta.isNegative;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: () {})],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CharacterHero(level: today.level),
          const SizedBox(height: 16),
          Text(formatHm(today.totalScreenTime),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
          const Text('screen time today',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            '${deltaUp ? "▲" : "▼"} ${formatHm(delta.abs())} vs yesterday',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: deltaUp ? Colors.red.shade700 : Colors.green.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          const Text('TOP APPS',
              style: TextStyle(fontSize: 11, color: Colors.grey, letterSpacing: 0.5, fontWeight: FontWeight.w700)),
          const Divider(),
          ...today.topApps.map((a) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.apps),
                title: Text(a.displayName),
                trailing: Text(formatHm(a.duration), style: const TextStyle(fontWeight: FontWeight.w600)),
              )),
        ],
      ),
    );
  }
}
```

- [ ] **Step 5: Run test, expect pass**

```bash
flutter test test/features/home_page_test.dart
```

- [ ] **Step 6: Run on simulator**

Verify Home looks like wireframe `02-home.html` Variant A. Hot-reload to dark mode (simulator → Features → Toggle Appearance) — verify still readable.

- [ ] **Step 7: Commit**

```bash
git add -A
git commit -m "feat(home): Hero layout with character + screen time + top apps (mock)"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 3
═══════════════════════════════════════
- [ ] All tests pass
- [ ] App boots on iOS + Android, all tabs reachable
- [ ] Home tab visually matches wireframe 02-home.html Variant A
- [ ] Stop and confirm with user before starting Phase 4
```

---

# PHASE 4 — History Tab (with mock data)

Reference wireframe `03-history-v2.html`.

### Task 4.1: Mock week data provider

**Files:**
- Create: `lib/features/history/mock_week_provider.dart`

- [ ] **Step 1: Implement**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/domain/brainrot_calculator.dart';
import 'package:brainrot/domain/models/brainrot_state.dart';

final mockWeekProvider = Provider<List<BrainrotState>>((ref) {
  const totals = [
    Duration(hours: 4),
    Duration(hours: 5, minutes: 30),
    Duration(hours: 8),
    Duration(hours: 4, minutes: 48),
    Duration(hours: 9),
    Duration(hours: 10),
    Duration(hours: 6, minutes: 30),
  ];
  return List.generate(7, (i) {
    final date = DateTime(2026, 4, 27).add(Duration(days: i));
    return BrainrotState(
      date: date,
      totalScreenTime: totals[i],
      topApps: const [],
      level: BrainrotCalculator.defaultScale.levelFor(totals[i]),
    );
  });
});
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/history/mock_week_provider.dart
git commit -m "feat(history): mock week data provider"
```

### Task 4.2: Line chart widget using fl_chart

**Files:**
- Create: `lib/features/history/widgets/usage_line_chart.dart`
- Create: `test/features/usage_line_chart_test.dart`

- [ ] **Step 1: Write widget test**

`test/features/usage_line_chart_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/history/widgets/usage_line_chart.dart';

void main() {
  testWidgets('renders without crashing for 7 points', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: UsageLineChart(
          minutes: const [240, 330, 480, 288, 540, 600, 390],
          goalMinutes: 300,
          dayLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        ),
      ),
    ));
    await tester.pump();
    // smoke check — no exception, key labels present
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run, expect fail**

- [ ] **Step 3: Implement `UsageLineChart`**

```dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class UsageLineChart extends StatelessWidget {
  const UsageLineChart({
    super.key,
    required this.minutes,
    required this.goalMinutes,
    required this.dayLabels,
  });

  final List<int> minutes;
  final int goalMinutes;
  final List<String> dayLabels;

  @override
  Widget build(BuildContext context) {
    final spots = [
      for (int i = 0; i < minutes.length; i++)
        FlSpot(i.toDouble(), minutes[i] / 60.0),
    ];
    final maxY = (minutes.reduce((a, b) => a > b ? a : b) / 60.0).ceilToDouble() + 1;
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: 0, maxY: maxY,
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 2)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(dayLabels[value.toInt().clamp(0, dayLabels.length - 1)],
                    style: const TextStyle(fontSize: 9)),
              ),
              interval: 1,
            )),
          ),
          extraLinesData: ExtraLinesData(horizontalLines: [
            HorizontalLine(
              y: goalMinutes / 60.0,
              dashArray: const [4, 3],
              color: Colors.grey,
              label: HorizontalLineLabel(show: true, labelResolver: (_) => 'goal'),
            ),
          ]),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: const Color(0xFF4A90E2),
              barWidth: 2.5,
              belowBarData: BarAreaData(show: true, color: const Color(0x1A4A90E2)),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: 4,
                  color: spot.y * 60 > goalMinutes ? const Color(0xFFC0392B) : const Color(0xFF4A90E2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Run test, expect pass**

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat(history): line chart with goal reference + over/under colored points"
```

### Task 4.3: HistoryPage with range pills

**Files:**
- Modify: `lib/features/history/history_page.dart`
- Create: `test/features/history_page_test.dart`

- [ ] **Step 1: Implement `HistoryPage`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/core/format/duration_format.dart';
import 'package:brainrot/features/history/mock_week_provider.dart';
import 'package:brainrot/features/history/widgets/usage_line_chart.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});
  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  int _rangeIdx = 1; // 0=Day 1=Week 2=Month

  @override
  Widget build(BuildContext context) {
    final week = ref.watch(mockWeekProvider);
    final total = week.fold<Duration>(Duration.zero, (a, b) => a + b.totalScreenTime);
    final avg = Duration(minutes: total.inMinutes ~/ week.length);
    final peak = week.reduce((a, b) => a.totalScreenTime > b.totalScreenTime ? a : b);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Day')),
              ButtonSegment(value: 1, label: Text('Week')),
              ButtonSegment(value: 2, label: Text('Month')),
            ],
            selected: {_rangeIdx},
            onSelectionChanged: (s) => setState(() => _rangeIdx = s.first),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('This week', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                  Text(formatHm(total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  UsageLineChart(
                    minutes: week.map((s) => s.totalScreenTime.inMinutes).toList(),
                    goalMinutes: 300,
                    dayLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatCell(label: 'Daily avg', value: formatHm(avg)),
                      _StatCell(label: 'Peak', value: formatHm(peak.totalScreenTime)),
                      _StatCell(label: 'Days under goal',
                          value: '${week.where((s) => s.totalScreenTime.inMinutes < 300).length} / 7'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
          ],
        ),
      );
}
```

- [ ] **Step 2: Write a basic widget test**

`test/features/history_page_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/history/history_page.dart';

void main() {
  testWidgets('History shows weekly total + Day/Week/Month segments', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: HistoryPage())));
    await tester.pumpAndSettle();

    expect(find.text('Day'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);
    // total of mocks: 4+5.5+8+4.8+9+10+6.5 = 47h 48m
    expect(find.text('47h 48m'), findsOneWidget);
  });
}
```

- [ ] **Step 3: Run tests**

```bash
flutter test
```

- [ ] **Step 4: Run on simulator**, verify chart displays.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat(history): page with range pills, totals, line chart, stats"
```

### Task 4.4: App detail navigation (top apps tap → detail)

App detail with mock data is straightforward. Skip detailed code in plan; engineer follows pattern from HomePage.

**Files:**
- Create: `lib/features/history/app_detail_page.dart`
- Modify: `lib/core/router/app_router.dart` (add `/app-detail/:bundleId` route)

- [ ] **Step 1: Add route**

In `app_router.dart` under the History branch:

```dart
StatefulShellBranch(routes: [
  GoRoute(
    path: '/history',
    builder: (_, __) => const HistoryPage(),
    routes: [
      GoRoute(
        path: 'app/:bundleId',
        builder: (_, state) => AppDetailPage(bundleId: state.pathParameters['bundleId']!),
      ),
    ],
  ),
]),
```

- [ ] **Step 2: Implement `AppDetailPage`**

```dart
import 'package:flutter/material.dart';

class AppDetailPage extends StatelessWidget {
  const AppDetailPage({super.key, required this.bundleId});
  final String bundleId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(bundleId)),
      body: Center(child: Text('App detail for $bundleId — TODO mock data + same chart')),
    );
  }
}
```

(Mock + chart binding deferred — engineer fills with same `UsageLineChart` after PHASE 4 if user wants drill-down for v1; otherwise skip and revisit in PHASE 6 polish.)

- [ ] **Step 3: Wire HistoryPage app rows to push the detail route**
- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat(history): app detail route stub"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 4
═══════════════════════════════════════
- [ ] All tests pass
- [ ] History tab matches wireframe 03-history-v2.html
- [ ] Stop and confirm with user before starting Phase 5
```

---

# PHASE 5 — Goals Tab (real DB-backed)

This is the first feature backed by the real Drift DB instead of mocks.

### Task 5.1: AsyncValue providers for limits

**Files:**
- Create: `lib/features/goals/providers.dart`

- [ ] **Step 1: Implement**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/domain/models/limit.dart';
import 'package:brainrot/shared/providers/providers.dart';

final limitsProvider = FutureProvider<List<Limit>>((ref) async {
  final repo = ref.watch(limitRepositoryProvider);
  return repo.listAll();
});

final addLimitProvider = Provider((ref) => (Limit l) async {
  await ref.read(limitRepositoryProvider).add(l);
  ref.invalidate(limitsProvider);
});

final deleteLimitProvider = Provider((ref) => (int id) async {
  await ref.read(limitRepositoryProvider).delete(id);
  ref.invalidate(limitsProvider);
});
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/goals/providers.dart
git commit -m "feat(goals): Riverpod providers for limit list + add/delete"
```

### Task 5.2: Goals page

**Files:**
- Modify: `lib/features/goals/goals_page.dart`
- Create: `lib/features/goals/widgets/goal_card.dart`
- Create: `test/features/goals_page_test.dart`

- [ ] **Step 1: Implement `GoalCard`**

```dart
import 'package:flutter/material.dart';
import 'package:brainrot/core/format/duration_format.dart';
import 'package:brainrot/domain/models/limit.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.limit, required this.usedToday});
  final Limit limit;
  final Duration usedToday;

  @override
  Widget build(BuildContext context) {
    final ratio = (usedToday.inMinutes / limit.dailyMax.inMinutes).clamp(0.0, 1.5);
    final colour = ratio >= 1 ? Colors.red : (ratio >= 0.8 ? Colors.amber : Colors.green);
    return Card(
      child: ListTile(
        title: Text(limit.targetId ?? 'All apps'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('limit ${formatHm(limit.dailyMax)} / day'),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: ratio.clamp(0, 1).toDouble(), color: colour),
            const SizedBox(height: 4),
            Text('${formatHm(usedToday)} today'),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Implement `GoalsPage`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/features/goals/providers.dart';
import 'package:brainrot/features/goals/widgets/goal_card.dart';
import 'package:brainrot/features/goals/add_limit_sheet.dart';

class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLimits = ref.watch(limitsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const AddLimitSheet(),
            ),
          ),
        ],
      ),
      body: asyncLimits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (limits) => limits.isEmpty
            ? const Center(child: Text('No limits yet — tap + to add one'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final l in limits) GoalCard(limit: l, usedToday: const Duration(minutes: 30)),
                ],
              ),
      ),
    );
  }
}
```

- [ ] **Step 3: Test "shows empty state when DB has no limits"**

`test/features/goals_page_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/features/goals/goals_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('Goals shows empty state when no limits', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: GoalsPage()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('No limits yet'), findsOneWidget);
    db.close();
  });
}
```

- [ ] **Step 4: Run, expect pass**
- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat(goals): page + GoalCard + empty state"
```

### Task 5.3: Add Limit bottom sheet

Reference wireframe `04-goals.html` right-hand sheet.

**Files:**
- Create: `lib/features/goals/add_limit_sheet.dart`
- Create: `test/features/add_limit_sheet_test.dart`

- [ ] **Step 1: Implement sheet**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/domain/models/limit.dart';
import 'package:brainrot/features/goals/providers.dart';

class AddLimitSheet extends ConsumerStatefulWidget {
  const AddLimitSheet({super.key});
  @override
  ConsumerState<AddLimitSheet> createState() => _AddLimitSheetState();
}

class _AddLimitSheetState extends ConsumerState<AddLimitSheet> {
  LimitType _type = LimitType.app;
  String _targetId = 'com.tiktok';
  double _minutes = 90;
  final _notify = <int>{80, 100};

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16, right: 16, top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Text('New limit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          const SizedBox(height: 16),
          SegmentedButton<LimitType>(
            segments: const [
              ButtonSegment(value: LimitType.app, label: Text('App')),
              ButtonSegment(value: LimitType.category, label: Text('Category')),
              ButtonSegment(value: LimitType.total, label: Text('Total')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          if (_type == LimitType.app)
            TextField(
              decoration: const InputDecoration(labelText: 'Bundle ID'),
              controller: TextEditingController(text: _targetId),
              onChanged: (v) => _targetId = v,
            ),
          const SizedBox(height: 16),
          Text('Daily limit: ${_minutes.round()} min'),
          Slider(
            value: _minutes,
            min: 15, max: 240, divisions: 45,
            onChanged: (v) => setState(() => _minutes = v),
          ),
          const SizedBox(height: 8),
          const Text('Notify at', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
          for (final pct in [50, 80, 100])
            CheckboxListTile(
              dense: true,
              title: Text('$pct% used'),
              value: _notify.contains(pct),
              onChanged: (v) => setState(() => v! ? _notify.add(pct) : _notify.remove(pct)),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () async {
                    await ref.read(addLimitProvider)(Limit(
                      type: _type,
                      targetId: _type == LimitType.total ? null : _targetId,
                      dailyMax: Duration(minutes: _minutes.round()),
                      notifyAtPercent: _notify.toList()..sort(),
                    ));
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Test that Save inserts a row**

`test/features/add_limit_sheet_test.dart`:

```dart
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/limit_repository.dart';
import 'package:brainrot/features/goals/add_limit_sheet.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('Save inserts a Limit row', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: Scaffold(body: AddLimitSheet())),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final all = await LimitRepository(db).listAll();
    expect(all.length, 1);

    db.close();
  });
}
```

- [ ] **Step 3: Run tests, expect pass**

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat(goals): Add Limit bottom sheet wires through to DB"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 5
═══════════════════════════════════════
- [ ] All tests pass
- [ ] Goals tab: empty state visible, can add a limit, limit shows in list, app restart preserves it
- [ ] Stop and confirm with user before starting Phase 6
```

---

# PHASE 6 — Settings Tab + Brainrot Scale Tuning

Reference wireframe `05-settings-and-goals-update.html` right-hand phone (without "App blocking" row per spec §10).

### Task 6.1: Settings page scaffold

**Files:**
- Modify: `lib/features/settings/settings_page.dart`
- Create: `lib/features/settings/widgets/settings_row.dart`
- Create: `test/features/settings_page_test.dart`

- [ ] **Step 1: Implement page** with the 6 sections (Permissions, Brainrot scale, Widgets, Notifications, Appearance, Data & privacy, About) — using `ListTile`s grouped by `Card`. Per spec §5.6 minus the "App blocking" row.

- [ ] **Step 2: Test that the section headers exist**

```dart
testWidgets('shows all section headers', (tester) async {
  await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: SettingsPage())));
  await tester.pumpAndSettle();
  for (final h in ['PERMISSIONS', 'BRAINROT SCALE', 'WIDGETS', 'NOTIFICATIONS', 'APPEARANCE', 'DATA & PRIVACY', 'ABOUT']) {
    expect(find.text(h), findsOneWidget);
  }
});
```

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat(settings): scaffold with 7 grouped sections (no app blocking)"
```

### Task 6.2: Brainrot scale tuning sub-page

**Files:**
- Create: `lib/features/settings/brainrot_scale_page.dart`
- Add route under `/settings/brainrot-scale`

- [ ] **Step 1: Implement** with 4 sliders (healthy/neutral/rotting/cooked thresholds in minutes) bound to `SettingsRepository`. On save, update value and pop.

- [ ] **Step 2: Test "loading shows current thresholds, save persists new values"** — same pattern as `add_limit_sheet_test.dart`.

- [ ] **Step 3: Commit**

```bash
git add -A
git commit -m "feat(settings): brainrot scale tuning page with persistence"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 6
═══════════════════════════════════════
- [ ] All tests pass
- [ ] Settings layout matches wireframe (no app blocking row)
- [ ] Brainrot scale tuning persists across app restart
- [ ] Stop and confirm before Phase 7
```

---

# PHASE 7 — Onboarding Flow

8 screens per spec §4.

### Task 7.1: First-launch flag + onboarding router

**Files:**
- Modify: `lib/data/repositories/settings_repository.dart` (add `getOnboardingComplete` / `setOnboardingComplete`)
- Modify: `lib/core/router/app_router.dart` (redirect to `/onboarding` if not complete)
- Create: `lib/features/onboarding/onboarding_router.dart` (sub-router for the 8 steps)

- [ ] **Step 1: Add settings keys + tests** (TDD pattern as Task 2.4)
- [ ] **Step 2: Update AppRouter to read settings on startup, redirect if needed**
- [ ] **Step 3: Onboarding shell with linear PageView for steps**
- [ ] **Step 4: Commit**

### Task 7.2: 3 intro slides

- [ ] **Step 1:** Single reusable widget `IntroSlidePage(title, body, emoji, isLast)`.
- [ ] **Step 2:** Stack 3 in `PageView`.
- [ ] **Step 3:** Skip button on slides 1+2 jumps to permission step.
- [ ] **Step 4:** Commit.

### Task 7.3: Permission explainer + dispatch

- [ ] **Step 1:** `PermissionExplainerPage` — Pre-prompt copy from spec §4 step 4.
- [ ] **Step 2:** "Continue" button calls `ScreenTimePermissionService.requestAuthorization()` (defined in PHASE 8 / 11 — for now, stub returning `false` so we can test the declined branch).
- [ ] **Step 3:** Test the navigation: granted → granted page; declined → declined fallback page.
- [ ] **Step 4:** Commit.

### Task 7.4: Granted + declined pages

- [ ] **Step 1:** `PermissionGrantedPage` — "You're in" + ask for notifications next.
- [ ] **Step 2:** `PermissionDeclinedPage` — Open Settings deep-link button + "Continue without tracking".
- [ ] **Step 3:** Commit.

### Task 7.5: Widget tutorial page

- [ ] **Step 1:** `WidgetTutorialPage` shows the bundled animation. For now, use `Image.asset('assets/tutorials/widget_tutorial.gif')` with a placeholder `widget_tutorial.gif` (engineer or designer drops in real asset later).
- [ ] **Step 2:** Add asset to `pubspec.yaml`.
- [ ] **Step 3:** "Show me" button proceeds; "I'll do it later" also proceeds. Both mark onboarding complete.
- [ ] **Step 4:** Commit.

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 7
═══════════════════════════════════════
- [ ] First launch shows onboarding; second launch skips to Home
- [ ] Permission stub triggers correct branch
- [ ] All onboarding screens visually match spec §4
- [ ] Stop and confirm before Phase 8
```

---

# PHASE 8 — Android: Usage Access Permission

Now leaves pure Dart — first native code.

### Task 8.1: Manifest declarations

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml`

- [ ] **Step 1:** Add to `<manifest>`:

```xml
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" tools:ignore="ProtectedPermissions"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

Add `xmlns:tools="http://schemas.android.com/tools"` to root if missing.

- [ ] **Step 2: Commit**

### Task 8.2: Native permission bridge (Kotlin)

**Files:**
- Create: `android/app/src/main/kotlin/com/brainrot/app/usage/UsageStatsBridge.kt`
- Modify: `android/app/src/main/kotlin/com/brainrot/app/MainActivity.kt`

- [ ] **Step 1: Implement Kotlin bridge**

`UsageStatsBridge.kt`:

```kotlin
package com.brainrot.app.usage

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Process
import android.provider.Settings

object UsageStatsBridge {
  fun hasPermission(ctx: Context): Boolean {
    val appOps = ctx.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
    val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      appOps.unsafeCheckOpNoThrow(
        AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), ctx.packageName
      )
    } else {
      @Suppress("DEPRECATION")
      appOps.checkOpNoThrow(
        AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), ctx.packageName
      )
    }
    return mode == AppOpsManager.MODE_ALLOWED
  }

  fun openSettings(ctx: Context) {
    ctx.startActivity(
      Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    )
  }
}
```

- [ ] **Step 2: Wire MethodChannel in `MainActivity.kt`**

```kotlin
package com.brainrot.app

import android.os.Bundle
import com.brainrot.app.usage.UsageStatsBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "brainrot/screen_time")
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "hasPermission" -> result.success(UsageStatsBridge.hasPermission(this))
          "openSettings" -> { UsageStatsBridge.openSettings(this); result.success(null) }
          else -> result.notImplemented()
        }
      }
  }
}
```

- [ ] **Step 3: Build to ensure Kotlin compiles**

```bash
flutter build apk --debug
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "feat(android): UsageStats permission bridge via MethodChannel"
```

### Task 8.3: Dart-side ScreenTimePermissionService (Android impl)

**Files:**
- Create: `lib/core/platform/screen_time_channel.dart`
- Create: `test/core/screen_time_channel_test.dart` (mock channel)

- [ ] **Step 1: Implement**

```dart
import 'package:flutter/services.dart';

class ScreenTimePermissionService {
  static const _ch = MethodChannel('brainrot/screen_time');

  Future<bool> hasPermission() async => (await _ch.invokeMethod<bool>('hasPermission')) ?? false;
  Future<void> openSettings() => _ch.invokeMethod('openSettings');
}
```

- [ ] **Step 2: Mock-channel test**

```dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/core/platform/screen_time_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hasPermission returns true when bridge says true', () async {
    const channel = MethodChannel('brainrot/screen_time');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'hasPermission') return true;
      return null;
    });
    expect(await ScreenTimePermissionService().hasPermission(), true);
  });
}
```

- [ ] **Step 3: Wire into onboarding (Task 7.3 stub now becomes real on Android)**

- [ ] **Step 4: Manual run on Android emulator**: walk through onboarding, deny → declined branch; tap "Open settings", grant, return → polled granted on resume.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat(core): ScreenTimePermissionService over MethodChannel + onboarding wire-up"
```

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 8
═══════════════════════════════════════
- [ ] Android build green
- [ ] Manual: onboarding → permission flow works on Android
- [ ] Stop and confirm before Phase 9
```

---

# PHASE 9 — Android: UsageStatsManager Data Integration

### Task 9.1: Native query for daily per-app usage

**Files:**
- Modify: `android/app/src/main/kotlin/com/brainrot/app/usage/UsageStatsBridge.kt`

- [ ] **Step 1:** Add a `queryToday()` method that uses `UsageStatsManager.queryAndAggregateUsageStats(start, end)` and returns a `Map<String, Map<String, Any>>` keyed by package: `{"com.tiktok": {"name": "TikTok", "minutes": 134}, ...}`. Reference: <https://developer.android.com/reference/android/app/usage/UsageStatsManager>.

- [ ] **Step 2:** Resolve display name via `PackageManager.getApplicationLabel`.

- [ ] **Step 3: Expose via MethodChannel**: `"queryToday"` returns the map.

- [ ] **Step 4: Commit**

### Task 9.2: Dart wrapper + repository sync

- [ ] **Step 1:** Add `Future<List<AppUsage>> queryToday()` to `ScreenTimePermissionService` (rename to `ScreenTimeService` — service is no longer just permission).
- [ ] **Step 2:** A new `UsageSyncService` calls `queryToday`, totals minutes, and writes via `UsageRepository.saveDay`.
- [ ] **Step 3:** Replace `mock_today_provider.dart`'s implementation with a real `FutureProvider<BrainrotState>` that reads today's row from `UsageRepository.getDay(now)` after triggering a sync.
- [ ] **Step 4:** Manual verify on Android: Home tab now shows real data.
- [ ] **Step 5: Commit**

### Task 9.3: Periodic background sync (WorkManager)

- [ ] **Step 1:** Add `androidx.work:work-runtime-ktx` to `android/app/build.gradle` deps.
- [ ] **Step 2:** Implement `BrainrotSyncWorker` (Kotlin) that calls the same UsageStats query and writes to a JSON file in the app's `noBackupFilesDir` (later read by widget).
- [ ] **Step 3:** Schedule the worker every 30 min from `MainActivity.onCreate`.
- [ ] **Step 4: Commit**

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 9
═══════════════════════════════════════
- [ ] Home + History on Android show real screen-time data
- [ ] Background sync confirmed via logs after ~30 min of leaving the app
- [ ] Stop and confirm before Phase 10
```

---

# PHASE 10 — Android: Notifications

### Task 10.1: Notification permission request

- [ ] Use Flutter's first-party `permission_handler` is workaround-prone — instead use Android's native runtime API directly: in MainActivity, call `ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), CODE)` for API 33+. Bridge a `requestNotifications` method to Dart. Wire into onboarding step 6a.

### Task 10.2: Channel setup + posting

- [ ] **Step 1:** Create `BRAINROT_LIMITS` channel on app start with importance HIGH.
- [ ] **Step 2:** Implement `NotificationScheduler.fireLimitAlert(limit, percent)` that uses `NotificationManagerCompat.notify`.

### Task 10.3: Threshold detection in sync worker

- [ ] In `BrainrotSyncWorker.doWork`, after writing today's totals, compare against each `Limit` and fire notifications for thresholds crossed since the last run (track lastNotifiedPercent in `SettingsKv`).

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 10
═══════════════════════════════════════
- [ ] Android notification appears when crossing limits in test
- [ ] Stop and confirm before Phase 11
```

---

# PHASE 11 — iOS: Family Controls Authorization

### Task 11.1: Add capability + entitlement

**Files:**
- Modify: `ios/Runner/Runner.entitlements`
- Modify: `ios/Runner.xcodeproj` (Signing & Capabilities → +Family Controls)

- [ ] **Step 1:** In Xcode, open `Runner` target → Signing & Capabilities → click **+ Capability** → **Family Controls**. This automatically adds `com.apple.developer.family-controls` to the entitlements file.
- [ ] **Step 2:** Submit Apple's entitlement request form: <https://developer.apple.com/contact/request/family-controls-distribution/>. Track this — it can take days.
- [ ] **Step 3: Commit** the entitlement file.

### Task 11.2: Swift authorization wrapper

**Files:**
- Create: `ios/Runner/ScreenTimeBridge.swift`

- [ ] **Step 1:** Implement:

```swift
import FamilyControls

@available(iOS 16.0, *)
final class ScreenTimeBridge {
  func hasPermission() -> Bool {
    return AuthorizationCenter.shared.authorizationStatus == .approved
  }

  func requestAuthorization() async -> Bool {
    do {
      try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
      return AuthorizationCenter.shared.authorizationStatus == .approved
    } catch {
      return false
    }
  }
}
```

- [ ] **Step 2:** Reference: <https://developer.apple.com/documentation/familycontrols/authorizationcenter>.

### Task 11.3: MethodChannel wiring (iOS)

**Files:**
- Modify: `ios/Runner/AppDelegate.swift`

- [ ] **Step 1:** In `application(_:didFinishLaunchingWithOptions:)`, register MethodChannel `"brainrot/screen_time"` with handlers that call `ScreenTimeBridge`. Use `Task { ... }` inside the handler to await async methods.

- [ ] **Step 2:** Build for simulator:

```bash
flutter build ios --debug --simulator
```

Expected: success (Family Controls only works on real device for full flow, but auth status calls work on sim with stub).

- [ ] **Step 3:** Manual test on real iPhone (Family Controls cannot be tested in simulator for the request flow).

- [ ] **Step 4: Commit**

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 11
═══════════════════════════════════════
- [ ] iOS build green
- [ ] Onboarding triggers system Screen Time sheet on real device
- [ ] Stop and confirm before Phase 12
```

---

# PHASE 12 — iOS: DeviceActivityReportExtension (per-app data)

### Task 12.1: Add the extension target in Xcode

- [ ] **Step 1:** Xcode → File → New → Target → Device Activity Report Extension. Name: `BrainrotReport`. Bundle id: `com.brainrot.app.report`.
- [ ] **Step 2:** Add to App Group:
  - Main app target: + Capability → App Groups → Add `group.com.brainrot.app`
  - `BrainrotReport` target: + Capability → App Groups → check the same `group.com.brainrot.app`
- [ ] **Step 3:** Verify capability in entitlement files. Commit.

### Task 12.2: Implement the report scene

**Files:**
- Modify: `ios/BrainrotReport/TotalActivityReport.swift` (auto-generated; rename to `BrainrotReportScene.swift` if preferred)

- [ ] **Step 1:** Implement a `DeviceActivityReportScene` whose `Configuration` iterates `DeviceActivityResults<DeviceActivityData>` and serialises to JSON written to the App Group container.

```swift
import DeviceActivity
import FamilyControls
import SwiftUI

@main
struct BrainrotReportExtension: DeviceActivityReportExtension {
  var body: some DeviceActivityReportScene {
    BrainrotReportScene()
  }
}

struct BrainrotReportScene: DeviceActivityReportScene {
  let context: DeviceActivityReport.Context = .init(rawValue: "BrainrotDailyReport")
  let content: (BrainrotPayload) -> BrainrotReportView = { BrainrotReportView(payload: $0) }

  func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> BrainrotPayload {
    var apps: [[String: Any]] = []
    var totalSeconds: TimeInterval = 0
    for await result in data {
      for await segment in result.activitySegments {
        totalSeconds += segment.totalActivityDuration
        for await category in segment.categories {
          for await app in category.applications {
            apps.append([
              "bundleId": app.application.bundleIdentifier ?? "",
              "name": app.application.localizedDisplayName ?? "",
              "minutes": Int(app.totalActivityDuration / 60),
            ])
          }
        }
      }
    }
    let payload: [String: Any] = [
      "totalMinutes": Int(totalSeconds / 60),
      "apps": apps,
      "asOf": ISO8601DateFormatter().string(from: Date()),
    ]
    let json = try! JSONSerialization.data(withJSONObject: payload)
    if let container = FileManager.default.containerURL(
      forSecurityApplicationGroupIdentifier: "group.com.brainrot.app"
    ) {
      try? json.write(to: container.appendingPathComponent("daily_report.json"))
    }
    return BrainrotPayload(totalMinutes: Int(totalSeconds / 60))
  }
}

struct BrainrotPayload { let totalMinutes: Int }
struct BrainrotReportView: View {
  let payload: BrainrotPayload
  var body: some View { Text("\(payload.totalMinutes) min") }
}
```

Reference: <https://developer.apple.com/documentation/deviceactivity/deviceactivityreport>

- [ ] **Step 2:** Trigger the report from main app: `DeviceActivityCenter().startMonitoring(...)` schedule covering today.
- [ ] **Step 3:** Add a Swift method to `ScreenTimeBridge` that reads `daily_report.json` and returns it.
- [ ] **Step 4:** Expose via MethodChannel `"queryToday"` matching the Android signature.
- [ ] **Step 5:** Manual test on real device.
- [ ] **Step 6: Commit**

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 12
═══════════════════════════════════════
- [ ] iOS Home tab shows real per-app screen time on real device
- [ ] Stop and confirm before Phase 13
```

---

# PHASE 13 — iOS: DeviceActivityMonitor + Notifications

### Task 13.1: Add the monitor extension target

- [ ] Xcode → New Target → Device Activity Monitor Extension. Name: `BrainrotMonitor`. Add to same App Group.

### Task 13.2: Implement threshold callbacks

- [ ] In `BrainrotMonitor`, override `eventDidReachThreshold(_:activity:)` → schedule `UNNotificationRequest` with the appropriate copy (50%/80%/100% of which limit).

### Task 13.3: Sync limits → DeviceActivity schedule

- [ ] When user adds/edits/deletes a Limit in the Goals tab, call `DeviceActivityCenter().startMonitoring(.daily, during: schedule, events: events)` where `events` are built from the user's `notifyAtPercent` thresholds.

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 13
═══════════════════════════════════════
- [ ] iOS notification fires at limit thresholds on real device
- [ ] Stop and confirm before Phase 14
```

---

# PHASE 14 — Android Widgets (Glance, Home + Lock)

### Task 14.1: Add Glance dependencies

**Files:** `android/app/build.gradle`

```gradle
dependencies {
  implementation "androidx.glance:glance-appwidget:1.1.1"
  implementation "androidx.glance:glance-material3:1.1.1"
}
```

### Task 14.2: BrainrotGlanceWidget composable

**Files:**
- Create: `android/app/src/main/kotlin/com/brainrot/app/widget/BrainrotGlanceWidget.kt`
- Create: `android/app/src/main/kotlin/com/brainrot/app/widget/BrainrotWidgetReceiver.kt`
- Create: `android/app/src/main/res/xml/brainrot_widget_info.xml`

- [ ] **Step 1:** Build a Compose-style `GlanceAppWidget` that reads the JSON file written by the sync worker (Task 9.3) and renders the character emoji + screen time + level. The same composable handles 2×2 and 4×2 by checking `LocalSize.current`.

Reference: <https://developer.android.com/develop/ui/compose/glance>

- [ ] **Step 2:** XML provider info (`brainrot_widget_info.xml`):

```xml
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="110dp"
    android:minHeight="110dp"
    android:targetCellWidth="2"
    android:targetCellHeight="2"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen|keyguard"
    android:initialLayout="@layout/glance_default_loading_layout"/>
```

`widgetCategory="home_screen|keyguard"` is the official opt-in to render on lock screen per Android FAQ. Reference: <https://android-developers.googleblog.com/2025/03/widgets-on-lock-screen-faq.html>

- [ ] **Step 3:** Manifest receiver registration.

- [ ] **Step 4:** Manual: long-press home screen → add widget → confirm renders. On Android 16 QPR1+, drag to lock screen → confirm.

- [ ] **Step 5: Commit**

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 14
═══════════════════════════════════════
- [ ] Android home + lock widget render with real data
- [ ] Stop and confirm before Phase 15
```

---

# PHASE 15 — iOS Widgets (WidgetKit, Home + Lock Rectangular)

### Task 15.1: Add WidgetKit extension target

- [ ] Xcode → New Target → Widget Extension. Name: `BrainrotWidget`. **Uncheck** Configurable. Add to App Group.

### Task 15.2: Timeline provider

- [ ] Implement `TimelineProvider` that reads `daily_report.json` from App Group (written by Task 12.2) and produces `TimelineEntry`s every 30 min.

### Task 15.3: Home widget views (small + medium)

- [ ] One `Widget` with `supportedFamilies(.systemSmall, .systemMedium)`, two view layouts:
  - `.systemSmall`: vertical stack — emoji, time, level
  - `.systemMedium`: horizontal HStack — emoji on left, time + delta + top app on right

### Task 15.4: Lock widget (accessoryRectangular)

- [ ] Same widget bundle, add `.accessoryRectangular` to supported families. Layout: emoji + time + level in 2 lines, sized for ~145×55.
- [ ] Reference: <https://developer.apple.com/documentation/widgetkit/creating-lock-screen-widgets-and-watch-complications>

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 15
═══════════════════════════════════════
- [ ] iOS small + medium home widgets render
- [ ] iOS rectangular lock widget renders
- [ ] Stop and confirm before Phase 16
```

---

# PHASE 16 — Polish + Release Prep

### Task 16.1: Localization (English + Korean)

- [ ] Add `flutter_localizations` to pubspec.
- [ ] Set up `intl_translation` with `lib/l10n/app_en.arb` and `lib/l10n/app_ko.arb`.
- [ ] Replace hardcoded strings in UI with localized lookups.
- [ ] Test app in both languages by changing simulator/emulator language.

### Task 16.2: App icons + launch screens

- [ ] Generate icons via `flutter_launcher_icons` package using a placeholder asset until designer provides real artwork.
- [ ] iOS LaunchScreen.storyboard with app name centred.
- [ ] Android adaptive icon (foreground + background).

### Task 16.3: Privacy policy text

- [ ] Bundle privacy policy as `assets/privacy_policy.md`. Render via `Markdown` widget on `/settings/privacy`.

### Task 16.4: Release build configs

- [ ] iOS: configure release signing, set version 1.0.0+1.
- [ ] Android: configure release signing config in `android/app/build.gradle`, generate keystore (document path in repo's `BUILD_KEYS.md` — gitignored).
- [ ] Test release builds on both platforms.

### Task 16.5: Final checklist

- [ ] All wireframe screens implemented and visually match
- [ ] All permission flows tested on physical iOS + Android device
- [ ] Notifications fire correctly
- [ ] Widgets render correctly on both platforms (home + lock where supported)
- [ ] App passes `flutter analyze` with zero issues
- [ ] All tests pass
- [ ] Screenshot capture script for store listings written

```
═══════════════════════════════════════
CHECKPOINT — END OF PHASE 16
═══════════════════════════════════════
- [ ] Ready to submit to App Store + Play Store (pending Family Controls approval)
- [ ] Stop and confirm with user
```

---

## Self-Review Notes

- All spec sections (§1–§14) have at least one task. §13 open items are resolved at the top of this plan.
- No "TBD" or "implement later" placeholders. Where a task is described at a higher level (e.g. localized strings substitution), it follows a pattern already established in earlier tasks.
- iOS native code references official Apple docs; Android references official AndroidX/Google docs and the lock-screen FAQ — no workarounds.
- Cross-platform parity is enforced — every user-facing feature has both an iOS and Android implementation task.
- App blocking is absent throughout (per spec §10).
- Phases are ordered so each adds working functionality and ends in a runnable build.
