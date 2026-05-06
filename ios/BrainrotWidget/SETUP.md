# BrainrotWidget — Xcode Target Setup

The Swift sources, `Info.plist`, and `.entitlements` are already in this folder.
Xcode just needs to learn about them as a Widget Extension target. This is a
manual step (project.pbxproj is too fragile to script reliably).

## One-time setup

1. Open the workspace:
   ```bash
   open ios/Runner.xcworkspace
   ```
2. **File → New → Target…**
3. Pick **iOS → Widget Extension** → Next.
4. Fill the form:
   - **Product Name:** `BrainrotWidget`
   - **Bundle Identifier:** `com.brainrot.brainrot.BrainrotWidget`
     (auto-derived from Runner's bundle id; let Xcode prefill)
   - **Include Configuration Intent:** **uncheck** (we use `StaticConfiguration`)
   - **Project:** Runner
   - **Embed in Application:** Runner
5. Finish. Xcode will scaffold a new target and create files inside
   `ios/BrainrotWidget/` that conflict with the ones already there.
6. Replace the scaffolded `BrainrotWidget.swift` content with the version
   already in this folder (or simply delete the scaffolded file and re-add
   our `BrainrotWidget.swift` to the target via the file inspector's
   *Target Membership* checkbox).
7. Same for `Info.plist` — keep the version already in this folder.
8. Add `BrainrotWidget.entitlements` to the target:
   - Select target **BrainrotWidget** → **Build Settings** → search
     "Code Signing Entitlements" → set Debug + Release to
     `BrainrotWidget/BrainrotWidget.entitlements`.
9. **Signing & Capabilities** for both Runner and BrainrotWidget targets:
   set Team to your Apple ID Personal Team.
10. Set **Deployment Target** of BrainrotWidget to **iOS 16.0** (matches Runner).

## Verify

Build for simulator:
```bash
flutter build ios --debug --simulator
```
Both Runner and BrainrotWidget targets should compile.

Run on device or simulator, then long-press the home screen → **+** → search
"Brainrot" → choose Small (2×2) or Medium (4×2). Lock screen widget appears
under the **Lock Screen** tab in the widget gallery.

## What's next

- Phase 12: implement `DeviceActivityReportExtension` and write
  `daily_report.json` into the App Group container.
- Replace the hardcoded `BrainrotEntry.mock` in the provider with a JSON
  read from `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.brainrot.app")`.
- Activate the App Group capability on both targets (currently entitlement
  file declares it but Xcode capability needs to be turned on).
