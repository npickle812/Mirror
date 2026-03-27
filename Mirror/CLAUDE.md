# Mirror — Claude Code Project Brief

## What this app is

Mirror is a daily journaling app for Muse coaching clients. It delivers a curated quote each day and guides the user through three structured reflection fields — Notice, Hold, Begin — saving entries privately to a personal diary. It is a Muse brand extension: calm, intentional, coaching-rooted.

**Core loop:** Daily quote → Notice → Hold → Begin → Save → Diary

---

## Brand

**Parent brand:** Muse Coaching (musecoaching.com)
**App name:** Mirror
**Tagline:** Mirror your Muse

**Colors** (all defined in `MirrorTheme.swift`):
- Background: `#EEECEA` (cool neutral, not warm beige)
- Navy: `#1C1C3B` (primary text, buttons)
- Cobalt: `#4752D6` (Notice field, active nav, progress done)
- Coral: `#FF5738` (primary CTAs, Hold field, progress active)
- Citrus: `#CFCF3D` (Begin field dot)
- Citrus Dark: `#7a6f00` (Begin field text label)
- Cream: `#FAF5DB`
- Blush: `#FCDBC7`
- Periwinkle: `#96A8FF`

**Typography:**
- `Lora` (serif) — quotes, headings, field questions, italic for quote text
- `Work Sans` — labels, body, UI chrome, buttons
- Both fonts must be added to the Xcode project manually (Google Fonts, free)

**Visual language:**
- Fluid organic wave lines (Muse brand signature) used as subtle accents — not full bleed
- Generous whitespace
- Minimal borders (0.5pt)
- Rounded corners throughout
- No gradients

---

## File structure

```
Mirror/
├── CLAUDE.md               ← you are here
├── MirrorApp.swift         ← @main entry point
├── ContentView.swift       ← home screen stub (build out HomeView here)
├── MirrorTheme.swift       ← brand colors, fonts, spacing constants
├── Models.swift            ← all data models + MirrorStore (ObservableObject)
├── QuoteLibrary.swift      ← 39 curated quotes with attribution
├── DailyEntryFlow.swift    ← full 3-step entry flow (complete)
└── SETUP.md                ← Xcode setup instructions
```

---

## Data models (Models.swift)

### LifeChapter
```swift
enum LifeChapter: String, CaseIterable, Codable {
    case inTransition   = "In transition"
    case findingFooting = "Finding footing"
    case growing        = "Growing"
    case leading        = "Leading"
}
```

### EntryField
```swift
enum EntryField: String, CaseIterable, Codable {
    case notice = "Notice"   // rotating question from coaching bank
    case hold   = "Hold"     // rotating question from coaching bank
    case begin  = "Begin"    // always: "What would my next best self do today?"
}
```

### MirrorQuote
- `text`, `author`, `sourceHandle`, `sourceURL`, `field`, `tags`, `isLeadershipTheme`
- All 39 quotes are in `QuoteLibrary.swift`, fully attributed

### DailyEntry
- `date`, `quote`, `chapter`, `noticeResponse`, `holdResponse`, `beginResponse`, `isComplete`
- Persisted via `UserDefaults` (JSON encoded)

### MirrorStore
- `@MainActor class MirrorStore: ObservableObject`
- `@Published var currentChapter`, `entries`, `streak`
- `func saveEntry()`, `func load()`, `func setChapter()`
- Must be injected as `.environmentObject(store)` at root

---

## Screens (10 total, mapped in UX surface doc)

### Built ✅
- `DailyEntryFlow` — 3-step entry with progress bar, focused field screens, keyboard, completion view

### To build 🔨
1. **HomeView** — greeting (time-of-day aware), streak bar at top, wave accent, Growing chapter pill, today's quote card, coral CTA button, icon-only nav bar (home/diary/you)
2. **DiarySheet** — bottom sheet sliding up over HomeView, past entries as journal-style rows with date + italic preview text + chapter tag
3. **OnboardingFlow** — Welcome screen → Chapter selection (4 options, warm card style) → Notification permission
4. **ChapterCheckIn** — 30-day re-prompt, appears instead of home, "It's been a month. Where are you right now?" + 4 chapter options
5. **EntryDetail** — single past entry, read-only, shows quote + all 3 responses
6. **SettingsView** — reminder time, notification toggle, current chapter (view only), delete account

---

## UX decisions (do not change without checking)

- **Nav bar:** icons only, no labels. Icons: house (today), journal pages (diary), person (you)
- **Streak:** dot calendar at the top of HomeView, not bottom. 7 dots (M–S), filled cobalt = done, filled coral = today, empty = upcoming
- **Progress bar:** 3 segments. Done = cobalt `#4752D6`. Active = coral `#FF5738`. Upcoming = navy 10% opacity
- **Field labels:** small dot + uppercase label. Notice = cobalt, Hold = coral, Begin = citrus dark text
- **Primary CTA button:** coral `#FF5738`, white text, rounded 12–14pt corners, Work Sans Medium 12–14pt
- **Skip button:** ghost, no background, Work Sans Regular, navy 30% opacity
- **Input focus state:** border changes to coral on focus
- **Diary:** slides up as a bottom sheet over the home screen (not a nav push). Dimmed overlay behind it
- **Entry complete screen:** dark navy background, cream serif text ("You showed up."), coral streak indicator
- **30-day chapter check-in:** triggered every 30 days, replaces home screen for that session

---

## Quote library (QuoteLibrary.swift)

80 quotes across 6 sources:
- **iPEC Foundation Principles** (25) — credited to iPEC, linked to ipeccoaching.com
- **Simon Sinek** (12) — credited @simonsinek, linked to instagram.com/simonsinek
- **Brene Brown** (18) — linked to brenebrown.com
- **Adam Grant** (18) — linked to adamgrant.net
- **Isolation Journals / Suleika Jaouad** (4) — linked to theisolationjournals.com
- **Mirror originals** (3) — AI-generated in the spirit of these thinkers

Quote selection logic: `QuoteLibrary.quoteForToday(chapter:)` filters by chapter and rotates by day of year. Leadership-tagged quotes only appear for the `leading` chapter.

**Attribution is non-negotiable.** Every quote must display author + source. Never remove or obscure attribution.

---

## What NOT to do

- Do not add social features, sharing, or any coach-visibility into entries — diary is fully private
- Do not use gradients (brand guidelines prohibit them)
- Do not use emoji in the UI
- Do not change the field questions without flagging — they come from a coaching question bank
- Do not make the streak mechanic prominent or gamified — it should feel quiet, not pushy
- Do not add a back-end or user accounts in v1 — everything lives in UserDefaults locally
- Do not use Inter, Roboto, SF Pro as display fonts — Lora + Work Sans only
- The Begin field question is always fixed: "What would my next best self do today?" — never rotate it

---

## How to run

1. Open `Mirror.xcodeproj` in Xcode
2. Select iPhone 15 Pro simulator
3. Cmd + R to build and run
4. Fonts must be installed in the project (see SETUP.md)

## Common errors and fixes

- `MirrorStore does not conform to protocol` → add `@MainActor` to the class declaration
- `Initializer init(wrappedValue:) missing import` → add `import Combine` to Models.swift
- `Invalid redeclaration` → check for duplicate `@main` or `ContentView` — only one of each allowed
- Quote text compile error → avoid curly quotes `""` in Swift strings, use `\"` instead
- Fonts not loading → verify font file names match exactly in Info.plist `Fonts provided by application` array

---

## Next session priorities

1. Build `HomeView` — this is the most important screen after the entry flow
2. Build `DiarySheet` — bottom sheet with entry rows
3. Wire up `OnboardingFlow` — chapter selection on first launch
4. Add `ChapterCheckIn` — 30-day re-prompt logic
