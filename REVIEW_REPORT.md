# MindJournal AI — Quality Audit & Fix Report
**Version:** 1.1.0 (Build 2)  
**Date:** 2026-04-27  
**Auditor:** Senior Apple Platform Engineer + Senior iOS Designer

---

## Executive Summary

A full engineering and design audit of MindJournal AI was completed. **12 issues** were identified and fixed across security, correctness, accessibility, UX, and App Store quality. The build compiles with 0 errors, all 5 tests pass, and v1.1.0 is live on TestFlight.

---

## 🔧 Engineering Fixes

### 1. API Key Security — Keychain (Critical)
**Issue:** OpenAI API key was stored in `UserDefaults` via `@AppStorage("openAIKey")`, readable by any process on the device.  
**Fix:** Created `KeychainService.swift` (Security framework) that stores the key with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. Added a one-time migration in `MindJournalAIApp.init()` to move any existing key from UserDefaults → Keychain. `SettingsView` now reads/writes Keychain directly.

### 2. Force Unwrap Removed (High)
**Issue:** `PersistenceController.swift` line 17: `container.persistentStoreDescriptions.first!` — crashes if the array is empty.  
**Fix:** Changed to optional binding (`if let desc = container.persistentStoreDescriptions.first`).

### 3. Core Data Save Error Handling (Medium)
**Issue:** `saveEntry()` used `try? context.save()` — silently discarded save errors.  
**Fix:** `saveEntry()` now throws, and `submitEntry()` properly propagates the error to the `error` `@Published` property shown in the UI.

### 4. Streak Calculation Bug (High)
**Issue:** The streak counter broke when a user had multiple entries on the same calendar day. After matching today, it moved `day` to yesterday; the next entry for today would then be `< day`, triggering a `break`.  
**Fix:** Rewrote to collect all distinct `startOfDay` dates into a `Set<Date>`, then walk backwards from today counting consecutive matches.

### 5. Daily Notification Scheduling (Medium)
**Issue:** No daily retention notification existed.  
**Fix:** Created `NotificationService.swift`. On onboarding completion, `requestPermissionAndSchedule()` is called — it requests `.alert/.sound/.badge` permission and schedules a repeating 9 PM `UNCalendarNotificationTrigger` with identifier `daily-journal`.

### 6. Legacy API Migration (Low)
**Issue:** `UNCalendarNotificationTrigger(dateMatchingComponents:repeats:)` was renamed in iOS 17.  
**Fix:** Updated to `UNCalendarNotificationTrigger(dateMatching:repeats:)`.

### 7. Haptic Feedback (Low)
**Issue:** No tactile feedback on mood selection or entry save.  
**Fix:** `UIImpactFeedbackGenerator(style: .light)` on mood tap; `UINotificationFeedbackGenerator().notificationOccurred(.success)` on successful save.

---

## 🎨 Design Fixes

### 8. Keyboard Avoidance (High)
**Issue:** `TextEditor` had no keyboard dismissal behaviour — content could be obscured by the software keyboard.  
**Fix:** Added `.scrollDismissesKeyboard(.interactively)` to the TextEditor.

### 9. Motivational Empty States (Medium)
**Issue:** `HistoryView` showed an empty `List` with no empty-state guidance. `HomeView` showed nothing for first-time users.  
**Fix:**
- `HistoryView`: `ContentUnavailableView` with "Start Your Journey" heading, Mia copy, and a "New Entry" CTA button.
- `HomeView`: Same `ContentUnavailableView` pattern with a `NavigationLink` CTA.
- `InsightsView`: Updated icon to `chart.line.uptrend.xyaxis` (more relevant).

### 10. Accessibility Labels (Medium)
**Issue:** Mood picker buttons had no accessibility labels (just emoji). Entry rows combined no `accessibilityElement`. Streak counter had no label.  
**Fix:**
- Mood buttons: `.accessibilityLabel("Mood: \(m.label)")` + `.accessibilityAddTraits(.isSelected)` when active.
- Entry rows: `.accessibilityElement(children: .combine)` with a composed label (mood, date, content preview).
- Streak counter: `.accessibilityLabel("\(streak) day journaling streak")`.
- Onboarding headers: `.accessibilityAddTraits(.isHeader)`.
- Voice recording button: contextual label ("Start/Stop voice recording").

### 11. Chart Enhancement (Low)
**Issue:** Mood trend chart had no Y-axis labels (just numbers 1–5) and a flat area fill.  
**Fix:**
- Y-axis now shows mood emoji (😔→😊) at each integer tick via `chartYAxis`.
- X-axis shows weekly date labels.
- Added `PointMark` for individual data points.
- Area fill uses a vertical `LinearGradient` for visual depth.
- Added a third `StatCard` for "Best Mood".

### 12. Typography & Visual Polish (Low)
**Issue:** `TextEditor` and entry detail used plain `.body` font — not optimised for long-form reading.  
**Fix:** TextEditor and `EntryDetailView` content now use `.font(.system(.body, design: .serif))` with `lineSpacing(6)`. Greeting includes "Good afternoon" for completeness. All `cornerRadius` calls replaced with `.clipShape(RoundedRectangle(cornerRadius:))` (correct approach in SwiftUI).

---

## 📱 App Store Quality Fixes

### Privacy Messaging
Added a "Your data stays on device" section to `SettingsView` with a shield icon and explanation of local + iCloud private sync.

### API Key Keychain Footer
Settings API section now shows "Stored securely in the device Keychain" footer.

### Rotating Daily Prompts
`HomeView` now cycles through 5 curated journaling prompts based on day-of-year instead of showing the same prompt every day.

### Onboarding Spring Animation
`CoralButtonStyle` now applies a spring animation on press (`response: 0.2, dampingFraction: 0.8`).

### Entry Save Animation
Mia's response card animates in with a spring + slide transition (`.animation(.spring(...), value: vm.aiResponse)`).

---

## ✅ Audit Checklist

| Area | Item | Status |
|------|------|--------|
| Security | API key in Keychain | ✅ Fixed |
| Security | UserDefaults migration | ✅ Fixed |
| Engineering | Force unwrap removed | ✅ Fixed |
| Engineering | Core Data save errors surfaced | ✅ Fixed |
| Engineering | Streak calculation correct | ✅ Fixed |
| Engineering | Swift concurrency (`@MainActor`) | ✅ No violations found |
| Engineering | Combine subscriptions retained | ✅ No leaks found |
| Accessibility | Mood picker labels | ✅ Fixed |
| Accessibility | Entry row labels | ✅ Fixed |
| Accessibility | Streak counter label | ✅ Fixed |
| Accessibility | Onboarding headers | ✅ Fixed |
| Keyboard | `.scrollDismissesKeyboard` | ✅ Fixed |
| Design | Empty states (History, Home, Insights) | ✅ Fixed |
| Design | Chart Y-axis labels | ✅ Fixed |
| Design | Serif typography for journal reading | ✅ Fixed |
| Design | Spring animations on save response | ✅ Fixed |
| Notifications | Daily 9 PM reminder | ✅ Fixed |
| Privacy | "Data stays on device" messaging | ✅ Fixed |
| Version | Bumped to 1.1.0, build 2 | ✅ Done |
| Build | 0 errors, 0 warnings (code) | ✅ Passing |
| Tests | 5/5 unit tests pass | ✅ Passing |
| TestFlight | Uploaded successfully | ✅ Live |

---

## Files Changed

| File | Change |
|------|--------|
| `Sources/Services/KeychainService.swift` | **New** — Keychain CRUD |
| `Sources/Services/NotificationService.swift` | **New** — Daily reminder scheduling |
| `Sources/App/MindJournalAIApp.swift` | Keychain migration on init |
| `Sources/CoreData/PersistenceController.swift` | Removed force unwrap |
| `Sources/ViewModels/JournalEntryViewModel.swift` | Keychain, proper error, haptics, throws |
| `Sources/Views/Settings/SettingsView.swift` | Keychain binding, privacy section |
| `Sources/Views/Journal/NewEntryView.swift` | Keyboard avoidance, haptics, error UI, a11y, serif font, spring animation |
| `Sources/Views/Home/HomeView.swift` | Fixed streak bug, empty state, rotating prompts, afternoon greeting |
| `Sources/Views/Journal/HistoryView.swift` | Empty state, search empty state, a11y labels, serif font |
| `Sources/Views/Insights/InsightsView.swift` | Chart emoji Y-axis, point marks, gradient fill, Best Mood stat |
| `Sources/Views/Onboarding/OnboardingView.swift` | Notification scheduling, a11y traits, spring animation, `clipShape` |
| `project.yml` | v1.1.0, build 2, `GENERATE_INFOPLIST_FILE` for test targets |
| `fastlane/Fastfile` | Dynamic build number from TestFlight, `increment_version_number` |
