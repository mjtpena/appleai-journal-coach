# MindJournal AI — Complete Build Specification

## 1. Executive Summary

**App Name:** MindJournal AI  
**Tagline:** "Your AI-powered daily journal and emotional coach"  
**Platform:** iOS 16+  
**Language:** Swift / SwiftUI  
**Category:** Health & Fitness  
**Target Release:** 3–4 weeks from start  

### Profit Thesis
AI journaling/mental health apps are the stickiest category on the App Store — users journal daily, creating extremely high retention. Reflectly (basic AI journal) was acquired after reaching 2M users. Jour and Wysa command $9.99–$14.99/month subscriptions. The mental wellness market is $6.2B and growing. Daily active usage (journaling is a habit) means high LTV. One viral TikTok about journaling can drive 50K installs. **Estimated path to $5K MRR: 8–12 weeks.**

---

## 2. Target Audience

- **Primary:** Millennial women (25–40) interested in self-improvement, mental health
- **Secondary:** Anyone experiencing anxiety, stress, or wanting emotional clarity
- **Tertiary:** Students, therapists recommending journaling as homework
- **Pain point:** Therapy costs $150–$300/session. AI journaling coach = $9.99/month.

---

## 3. Core Features (MVP)

### 3.1 Onboarding
1. Full-screen animated welcome ("Hello, let's build a journaling habit together")
2. 3-question personalization quiz:
   - "What brings you here?" (Stress relief / Self-discovery / Habit building / Emotional healing)
   - "When do you prefer to journal?" (Morning / Evening / Anytime)
   - "What's your current mood?" (5 emoji mood scale)
3. Name input ("What should we call you?")
4. Notification permission request with framing: "Let [Name] remind you to journal every [morning/evening]"
5. Paywall (after quiz, before first entry — captures high-intent moment)

### 3.2 Daily Journal Entry
- **Entry creation:**
  - "Today's Prompt" — AI-generated unique daily prompt (fetched from OpenAI, cached)
  - Free-write text area (no character limit)
  - Mood selector: 5-point emoji scale (😔 😟 😐 🙂 😊) with optional emotion tags
  - Voice-to-text: tap mic → transcribe using Apple's SFSpeechRecognizer
  - Photo attachment: optional, 1 photo per entry
  - "Done" → AI analysis triggers

- **AI response (GPT-4o):**
  - Appears inline below the entry after ~3 seconds
  - Format: 2–3 sentences of empathetic reflection + 1 insight + 1 follow-up question
  - Example: "It sounds like today was a mix of excitement and uncertainty. You seem to be someone who processes emotions through anticipation — that's a real strength. What felt most out of your control today?"
  - User can tap "Continue conversation" → free-form chat with AI coach

### 3.3 AI Insights (Weekly & Monthly)
- **Weekly Summary** (sent as push notification every Sunday):
  - Mood trend chart (line graph)
  - Top emotions of the week (word cloud style)
  - "Your most common trigger this week was..."
  - "You wrote most positively about..."
  - Personalized insight: "You tend to feel better after..."

- **Monthly Report** (full-screen card, shareable):
  - Monthly mood heatmap (calendar view, colored by mood)
  - Word cloud of your most used words
  - "Your growth this month:" — AI narrative summary
  - Shareable image card (no text of journal — just stats)

### 3.4 Conversation Coach Mode
- Separate tab: "Chat with your coach"
- Persistent conversation history (stored locally + synced)
- AI has context from all journal entries (summarized, not full text sent to API)
- Conversation starters: "I'm feeling anxious about...", "Help me understand why I..."
- Mode switch: "Journaling Mode" vs "Coaching Mode" (coaching is more Socratic, less reflective)

### 3.5 Habits & Streaks
- Streak counter: consecutive days journaled (shown on home screen)
- Milestone celebrations: 7, 30, 60, 100 days (animated confetti)
- Habit reminder: customizable time, rotating motivational message
- "Check-in" option: quick 1-minute mood log without writing (for low-motivation days, keeps streak)

### 3.6 Past Entries
- Calendar view: tap any day → read entry
- Search: full-text search across all entries
- Filter: by mood, by date range, by tags
- "On this day" widget: shows last year's entry for today

### 3.7 Themes & Customization (Pro)
- Light/dark/auto mode
- Font options: 3 choices (System Default, Serif, Rounded)
- Journal cover art: 6 themes (Minimal, Nature, Gradient, Dark, Cozy, Cosmic)
- Accent color picker

---

## 4. Technical Architecture

### 4.1 Tech Stack
```
iOS App:         SwiftUI + Combine
Navigation:      NavigationStack + TabView
State:           @StateObject / @ObservableObject + @AppStorage
Local Storage:   Core Data (journal entries, offline-first)
Cloud Sync:      CloudKit (iCloud) for cross-device sync
AI Integration:  OpenAI GPT-4o API (via secure backend proxy)
Speech:          Apple SFSpeechRecognizer (on-device, free)
Analytics:       PostHog (open source, self-hostable)
Subscriptions:   RevenueCat iOS SDK
Notifications:   UNUserNotificationCenter
Widgets:         WidgetKit (streak counter, today's mood)
Charts:          Swift Charts (iOS 16+)
```

### 4.2 Backend (Minimal)
```
AI Proxy:        Supabase Edge Function (hides OpenAI API key)
                 OR: direct OpenAI API call with key in Keychain (simpler for MVP)
Auth:            Apple Sign In + Supabase (for cross-device sync)
Database:        Core Data (local) + CloudKit (sync)
Prompt storage:  Supabase (daily prompts generated in batch, cached)
```

### 4.3 Data Models

```swift
// Core Data Entities:

// JournalEntry
@NSManaged var id: UUID
@NSManaged var date: Date
@NSManaged var content: String         // user's raw text
@NSManaged var aiResponse: String?     // AI coach response
@NSManaged var moodScore: Int16        // 1-5
@NSManaged var emotionTags: [String]   // ["anxious", "hopeful", "tired"]
@NSManaged var photoData: Data?        // optional attached photo
@NSManaged var isSynced: Bool

// ConversationMessage
@NSManaged var id: UUID
@NSManaged var entryID: UUID?          // linked entry (optional)
@NSManaged var role: String            // "user" | "assistant"
@NSManaged var content: String
@NSManaged var timestamp: Date

// UserProfile (UserDefaults / @AppStorage)
struct UserProfile: Codable {
    var name: String
    var journalingGoal: JournalingGoal
    var preferredTime: JournalingTime
    var streakCount: Int
    var longestStreak: Int
    var totalEntries: Int
    var subscriptionStatus: SubscriptionStatus
}

enum JournalingGoal: String, CaseIterable {
    case stressRelief, selfDiscovery, habitBuilding, emotionalHealing
}

enum JournalingTime: String, CaseIterable {
    case morning, evening, anytime
}
```

### 4.4 OpenAI API Integration

```swift
class AICoachService: ObservableObject {
    private let apiKey: String  // from Keychain or backend proxy
    
    // Generate AI response to journal entry
    func analyzeEntry(
        entryText: String,
        mood: Int,
        userName: String,
        recentContext: String  // summary of last 3 entries
    ) async throws -> String {
        
        let systemPrompt = """
        You are a warm, empathetic AI journaling coach named Mia. 
        You respond to journal entries with:
        1. 1-2 sentences of genuine empathetic reflection (mirror back what you heard)
        2. One gentle insight about patterns or strengths you notice
        3. One open-ended follow-up question to go deeper
        
        Keep responses under 100 words. Never give clinical advice. 
        Always validate feelings before offering perspective.
        User's name: \(userName)
        Their mood today: \(mood)/5
        Context from recent entries: \(recentContext)
        """
        
        // URLSession async/await call to OpenAI chat completions
        // Model: "gpt-4o-mini" (cheap, fast, good enough for journaling)
        // Max tokens: 200
        // Temperature: 0.8 (warm, natural variation)
    }
    
    // Generate daily prompt
    func generateDailyPrompt(theme: String?) async throws -> String { ... }
    
    // Generate weekly insight
    func generateWeeklyInsight(entries: [JournalEntry]) async throws -> WeeklyInsight { ... }
    
    // Chat coaching conversation
    func chat(messages: [Message], journalContext: String) async throws -> String { ... }
}
```

### 4.5 File Structure
```
MindJournalAI/
├── App/
│   ├── MindJournalAIApp.swift         # @main, Core Data setup, RevenueCat init
│   └── AppDelegate.swift
├── CoreData/
│   ├── MindJournal.xcdatamodeld
│   └── PersistenceController.swift
├── Models/
│   ├── JournalEntry+Extensions.swift
│   ├── UserProfile.swift
│   └── ConversationMessage.swift
├── Services/
│   ├── AICoachService.swift           # OpenAI integration
│   ├── SubscriptionService.swift      # RevenueCat
│   ├── NotificationService.swift
│   ├── InsightService.swift           # Weekly/monthly analytics
│   └── SpeechService.swift           # SFSpeechRecognizer
├── ViewModels/
│   ├── OnboardingViewModel.swift
│   ├── HomeViewModel.swift
│   ├── JournalEntryViewModel.swift
│   ├── CoachViewModel.swift
│   ├── InsightsViewModel.swift
│   └── SettingsViewModel.swift
├── Views/
│   ├── Onboarding/
│   │   ├── WelcomeView.swift
│   │   ├── QuizView.swift
│   │   ├── NameInputView.swift
│   │   └── PaywallView.swift
│   ├── Home/
│   │   ├── HomeView.swift             # Today's prompt, streak, quick-add
│   │   └── StreakBadgeView.swift
│   ├── Journal/
│   │   ├── NewEntryView.swift
│   │   ├── MoodSelectorView.swift
│   │   ├── AIResponseView.swift
│   │   └── EntryDetailView.swift
│   ├── History/
│   │   ├── CalendarView.swift
│   │   ├── EntryListView.swift
│   │   └── SearchView.swift
│   ├── Coach/
│   │   ├── CoachChatView.swift
│   │   └── MessageBubbleView.swift
│   ├── Insights/
│   │   ├── InsightsDashboardView.swift
│   │   ├── MoodChartView.swift        # Swift Charts
│   │   ├── WordCloudView.swift
│   │   └── MonthlyReportView.swift
│   └── Settings/
│       └── SettingsView.swift
├── Widgets/
│   ├── JournalWidget.swift            # Today's prompt widget
│   └── StreakWidget.swift
└── Resources/
    ├── Assets.xcassets/
    └── Localizable.strings
```

---

## 5. Screen-by-Screen UI Specification

### Screen 1: Welcome
```
Background: Soft gradient (warm cream #FFF8F0 → soft peach #FFD4B2)
Large centered emoji or Lottie animation: 🌱 growing plant
Headline: "Hello there" (large, serif font)
Subheadline: "Let's build a journaling habit together"
CTA: "Get Started" (full-width, warm coral button)
Secondary: "Already have an account? Sign in"
```

### Screen 2: Quiz (3 steps, progress dots at top)
```
Step 1: "What brings you here?" — vertical selection list
Step 2: "When do you prefer to journal?" — 3 time option cards  
Step 3: "How are you feeling right now?" — 5 emoji mood row
Each step transitions with slide animation
```

### Screen 3: Name Input
```
Soft animated background
"What should we call you?"
Text field (large, center-aligned)
Below: "This helps your AI coach personalize responses"
"Continue" button (active after name entered)
```

### Screen 4: Home Tab
```
Top: Greeting + date ("Good morning, Sarah 🌤")
Streak badge: "🔥 12 day streak"
Card: "Today's Prompt" — daily question in card with soft shadow
  → Tap → NewEntryView
Quick mood check-in row: 5 emoji buttons (logs mood without full entry)
Recent entries: 2-3 entry previews (first line of text, mood emoji, date)
Bottom tab bar: Home | Journal | Insights | Coach | Settings
```

### Screen 5: New Entry
```
Back button (top left)
Date/time (top right, tappable to change)
"Today's Prompt" shown as subheader (italic, faded)
Large text area: placeholder "Write freely — no rules here..."
Mood selector row (sticky above keyboard)
Toolbar: mic icon (voice), photo icon, hashtag icon (tags)
"Done" button (top right) → triggers AI response
AI Response card slides up below entry:
  Loading: 3 animated dots
  Complete: Response text with "Continue this conversation →" link
```

### Screen 6: Insights
```
Top: Month + year header
Mood calendar: full-month grid, each day colored by mood score
  (gray=no entry, cream→coral gradient for 1→5)
Below: "Mood Trend" — Swift Charts line graph (last 30 days)
Below: "Your week in words" — top emotion tags as pill chips
Below: "AI Insight Card" — 3-4 sentence narrative
  Button: "Full Monthly Report"
```

### Screen 7: Paywall
```
Dark background (#1A1A2E) with soft animated stars
Headline: "Unlock your full coaching experience"
Feature list with animated checkmarks:
  ✓ Unlimited journal entries
  ✓ AI coach responses on every entry
  ✓ Weekly mood insights & trends
  ✓ Monthly personalized report
  ✓ Chat coaching anytime
  ✓ Themes & customization
Pricing cards:
  Monthly: $9.99/month
  Annual: $59.99/year [BEST VALUE — 3-day free trial]
"Start Free Trial" CTA (large, coral)
"Maybe later" (small, bottom)
```

---

## 6. Monetization Strategy

| Tier | Price | Features |
|------|-------|----------|
| Free | $0 | 3 entries/month, basic AI response, no insights |
| Monthly | $9.99/mo | Unlimited entries, full AI, weekly insights, coach chat |
| Annual | $59.99/yr | Everything + 3-day trial, monthly report, themes |

**Why free is intentionally limited:**  
3 entries/month means users hit the wall fast (usually day 1 or 2), creating urgency. They've already emotionally invested in the app by that point.

**Unit Economics:**
```
Monthly installs:       3,000
Free trial starts:      20% = 600
Convert to paid:        22% = 132 users
Annual (60%):           79 × $59.99 = $4,739
Monthly (40%):          53 × $9.99 = $530
Gross MRR:              ~$5,269
Apple cut (30%):        -$1,581
OpenAI API costs:       ~$200 (GPT-4o-mini @ ~$0.15/1K entries)
Infrastructure:         ~$30
Net Profit:             ~$3,458/month at 3K installs
```

---

## 7. Revenue Projection

| Monthly Installs | Paying Users | Gross MRR | Net Profit |
|-----------------|-------------|-----------|------------|
| 1,000 | 44 | ~$1,700 | ~$900 |
| 3,000 | 132 | ~$5,269 | ~$3,458 |
| 10,000 | 440 | ~$17,600 | ~$11,900 |
| 50,000 | 2,200 | ~$88,000 | ~$60,000 |

**Profit Verdict: ⭐⭐⭐⭐⭐ HIGH**  
Highest retention of any app category. Low API costs (GPT-4o-mini is cheap). Viral TikTok potential ("journaling changed my life" trend is massive). Health & Fitness category converts at premium price points.

---

## 8. App Store Listing

**App Name:** MindJournal AI — Daily Coach  
**Subtitle:** Mood Tracking & Emotional Wellness  
**Keywords:** journal, AI journal, mood tracker, mental health, anxiety journal, daily diary, emotional wellness, journaling coach, self-care, mindfulness  

**Description:**
```
Your personal AI journaling coach — available 24/7, completely private.

Write freely. Your AI coach reads every entry and responds with empathy, insight, and the right question to help you grow. No judgment. No appointments. Just clarity.

FEATURES:
• Daily personalized journaling prompts
• AI responses that feel human and warm
• Mood tracking with weekly trends
• Monthly insights about your emotional patterns
• Private coaching conversations
• 🔥 Streak system to build your habit
• iCloud sync across all your devices
```

---

## 9. Privacy & Trust (Critical for this category)

- **Never train on user data** — state this explicitly in onboarding and privacy policy
- **On-device processing where possible** (mood analysis, speech-to-text)
- **Data encrypted at rest** (Core Data encryption)
- **Export your data** feature (users can download all entries as PDF)
- **Delete account + all data** in one tap
- Display: "Your journal entries are encrypted and never used to train AI models"

---

## 10. Growth Strategy

1. **TikTok:** "I used AI journaling for 30 days — here's what I learned about myself" (creator POV, authentic)
2. **Reddit:** r/journaling, r/mentalhealth, r/selfimprovement — share as a tool, not an ad
3. **App Store Feature:** Health & Fitness + "New Apps We Love" — pitch Apple with a strong wellness story
4. **Referral:** "Gift a week of Pro to a friend" (gifting IAP, iOS 14.5+)
5. **Therapist partnerships:** Reach out to therapy blogs/podcasts for reviews/mentions
