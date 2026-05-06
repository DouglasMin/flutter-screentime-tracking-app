# Brainrot Tracker — Design Spec

**Date:** 2026-05-04
**Status:** Draft (post-brainstorm, pre-implementation plan)
**Stack:** Flutter (iOS + Android), no backend, no accounts

---

## 1. Overview

A cross-platform mobile app that tracks daily phone screen time and visualizes the user's "brain-rottness" through a character. The character's emotional state changes based on how much screen time the user accumulates. Users see this character on the main app, on home-screen widgets, and on lock-screen widgets — making the cost of doomscrolling visible at a glance.

**Core loop:**
1. App reads daily screen-time data from the OS (per-app + total)
2. Maps total time → one of 5 brainrot levels → an emoji/character state
3. Renders character on Home tab + 4 widget surfaces (home + lock, both platforms)
4. User sets manual limits → notifications fire at thresholds
5. Over time, History tab shows trend + per-app breakdown

**Non-goals (v1):**
- No app blocking (notifications only — see §10)
- No accounts, login, server, or social features
- No achievements/streaks tab (a small streak chip on Home is the only gamification)
- No iOS-only or Android-only features (cross-platform parity is a hard requirement)

---

## 2. Brainrot Scale (state model)

5 ordinal levels. Total daily screen time → level. Default thresholds (user-tunable in Settings):

| Level | Name     | Emoji (placeholder) | Default range  |
|-------|----------|---------------------|----------------|
| 0     | Sharp    | 🤩                   | < 1h           |
| 1     | Healthy  | 😊                   | 1h – 3h        |
| 2     | Neutral  | 😐                   | 3h – 5h        |
| 3     | Rotting  | 😩                   | 5h – 8h        |
| 4     | Cooked   | 🤯                   | 8h+            |

**Note:** Emojis are placeholders. User will design the actual character art separately. Code refers to states by name (`BrainrotLevel.cooked`), not by emoji literal — swapping in real art later is a render-only change.

**Optional study offset:** Settings toggle "Use study time in calc" subtracts study time from screen time before mapping to level. Off by default.

---

## 3. Sitemap

```
[ Splash ]
   ↓
[ Onboarding · 3 intro slides ]   (skippable)
   ↓
[ Permission · pre-prompt + system sheet + granted/declined branches ]
   ↓
[ Widget tutorial · bundled animation ]
   ↓
┌──────────── MAIN APP (bottom tab nav) ────────────┐
│  🏠 Home   📊 History   🎯 Goals   ⚙️ Settings    │
└────────────────────────────────────────────────────┘

WIDGETS (live outside the app)
   ├── iOS Home Screen   · 2×2 small, 4×2 medium
   ├── iOS Lock Screen   · rectangular only
   ├── Android Home      · 2×2 + 4×2 (Glance, dynamic resize)
   └── Android Lock      · 4×3 (Android 16 QPR1+, same Glance code)
```

---

## 4. Onboarding flow

### Phase 7 (current) — notification permission only

The Phase 7 onboarding asks only for the notification permission, because that
is the only platform permission with a real native implementation in this
phase. The Screen Time / Family Controls flow is deferred until Phase 11 lands
the Apple Family Controls entitlement and the native `AuthorizationCenter`
integration; routing it through onboarding while it is a stub creates a
confusing dead-end (the page describes a permission the app cannot yet ask for,
and gates the only working permission behind a stub that always denies).

| # | Screen              | Purpose |
|---|---------------------|---------|
| 1 | Intro slide 1       | "Your brain on screens" — value prop |
| 2 | Intro slide 2       | How it works — character reacts to phone time |
| 3 | Intro slide 3       | Privacy — data stays on device |
| 4 | Notification prompt | Single explainer + Continue → `UNUserNotificationCenter.requestAuthorization`. "Maybe later" skips the system sheet but still proceeds. |
| 5 | Widget tutorial     | Bundled animation showing the long-press → + → add gesture per platform |
| 6 | Enter app           | "All set" → Home tab |

### Phase 11 (later) — Screen Time pre-prompt inserted

When Phase 11 ships the iOS Family Controls native integration, a Screen Time
pre-prompt page (and its declined fallback) is inserted before the notification
prompt. The Phase 11 flow becomes: intro slides → Screen Time pre-prompt →
system sheet → granted/declined branch → notification prompt → widget tutorial.
The dormant `PermissionExplainerPage` and `PermissionDeclinedPage` source files
remain in the codebase for Phase 11 to re-route. Once routing is restored, both
pages need their copy aligned with the actual flow (e.g. the explainer should
mention that two prompts are coming).

**Removed from onboarding** (deferred to manual action from main tabs):
- Pick study target
- Pick first app limit

---

## 5. Main app screens

### 5.1 Home tab — "Hero" layout

Character is the dominant visual. Glance-and-go.

- **Top bar:** "Today · Mon May 4" · streak chip (🔥 7d) · `+` icon (opens Add Limit sheet)
- **Hero:** big character emoji centered (~110px) + level chip (`LEVEL 3 · ROTTING`)
- **Big number:** today's total screen time (e.g. `5h 23m`) + sub-label
- **Delta:** `▲ 47m vs yesterday` (red if up, green if down)
- **Top apps section:** 3-row list with app icon, name, time
- **Bottom:** tab nav (Home active)

### 5.2 History tab

- **Top bar:** "History" · ⋯ overflow
- **Range pills:** Day | Week | Month
- **Chart card:**
  - Period header + total + week-over-week delta
  - Line chart with shaded fill, dashed goal reference line
  - Points colored by goal status (red = over, blue = under)
  - Stats grid: Daily avg / Peak / Days under goal
- **Top apps card:** scrollable list, tap row → app detail
- **Tab nav** (History active)

### 5.3 App detail (push from History)

- **Header:** back arrow · app name · ⋯ overflow
- **Hero card:** app icon emoji + name + category + rank
- **Range pills:** Day | Week | Month
- **Chart card:** same shape as History but for one app, with "limit" reference line
- **Stats grid:** Daily avg / Peak / Sessions
- **Recent sessions list:** last 5 sessions with timestamp + duration
- **Add limit suggestion card:** "You averaged 2h. Cap at 1h 30m?" with action button

### 5.4 Goals tab

Sections:
1. **Study target** — single card with progress bar, "Xm to go"
2. **App limits** — list of cards, each with progress bar + status pill (ok/warn/over)
3. **Category limits** — same shape, scoped to social/games/video
4. **+ Add another limit** — empty card (also via top-right `+`)

### 5.5 Add Limit sheet (modal bottom sheet)

- Type segmented control: App | Category | Total
- Pick app/category row (tappable)
- Daily limit slider (15m → 4h, defaulting to current avg − 25%)
- Notification thresholds: 50% (off by default) / 80% (on) / 100% (on) toggles
- Cancel / Save buttons

**No "block app" toggle.** v1 is notifications-only on both platforms (see §10).

### 5.6 Settings tab

7 grouped list sections:

1. **Permissions** — Screen Time access · Notifications · (no App blocking row)
2. **Brainrot scale** — Hour thresholds · Use study time in calc toggle
3. **Widgets** — Add to home / Add to lock / Replay tutorial
4. **Notifications** — Limit alerts · Quiet hours · Daily summary time
5. **Appearance** — Theme · Language
6. **Data & privacy** — Export · Delete all · Privacy policy
7. **About** — Version

---

## 6. Widgets (4 surfaces, all officially supported)

All four surfaces use only officially documented APIs.

### 6.1 iOS Home — 2 sizes

- **Small (2×2):** character emoji centered + screen time + level label (3-line stack)
- **Medium (4×2):** character on left + screen time / delta / top app on right
- API: WidgetKit, `WidgetFamily.systemSmall` and `.systemMedium`

### 6.2 iOS Lock — rectangular only

- **Rectangular:** character emoji + screen time + level (compact 2-line)
- API: WidgetKit, `WidgetFamily.accessoryRectangular`
- Circular and inline variants are NOT shipped in v1 (parity with Android, which has one lock size)

### 6.3 Android Home — 2 sizes

- **2×2** and **4×2** in the same Glance widget (dynamic resize)
- Layout matches iOS Home equivalents
- API: Jetpack Glance + AppWidget

### 6.4 Android Lock — 4×3

- Larger than iOS lock — fits character + screen time + delta + progress bar to a limit + top 2 apps
- Same Glance code as Home; system handles lock-vs-home rendering
- Available on Android 16 QPR1+ (late summer 2025). On older Android, the same widget shows in the picker but only renders on home; lock rendering activates automatically once the device upgrades.
- Activity launches must declare `android:showWhenLocked="true"` or trigger device auth
- Reference: https://android-developers.googleblog.com/2025/03/widgets-on-lock-screen-faq.html

### 6.5 Widget update cadence

- iOS: WidgetKit timeline, system-determined (~15-30 min cycles)
- Android: PeriodicWorkRequest, ~1 hour
- Real-time updates not required — when user looks, value is fresh enough

---

## 7. Permissions

### 7.1 iOS — Family Controls / Screen Time API

- Frameworks: `FamilyControls`, `DeviceActivity`, `ManagedSettings`
- Entitlement: `com.apple.developer.family-controls` (must request from Apple, justify in App Review)
- Runtime auth: `AuthorizationCenter.shared.requestAuthorization(for: .individual)`
- Per-app data: accessible inside a `DeviceActivityReportExtension`. Extension exposes bundle identifier, localized app name, total duration, pickup count. Data crosses to main app via App Group shared container.
- Notifications: standard `UNUserNotificationCenter` request, asked after Screen Time grant

### 7.2 Android — Usage Access + Notifications

- `PACKAGE_USAGE_STATS` (special permission) → `Settings.ACTION_USAGE_ACCESS_SETTINGS` intent → user toggles "Brainrot" on
- `POST_NOTIFICATIONS` (Android 13+) standard runtime request
- Per-app data: `UsageStatsManager.queryUsageStats()` returns per-package foreground time

### 7.3 Permission UX

Pre-prompt screen explains in plain language before triggering system dialog. If declined, fallback screen shows what limited mode looks like and offers a deep-link back to Settings.

---

## 8. Architecture (high-level)

```
┌─────────────────────────────────────────────────┐
│              Flutter UI (Dart)                  │
│  Home · History · Goals · Settings · Onboarding │
└────────────┬────────────────────┬───────────────┘
             │                    │
   MethodChannel             MethodChannel
             │                    │
┌────────────▼─────┐    ┌─────────▼─────────────┐
│  iOS native       │    │  Android native       │
│  (Swift)          │    │  (Kotlin)             │
│                   │    │                       │
│  · FamilyControls │    │  · UsageStatsManager  │
│    auth           │    │    queries            │
│  · ManagedSettings│    │  · Notification ch.   │
│    (read state    │    │  · App-group eq via   │
│    only — no      │    │    SharedPreferences  │
│    shielding)     │    │  · Glance widget      │
│  · WidgetKit      │    │    (Home + Lock)      │
│  · DeviceActivity │    │                       │
│    Report ext     │    │                       │
│    → App Group    │    │                       │
└──────────────────┘    └──────────────────────┘

Local storage: Flutter (sqflite or hive) for goals, settings, history snapshots.
No backend. No network calls in v1.
```

**iOS targets/extensions in Xcode:**
- Main app (Flutter)
- Widget extension (WidgetKit, Home + Lock)
- DeviceActivityReportExtension (per-app usage aggregation)
- DeviceActivityMonitor extension (threshold callbacks for notifications)

**Android modules:**
- Main app (Flutter)
- Glance widget code in `:app` (Kotlin)
- WorkManager job for periodic widget refresh + notification scheduling

---

## 9. Data model (sketch)

```dart
class BrainrotState {
  final DateTime date;
  final Duration totalScreenTime;
  final List<AppUsage> topApps;
  final BrainrotLevel level;     // computed
}

class AppUsage {
  final String bundleId;          // iOS via extension+app-group, Android via UsageStats
  final String displayName;
  final Duration duration;
  final int sessionCount;
}

class Limit {
  final LimitType type;           // app | category | total
  final String? targetId;         // bundleId or category enum
  final Duration dailyMax;
  final List<int> notifyAtPercent;  // [50, 80, 100]
}

class StudyTarget {
  final Duration dailyMin;
  final bool offsetBrainrot;     // ties to Settings toggle
}
```

History is a rolling window of `BrainrotState` snapshots — last 90 days kept locally. Older days aggregated to weekly summary.

---

## 10. Notifications-only (no app blocking)

App blocking was considered and explicitly dropped before any implementation, for cross-platform parity:

- **iOS** has `ManagedSettings` for shielding apps — official, works.
- **Android** has no officially-documented third-party app-blocking API. (`DevicePolicyManager.setApplicationHidden` requires device owner; AccessibilityService overlays are workarounds and would violate the project's "official docs only" rule.)

Rather than ship blocking on iOS only, the feature is dropped on both platforms. v1 fires notifications at user-set thresholds (50/80/100%); behavior change is up to the user.

If Android ships an official block API in a future release, revisit.

---

## 11. Engineering constraints (project-wide rules)

- **Official docs only.** No "similar effect" workarounds for any feature. If an official API doesn't exist, drop or wait — never imitate.
- **Cross-platform parity.** Every user-facing feature must have an officially documented path on both iOS and Android. iOS-only or Android-only features are not allowed in v1.
- **No backend.** All data stays on device. No accounts, no server, no telemetry beyond crash reports.
- **No undocumented platform APIs, no private framework usage, no scraping, no overlay tricks.**

---

## 12. Out of scope for v1 (deferred / future)

- App blocking / shielding (see §10)
- Social: friends, leaderboards, sharing
- Accounts / login / cloud sync
- Achievements / streaks tab (small streak chip on Home is the only gamification)
- Web companion
- iOS large widget, iOS lock circular/inline variants, Android lock home shortcuts
- Custom character upload — character is a placeholder; user will design separately

---

## 13. Open items for the implementation plan

These are decisions that don't affect the design but the implementation plan will need to nail down:

1. State management library (Riverpod vs BLoC vs Provider) — decide in plan.
2. Local DB choice (sqflite vs hive vs drift) — decide in plan.
3. Exact iOS DeviceActivityReportExtension data export shape (JSON schema in App Group container).
4. Glance widget refresh schedule + battery-impact testing target.
5. Family Controls entitlement application timeline (App Review can take weeks).
6. Localization scope for v1 (English + Korean confirmed by Settings mockup; others TBD).

---

## 14. Wireframes reference

HTML mockups produced during brainstorm live in `.superpowers/brainstorm/42099-1777826123/content/`. **This spec is the source of truth where it disagrees with a mockup** — several mockups were drafted before late-stage decisions and not redrawn.

| File | Use for | Caveats |
|---|---|---|
| `00-overview.html` | Sitemap + state→emoji mapping | — |
| `01-onboarding-v2.html` | Onboarding flow shape, screens 1–6, 9, 10 | Setup screens 7–8 dropped per §4 |
| `02-home.html` | Variant A (Hero) is the chosen Home | Variant B can be ignored |
| `03-history-v2.html` | History layout (line chart, no brain-strip) | — |
| `04-goals.html` | Goals list + Add Limit sheet | Block toggle dropped per §10 |
| `05-settings-and-goals-update.html` | Settings list grouping | "App blocking" permission row dropped per §10 |
| `06-widgets.html` | Widget visual style and content | Only 2×2/4×2 home + iOS rectangular lock + Android 4×3 lock are in scope per §6; other variants in this file are out |
