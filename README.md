# MindJournal AI

> Your AI-powered daily journal and life coach — built for iOS with SwiftUI

## Features

- Daily journal entries with AI-driven prompts and reflections
- Life coach mode: GPT-4o-mini analyses patterns and offers personalised guidance
- Mood tracking with charts and trend insights
- Streaks, milestones, and gamified habit building
- Full dark UI with calming design language
- Core Data persistence for offline-first journalling

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Language** | Swift 6 / SwiftUI |
| **Persistence** | Core Data |
| **AI** | OpenAI GPT-4o-mini (reflections, coaching, prompts) |
| **Subscriptions** | RevenueCat SDK 5.x |
| **Build** | xcodegen 2.44.1 |
| **CI/CD** | fastlane (beta + release lanes) |

## Setup

1. Clone the repo
2. Run `xcodegen generate --spec project.yml`
3. Open `MindJournalAI.xcodeproj` in Xcode
4. Replace `appl_placeholder_revenuecat_key` in `MindJournalAIApp.swift` with your RevenueCat API key
5. Add your OpenAI API key in the Settings tab at runtime

## Publishing

```bash
fastlane beta    # Upload to TestFlight
fastlane release # Submit to App Store
```

## Bundle ID

`com.appleai.mindjournal`

## Requirements

- iOS 17.0+
- Xcode 15+
- xcodegen (`brew install xcodegen`)
