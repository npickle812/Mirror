import Foundation
import Combine
import SwiftUI

// MARK: — Life Chapter
enum LifeChapter: String, CaseIterable, Codable {
    case inTransition  = "In transition"
    case findingFooting = "Finding footing"
    case growing       = "Growing"
    case leading       = "Leading"

    var tagLabel: String { rawValue }

    var accentColor: String {
        switch self {
        case .inTransition:   return "#96A8FF"
        case .findingFooting: return "#FCDBC7"
        case .growing:        return "#CFCF3D"
        case .leading:        return "#4752D6"
        }
    }
}

// MARK: — Quote
struct MirrorQuote: Identifiable, Codable {
    let id: UUID
    let text: String
    let author: String
    let sourceHandle: String?
    let sourceURL: String?
    let field: EntryField
    let tags: [String]
    let isLeadershipTheme: Bool

    init(
        id: UUID = UUID(),
        text: String,
        author: String,
        sourceHandle: String? = nil,
        sourceURL: String? = nil,
        field: EntryField,
        tags: [String] = [],
        isLeadershipTheme: Bool = false
    ) {
        self.id = id
        self.text = text
        self.author = author
        self.sourceHandle = sourceHandle
        self.sourceURL = sourceURL
        self.field = field
        self.tags = tags
        self.isLeadershipTheme = isLeadershipTheme
    }
}

// MARK: — Entry Field
enum EntryField: String, CaseIterable, Codable {
    case notice = "Notice"
    case hold   = "Hold"
    case begin  = "Begin"

    var index: Int {
        switch self {
        case .notice: return 0
        case .hold:   return 1
        case .begin:  return 2
        }
    }

    var question: String {
            switch self {
            case .notice: return Self.rotatingQuestion(from: Self.noticeQuestions)
            case .hold:   return Self.rotatingQuestion(from: Self.holdQuestions)
            case .begin:  return "What would my next best self do today?"
            }
        }

        private static func rotatingQuestion(from pool: [String]) -> String {
            let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
            return pool[dayOfYear % pool.count]
        }

        static let noticeQuestions: [String] = [
            // /i — Internal (Beliefs, Thinking, Motivation)
            "What belief is underneath that?",
            "What are you making this mean about you?",
            "What story are you telling yourself right now?",
            "What thought keeps this problem in place?",
            "What belief would make this easier?",
            "What part of you is resisting change?",
            "What is motivating you most here?",
            // /v — Values (Purpose, Meaning)
            "What value is most important here?",
            "What matters most to you in this situation?",
            "How does this connect to your deeper purpose?",
            "What feels aligned or misaligned with your values?",
            "What principle do you want to stand on here?",
            "What does your integrity say?",
            // /p — Patterns (Recurring Loops)
            "Where have you seen this before?",
            "What's the familiar pattern here?",
            "How does this show up in other areas of your life?",
            "What role do you consistently take?",
            "What outcome does this pattern create?",
            // /n — Identity (Self-Concept, Alignment)
            "Who are you being in this situation?",
            "Who do you want to be here?",
            "What version of you is needed for this moment?",
            "What identity are you growing into?",
            "How does this align with the person you want to become?",
            "What would your future self say about this?",
            "What part of your identity feels challenged here?",
        ]

        static let holdQuestions: [String] = [
            // /r — Reactions (Emotions, Fear, Processing)
            "What emotion is most present right now?",
            "Where do you feel that in your body?",
            "What is this feeling trying to tell you?",
            "What are you afraid might happen?",
            "What feels hardest about this?",
            "What reaction surprised you about this situation?",
            "What emotion might be underneath the first one?",
            // /u — Unblock (Resistance, Excitement, Tolerance)
            "What feels stuck right now?",
            "What are you resisting?",
            "What about this excites you?",
            "What would make this feel lighter?",
            "What feels just outside your comfort zone?",
            "What tension are you holding?",
            "What would open this up?",
            // /re — Reset (Energy, Recalibration, Support)
            "What do you need right now?",
            "What would help you reset your energy?",
            "What support would make this easier?",
            "What would help you reconnect with yourself?",
            "What might restore some clarity here?",
            "What would help you step back and breathe?",
            "What would help you approach this with fresh energy?",
            // /d — Decisions (Choice & Commitment)
            "What decision are you avoiding?",
            "What would your future self choose?",
            "What happens if you don't decide?",
            "What would make this decision easier?",
            "What are you afraid this decision will cost you?",
        ]
    var subtext: String {
        switch self {
        case .notice: return "Let whatever comes up, come up."
        case .hold:   return "There are no wrong answers here."
        case .begin:  return "One honest step is enough."
        }
    }

    var placeholder: String {
        switch self {
        case .notice, .hold: return "Write freely..."
        case .begin:         return "One honest step..."
        }
    }
}

// MARK: — Daily Entry
struct DailyEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let quote: MirrorQuote
    let chapter: LifeChapter
    var noticeResponse: String
    var holdResponse: String
    var beginResponse: String
    let isComplete: Bool
    var actionComplete: Bool

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        quote: MirrorQuote,
        chapter: LifeChapter,
        noticeResponse: String = "",
        holdResponse: String = "",
        beginResponse: String = "",
        isComplete: Bool = false,
        actionComplete: Bool = false
    ) {
        self.id = id
        self.date = date
        self.quote = quote
        self.chapter = chapter
        self.noticeResponse = noticeResponse
        self.holdResponse = holdResponse
        self.beginResponse = beginResponse
        self.isComplete = isComplete
        self.actionComplete = actionComplete
    }

    // Custom decoder for backward compatibility (actionComplete may be absent in old data)
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id              = try c.decode(UUID.self,         forKey: .id)
        date            = try c.decode(Date.self,         forKey: .date)
        quote           = try c.decode(MirrorQuote.self,  forKey: .quote)
        chapter         = try c.decode(LifeChapter.self,  forKey: .chapter)
        noticeResponse  = try c.decode(String.self,       forKey: .noticeResponse)
        holdResponse    = try c.decode(String.self,       forKey: .holdResponse)
        beginResponse   = try c.decode(String.self,       forKey: .beginResponse)
        isComplete      = try c.decode(Bool.self,         forKey: .isComplete)
        actionComplete  = try c.decodeIfPresent(Bool.self, forKey: .actionComplete) ?? false
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d"
        return f.string(from: date)
    }

    var previewText: String {
        if !noticeResponse.isEmpty { return noticeResponse }
        if !holdResponse.isEmpty   { return holdResponse }
        if !beginResponse.isEmpty  { return beginResponse }
        return quote.text
    }
}

// MARK: — App State
@MainActor
class MirrorStore: ObservableObject {
    @Published var currentChapter: LifeChapter = .growing
    @Published var entries: [DailyEntry] = []
    @Published var streak: Int = 0
    @Published var hasCompletedOnboarding: Bool = false

    var todaysEntry: DailyEntry? {
        entries.first { Calendar.current.isDateInToday($0.date) }
    }

    var hasTodaysEntry: Bool {
        todaysEntry != nil
    }

    var todaysQuote: MirrorQuote {
        #if DEBUG
        if let q = debugQuote { return q }
        #endif
        return QuoteLibrary.quoteForToday(chapter: currentChapter)
    }

    #if DEBUG
    @Published var debugQuote: MirrorQuote? = nil
    @Published var debugHour: Int? = nil

    func shuffleQuote() {
        debugQuote = QuoteLibrary.randomQuote(for: currentChapter)
    }

    func setDebugHour(_ hour: Int?) {
        debugHour = hour
    }
    #endif

    func saveEntry(_ entry: DailyEntry) {
        if let idx = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[idx] = entry
        } else {
            entries.insert(entry, at: 0)
        }
        recalculateStreak()
        persist()
    }

    func toggleActionComplete(for entryId: UUID) {
        if let idx = entries.firstIndex(where: { $0.id == entryId }) {
            entries[idx].actionComplete.toggle()
            persist()
        }
    }

    func resetTodaysEntry() {
            entries.removeAll { Calendar.current.isDateInToday($0.date) }
            recalculateStreak()
            persist()
        }

        private func recalculateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        // If journaled today, count from today. If not but journaled yesterday, streak is still alive.
        let startDate: Date
        if entries.contains(where: { calendar.isDate($0.date, inSameDayAs: today) }) {
            startDate = today
        } else if entries.contains(where: { calendar.isDate($0.date, inSameDayAs: yesterday) }) {
            startDate = yesterday
        } else {
            streak = 0
            return
        }

        var count = 0
        var date = startDate
        while entries.contains(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            count += 1
            date = calendar.date(byAdding: .day, value: -1, to: date)!
        }
        streak = count
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: "mirror_entries")
        }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "mirror_onboarding_complete")
    }

    #if DEBUG
    func resetOnboarding() {
        hasCompletedOnboarding = false
        UserDefaults.standard.removeObject(forKey: "mirror_onboarding_complete")
    }
    #endif

    func load() {
        if let data = UserDefaults.standard.data(forKey: "mirror_entries"),
           let decoded = try? JSONDecoder().decode([DailyEntry].self, from: data) {
            entries = decoded
        }
        if let raw = UserDefaults.standard.string(forKey: "mirror_chapter"),
           let chapter = LifeChapter(rawValue: raw) {
            currentChapter = chapter
        }
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "mirror_onboarding_complete")
        recalculateStreak()
    }
}
