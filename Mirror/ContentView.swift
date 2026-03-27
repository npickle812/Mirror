import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: MirrorStore
    @State private var selectedTab: Tab = .home
    @State private var showEntry = false
    @State private var showChapterPicker = false

    enum Tab {
        case home
        case journey
        case profile
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            MirrorTheme.Colors.background.ignoresSafeArea()

            Group {
                switch selectedTab {
                case .home:
                    HomeView(
                        showEntry: $showEntry,
                        showChapterPicker: $showChapterPicker
                    )
                case .journey:
                    JourneyView(showEntry: $showEntry)
                case .profile:
                    ProfileView(showChapterPicker: $showChapterPicker)
                }
            }

            // Floating glass nav bar — always on top
            BottomNavBar(selectedTab: $selectedTab)
        }
        .fullScreenCover(isPresented: $showEntry) {
            DailyEntryFlow(onComplete: { selectedTab = .home })
                .environmentObject(store)
        }
        .sheet(isPresented: $showChapterPicker) {
            ChapterPickerView()
                .environmentObject(store)
        }
        .fullScreenCover(isPresented: onboardingBinding) {
            OnboardingFlow()
                .environmentObject(store)
        }
        .preferredColorScheme(.light)
    }

    private var onboardingBinding: Binding<Bool> {
        Binding(
            get: { !store.hasCompletedOnboarding },
            set: { _ in }
        )
    }
}

// MARK: — Home View
struct HomeView: View {
    @EnvironmentObject var store: MirrorStore
    @Binding var showEntry: Bool
    @Binding var showChapterPicker: Bool
    @State private var showDiaryView = false
    @State private var showResetConfirm = false
    @State private var showResetSuccess = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Wave accent at top
                WaveAccentView(color: MirrorTheme.Colors.cobalt, opacity: 0.15)
                    .frame(height: 40)
                    .padding(.top, 5)
                
                // Chapter pill
                ChapterPillView(chapter: store.currentChapter)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    .padding(.top, 12)
                
                
                // Header
                (Text(greetingText + " ")
                    .foregroundColor(MirrorTheme.Colors.navy)
                + Text("you.")
                    .foregroundColor(MirrorTheme.Colors.cobalt))
                    .font(.system(size: 32, weight: .regular, design: .serif))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    .padding(.top, 8)
                
                // Week Streak Bar
                WeekStreakBar(entries: store.entries, currentStreak: store.streak)
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    .padding(.top, 16)
   
                // Today's quote - SHAREABLE SQUARE CARD
                VStack(spacing: 14) {
                    ShareableQuoteCard(quote: store.todaysQuote)

                    if store.hasTodaysEntry {
                        // Entry exists: intention card is primary focus
                        if let entry = store.todaysEntry, !entry.beginResponse.isEmpty {
                            TodayActionCard(entry: entry, onToggle: {
                                store.toggleActionComplete(for: entry.id)
                            })
                        }

                        // Small ghost secondary CTA
                        Button(action: { showDiaryView = true }) {
                            Text("View today's entry")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                    } else {
                        // No entry yet: large primary CTA
                        Button(action: { showEntry = true }) {
                            HStack(spacing: 10) {
                                Text("Start today's entry")
                                    .font(MirrorTheme.Fonts.workSans(17, weight: .semibold))
                                    .foregroundColor(.white)
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(MirrorTheme.Colors.coral)
                            .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 20)
                
                Spacer(minLength: 110)
            }
        }
        .fullScreenCover(isPresented: $showDiaryView) {
            if let entry = store.todaysEntry {
                DiaryView(entry: entry)
                    .environmentObject(store)
            }
        }
    }
    
    private var greetingText: String {
        #if DEBUG
        let hour = store.debugHour ?? Calendar.current.component(.hour, from: Date())
        #else
        let hour = Calendar.current.component(.hour, from: Date())
        #endif
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1

        let variants: [String]
        switch hour {
        case 0..<12:
            variants = [
                "Good morning,",
                "Rise and reflect,",
                "A new day,",
                "Morning light,",
                "Here you are,"
            ]
        case 12..<17:
            variants = [
                "Good afternoon,",
                "Midday check-in,",
                "Checking in,",
                "Halfway through,"
            ]
        case 17..<22:
            variants = [
                "Good evening,",
                "End of day,",
                "Winding down,",
                "Day's end,"
            ]
        default:
            variants = [
                "Still here,",
                "Late night,",
                "Burning midnight oil,",
                "Night owl,"
            ]
        }
        return variants[day % variants.count]
    }
    
    private var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
}

// MARK: — Journey View
struct JourneyView: View {
    @EnvironmentObject var store: MirrorStore
    @Binding var showEntry: Bool
    @State private var selectedEntry: DailyEntry? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Header
                Text("Your Journey")
                    .font(.system(size: 36, weight: .regular, design: .serif))
                    .foregroundColor(MirrorTheme.Colors.navy)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    .padding(.top, 56)

                if store.entries.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 48))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.2))
                            .padding(.top, 80)

                        Text("Your entries will appear here")
                            .font(.system(size: 15))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                    }
                } else {
                    VStack(spacing: 12) {
                        ForEach(store.entries) { entry in
                            Button {
                                selectedEntry = entry
                            } label: {
                                EntryRow(entry: entry, onToggleAction: {
                                    store.toggleActionComplete(for: entry.id)
                                })
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                }

                Spacer(minLength: 110)
            }
        }
        .fullScreenCover(item: $selectedEntry) { entry in
            DiaryView(entry: entry)
                .environmentObject(store)
        }
    }
}

// MARK: — Bottom Navigation
struct BottomNavBar: View {
    @Binding var selectedTab: ContentView.Tab

    var body: some View {
        HStack(spacing: 0) {
            NavBarButton(icon: "house.fill",  isSelected: selectedTab == .home,    action: { selectedTab = .home })
                .frame(maxWidth: .infinity)
            NavBarButton(icon: "book.fill",   isSelected: selectedTab == .journey, action: { selectedTab = .journey })
                .frame(maxWidth: .infinity)
            NavBarButton(icon: "person.fill", isSelected: selectedTab == .profile, action: { selectedTab = .profile })
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.10), radius: 24, x: 0, y: 8)
        .padding(.horizontal, 24)
        .padding(.bottom, 6)
    }
}

struct NavBarButton: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(isSelected ? MirrorTheme.Colors.coral : MirrorTheme.Colors.navy.opacity(0.25))
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? MirrorTheme.Colors.coral.opacity(0.12) : Color.clear)
                )
        }
    }
}

// MARK: — Wave Accent
struct WaveAccentView: View {
    var color: Color
    var opacity: Double

    var body: some View {
        Image("Squiggles03")
            .resizable()
            .renderingMode(.original)
            .scaledToFill()
            .opacity(opacity * 4)
            .clipped()
    }
}

// MARK: — Week Streak Bar
struct WeekStreakBar: View {
    let entries: [DailyEntry]
    let currentStreak: Int
    
    private let days = ["M", "T", "W", "T", "F", "S", "S"]
    
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { idx in
                VStack(spacing: 4) {
                    Text(days[idx])
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.35))
                    
                    Circle()
                        .fill(dotColor(for: idx))
                        .frame(width: 22, height: 22)
                        .overlay(
                            Circle()
                                .stroke(
                                    dotState(for: idx) == .empty
                                        ? MirrorTheme.Colors.navy.opacity(0.15)
                                        : Color.clear,
                                    lineWidth: 1.5
                                )
                        )
                }
            }
            
            Spacer()
            
            Text("\(currentStreak) day\(currentStreak == 1 ? "" : "s")")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
        }
    }
    
    private enum DotState { case filled, today, empty }
    
    private func dotState(for index: Int) -> DotState {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())
        // weekday: 1=Sun, 2=Mon ... 7=Sat → map to our Mon-first array
        let todayIndex = (today + 5) % 7
        
        // Check if we have entry for this day
        let daysAgo = todayIndex - index
        if daysAgo < 0 { return .empty }
        
        if index == todayIndex { return .today }
        if daysAgo < currentStreak { return .filled }
        return .empty
    }
    
    private func dotColor(for index: Int) -> Color {
        switch dotState(for: index) {
        case .filled: return MirrorTheme.Colors.cobalt
        case .today:  return MirrorTheme.Colors.coral
        case .empty:  return .clear
        }
    }
}

// MARK: — Chapter Pill
struct ChapterPillView: View {
    let chapter: LifeChapter
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(MirrorTheme.Colors.citrus)
                .frame(width: 6, height: 6)
            Text(chapter.tagLabel)
                .font(.system(size: 10, weight: .semibold))
                .tracking(0.5)
                .foregroundColor(MirrorTheme.Colors.cream)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(MirrorTheme.Colors.navy)
        .cornerRadius(20)
    }
}

// MARK: — Month Progress Calendar
struct MonthProgressCalendar: View {
    let entries: [DailyEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(currentMonthString.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                ForEach(daysInMonth, id: \.self) { day in
                    if let day = day {
                        DayCell(day: day, hasEntry: hasEntry(for: day))
                    } else {
                        Color.clear
                            .frame(height: 40)
                    }
                }
            }
        }
        .padding(20)
        .background(MirrorTheme.Colors.navy.opacity(0.03))
        .cornerRadius(18)
    }
    
    private var currentMonthString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: Date())
    }
    
    private var daysInMonth: [Int?] {
        let calendar = Calendar.current
        let now = Date()
        
        guard let range = calendar.range(of: .day, in: .month, for: now),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) else {
            return []
        }
        
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let numberOfDays = range.count
        
        var days: [Int?] = Array(repeating: nil, count: firstWeekday - 1)
        days += (1...numberOfDays).map { $0 }
        
        return days
    }
    
    private func hasEntry(for day: Int) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        
        guard let targetDate = calendar.date(from: DateComponents(
            year: calendar.component(.year, from: now),
            month: calendar.component(.month, from: now),
            day: day
        )) else {
            return false
        }
        
        return entries.contains { calendar.isDate($0.date, inSameDayAs: targetDate) }
    }
}

struct DayCell: View {
    let day: Int
    let hasEntry: Bool
    
    var body: some View {
        ZStack {
            if hasEntry {
                Circle()
                    .fill(MirrorTheme.Colors.coral)
                    .frame(width: 40, height: 40)
                
                Text("\(day)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            } else if isToday {
                Circle()
                    .stroke(MirrorTheme.Colors.coral, lineWidth: 2)
                    .frame(width: 40, height: 40)
                
                Text("\(day)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(MirrorTheme.Colors.navy)
            } else if isPast {
                Text("\(day)")
                    .font(.system(size: 14))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.25))
            } else {
                Text("\(day)")
                    .font(.system(size: 14))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.15))
            }
        }
        .frame(height: 40)
    }
    
    private var isToday: Bool {
        Calendar.current.component(.day, from: Date()) == day
    }
    
    private var isPast: Bool {
        day < Calendar.current.component(.day, from: Date())
    }
}

// MARK: — Shareable Quote Card (Square, Social-Ready)
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

private struct QuoteCardSnapshot: View {
    let quote: MirrorQuote
    let fieldColor: Color
    let cardBackground: Color

    var body: some View {
        ZStack {
            cardBackground
            RadialGradient(
                colors: [fieldColor.opacity(0.28), fieldColor.opacity(0.10), Color.clear],
                center: .init(x: 0.5, y: 0.25),
                startRadius: 0,
                endRadius: 300
            )
            VStack(spacing: 0) {
                Spacer()
                CardSquiggle(color: fieldColor)
                    .frame(height: 130)
                    .opacity(0.26)
            }
            VStack(spacing: 0) {
                Text("\"\(quote.text)\"")
                    .font(.system(size: 26, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(MirrorTheme.Colors.navy)
                    .lineSpacing(6)
                    .multilineTextAlignment(.leading)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                Text("— \(quote.author)")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                Spacer()
                HStack(spacing: 7) {
                    Image("MirrorIcon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 20, height: 20)
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                    Text("@mirrorapp")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(28)
        }
        .cornerRadius(24)
    }
}

struct ShareableQuoteCard: View {
    let quote: MirrorQuote
    @State private var showShareSheet = false
    @State private var shareItems: [Any] = []

    var body: some View {
        VStack(spacing: 0) {

            // The shareable card itself
            GeometryReader { geo in
                let size = geo.size.width // Square

                ZStack {
                    // Base card background
                    cardBackground

                    // Radial spotlight tinted to field color
                    RadialGradient(
                        colors: [
                            fieldColor.opacity(0.28),
                            fieldColor.opacity(0.10),
                            Color.clear
                        ],
                        center: .init(x: 0.5, y: 0.25),
                        startRadius: 0,
                        endRadius: size * 0.72
                    )

                    // Squiggle strip at bottom of card
                    VStack(spacing: 0) {
                        Spacer()
                        CardSquiggle(color: fieldColor)
                            .frame(height: 130)
                            .opacity(0.26)
                    }

                    // Content overlay
                    VStack(spacing: 0) {
                        // Share button pinned to top right
                        HStack {
                            Spacer()
                            Button {
                                Task { @MainActor in
                                    let snapshot = QuoteCardSnapshot(
                                        quote: quote,
                                        fieldColor: fieldColor,
                                        cardBackground: cardBackground
                                    )
                                    .frame(width: 600, height: 600)
                                    let renderer = ImageRenderer(content: snapshot)
                                    renderer.scale = 3
                                    if let image = renderer.uiImage {
                                        shareItems = [image]
                                    } else {
                                        shareItems = [shareText]
                                    }
                                    showShareSheet = true
                                }
                            } label: {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundColor(fieldColor)
                                    .padding(2)
                            }
                        }

                        // Quote + author flow together
                        Text("\"\(quote.text)\"")
                            .font(.system(size: 26, weight: .regular, design: .serif))
                            .italic()
                            .foregroundColor(MirrorTheme.Colors.navy)
                            .lineSpacing(6)
                            .multilineTextAlignment(.leading)
                            .minimumScaleFactor(0.5)
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                            .padding(.top, 12)

                        Text("— \(quote.author)")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.6))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 10)

                        Spacer()

                        // Brand mark — icon + handle
                        HStack(spacing: 7) {
                            Image("MirrorIcon")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 20, height: 20)
                                .clipShape(RoundedRectangle(cornerRadius: 5))

                            Text("@mirrorapp")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .padding(28)
                }
                .frame(width: size, height: size)
                .background(cardBackground)
                .cornerRadius(24)
                .shadow(color: MirrorTheme.Colors.navy.opacity(0.1), radius: 24, x: 0, y: 8)
            }
            .aspectRatio(1, contentMode: .fit)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: shareItems)
                .presentationDetents([.medium, .large])
        }
    }

    private var shareText: String {
        "\"\(quote.text)\"\n— \(quote.author)\n\nvia @mirrorapp"
    }

    private var fieldColor: Color {
        switch quote.field {
        case .notice: return MirrorTheme.Colors.cobalt
        case .hold:   return MirrorTheme.Colors.coral
        case .begin:  return MirrorTheme.Colors.citrus
        }
    }

    private var cardBackground: Color {
        switch quote.field {
        case .notice: return Color(hex: "#ECEFFE") // soft periwinkle
        case .hold:   return Color(hex: "#FEF0EB") // soft blush
        case .begin:  return Color(hex: "#FAFDE8") // soft citrus cream
        }
    }

}

// MARK: — Card Squiggle
// Cycles through all 4 squiggles daily. Full height always visible; only the
// entering edge (left or right) is clipped — never top or bottom.
struct CardSquiggle: View {
    var color: Color  // kept for API compatibility, not used

    private static let names = ["Squiggles01", "Squiggles02", "Squiggles03", "Squiggles04"]

    private var day: Int {
        Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
    }
    private var name: String { Self.names[day % 4] }
    private var enterFromRight: Bool { day % 2 == 0 }
    // 30–58% of the squiggle hidden behind the entering edge
    private var hiddenFraction: CGFloat { 0.30 + CGFloat((day * 13) % 28) / 100 }

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = h * (492.941 / 354.6421)  // preserve aspect ratio, fit to height exactly
            let x: CGFloat = enterFromRight
                ? geo.size.width - w * (1 - hiddenFraction)   // peeks in from right
                : -(w * hiddenFraction)                        // peeks in from left

            Image(name)
                .resizable()
                .renderingMode(.original)
                .frame(width: w, height: h)
                .offset(x: x)
        }
        .clipped()
    }
}

// MARK: — Chapter Indicator
struct ChapterIndicator: View {
    let chapter: LifeChapter
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR CHAPTER")
                        .font(MirrorTheme.Fonts.workSans(10))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                    
                    Text(chapter.rawValue)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(MirrorTheme.Colors.navy)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.3))
            }
            .padding(18)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: MirrorTheme.Colors.navy.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: — Profile View
struct ProfileView: View {
    @EnvironmentObject var store: MirrorStore
    @Binding var showChapterPicker: Bool
    @State private var showResetConfirm = false
    @State private var showResetSuccess = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Header
                Text("You")
                    .font(.system(size: 36, weight: .regular, design: .serif))
                    .foregroundColor(MirrorTheme.Colors.navy)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    .padding(.top, 56)
                
                // Stats card
                VStack(spacing: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(store.entries.count)")
                                .font(.system(size: 32, weight: .semibold, design: .rounded))
                                .foregroundColor(MirrorTheme.Colors.coral)
                            Text("Total entries")
                                .font(.system(size: 13))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        }

                        Spacer()

                        VStack(spacing: 4) {
                            Text("\(store.entries.filter { $0.actionComplete }.count)")
                                .font(.system(size: 32, weight: .semibold, design: .rounded))
                                .foregroundColor(MirrorTheme.Colors.citrusDark)
                            Text("Actions done")
                                .font(.system(size: 13))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("\(store.streak)")
                                .font(.system(size: 32, weight: .semibold, design: .rounded))
                                .foregroundColor(MirrorTheme.Colors.cobalt)
                            Text("Day streak")
                                .font(.system(size: 13))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        }
                    }
                }
                .padding(24)
                .background(Color.white)
                .cornerRadius(18)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(MirrorTheme.Colors.navy.opacity(0.08), lineWidth: 0.5)
                )
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 24)
                
                // Chapter selector
                Button(action: { showChapterPicker = true }) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("YOUR CHAPTER")
                                .font(MirrorTheme.Fonts.workSans(10))
                                .tracking(1.5)
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))

                            Text(store.currentChapter.rawValue)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(MirrorTheme.Colors.navy)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.3))
                    }
                    .padding(18)
                    .background(Color.white)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(MirrorTheme.Colors.navy.opacity(0.08), lineWidth: 0.5)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 16)

                // ── QUOTE SOURCES ──────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    Text("QUOTE SOURCES")
                        .font(MirrorTheme.Fonts.workSans(10))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.35))
                        .padding(.bottom, 10)

                    Text("Mirror curates quotes from coaches, authors, and thinkers whose work we admire. All quotes remain the intellectual property of their respective authors.")
                        .font(MirrorTheme.Fonts.workSans(12))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 14)

                    VStack(spacing: 1) {
                        ProfileSourceRow(name: "iPEC Coaching", url: "https://ipeccoaching.com")
                        ProfileSourceRow(name: "Simon Sinek", url: "https://simonsinek.com")
                        ProfileSourceRow(name: "Brené Brown", url: "https://brenebrown.com")
                        ProfileSourceRow(name: "Adam Grant", url: "https://adamgrant.net")
                        ProfileSourceRow(name: "The Isolation Journals", url: "https://www.theisolationjournals.com")
                    }
                    .background(Color.white)
                    .cornerRadius(14)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(MirrorTheme.Colors.navy.opacity(0.07), lineWidth: 0.5))
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 28)

                // ── FEEDBACK ───────────────────────────────
                VStack(alignment: .leading, spacing: 0) {
                    Text("FEEDBACK")
                        .font(MirrorTheme.Fonts.workSans(10))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.35))
                        .padding(.bottom, 10)

                    VStack(spacing: 1) {
                        // Replace the URL below with your feedback form link
                        if let feedbackURL = URL(string: "mailto:feedback@musecoaching.com?subject=Mirror%20Feedback") {
                            Link(destination: feedbackURL) {
                                ProfileLinkRow(icon: "envelope", label: "Share feedback")
                            }
                        }
                        // Replace the URL below with your feature request form link
                        if let requestURL = URL(string: "mailto:feedback@musecoaching.com?subject=Mirror%20Feature%20Request") {
                            Link(destination: requestURL) {
                                ProfileLinkRow(icon: "lightbulb", label: "Request a feature")
                            }
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(14)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(MirrorTheme.Colors.navy.opacity(0.07), lineWidth: 0.5))
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 24)

                // ── DEV TOOLS (Debug builds only — hidden in TestFlight & App Store) ──
                #if DEBUG
                VStack(alignment: .leading, spacing: 12) {
                    Text("DEVELOPER TOOLS")
                        .font(MirrorTheme.Fonts.workSans(10))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.35))
                        .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                        .padding(.top, 24)

                    // Reset today's entry
                    Button(action: { showResetConfirm = true }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 14))
                            Text("Reset today's entry")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(MirrorTheme.Colors.coral)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(MirrorTheme.Colors.coral.opacity(0.08))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(MirrorTheme.Colors.coral.opacity(0.25), lineWidth: 0.5))
                    }
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

                    // Shuffle quote
                    Button(action: { store.shuffleQuote() }) {
                        HStack {
                            Image(systemName: "shuffle")
                                .font(.system(size: 14))
                            Text("Shuffle today's quote")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(MirrorTheme.Colors.cobalt)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(MirrorTheme.Colors.cobalt.opacity(0.08))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(MirrorTheme.Colors.cobalt.opacity(0.25), lineWidth: 0.5))
                    }
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

                    // Reset onboarding
                    Button(action: { store.resetOnboarding() }) {
                        HStack {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 14))
                            Text("Re-run onboarding")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(MirrorTheme.Colors.citrusDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(MirrorTheme.Colors.citrus.opacity(0.12))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(MirrorTheme.Colors.citrus.opacity(0.3), lineWidth: 0.5))
                    }
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

                    // Time of day simulator
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Simulate time of day")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                            .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

                        HStack(spacing: 8) {
                            ForEach([("Morning", 9), ("Afternoon", 14), ("Evening", 19), ("Night", 1)], id: \.0) { label, hour in
                                Button(action: { store.setDebugHour(hour) }) {
                                    Text(label)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(store.debugHour == hour ? .white : MirrorTheme.Colors.navy.opacity(0.6))
                                        .padding(.vertical, 8)
                                        .frame(maxWidth: .infinity)
                                        .background(store.debugHour == hour ? MirrorTheme.Colors.navy : MirrorTheme.Colors.navy.opacity(0.06))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

                        Button(action: { store.setDebugHour(nil) }) {
                            Text("Use real time")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(store.debugHour == nil ? .white : MirrorTheme.Colors.navy.opacity(0.6))
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity)
                                .background(store.debugHour == nil ? MirrorTheme.Colors.navy.opacity(0.5) : MirrorTheme.Colors.navy.opacity(0.06))
                                .cornerRadius(10)
                        }
                        .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    }
                }
                #endif
                Spacer(minLength: 110)
                            }
                        }
                        .confirmationDialog(
                            "Reset today's entry?",
                            isPresented: $showResetConfirm,
                            titleVisibility: .visible
                        ) {
                            Button("Reset", role: .destructive) {
                                store.resetTodaysEntry()
                                showResetSuccess = true
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This will delete your entry for today so you can start fresh.")
                        }
                        .alert("Reset complete", isPresented: $showResetSuccess) {
                            Button("OK", role: .cancel) {}
                        } message: {
                            Text("Today's entry has been cleared. Go back to Home to begin again.")
                        }
                    }
                }

// MARK: — Profile Source Row
private struct ProfileSourceRow: View {
    let name: String
    let url: String

    var body: some View {
        if let dest = URL(string: url) {
            Link(destination: dest) {
                HStack {
                    Text(name)
                        .font(MirrorTheme.Fonts.workSans(14))
                        .foregroundColor(MirrorTheme.Colors.navy)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.3))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
        }
    }
}

// MARK: — Profile Link Row
private struct ProfileLinkRow: View {
    let icon: String
    let label: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(MirrorTheme.Colors.cobalt)
                .frame(width: 20)
            Text(label)
                .font(MirrorTheme.Fonts.workSans(14))
                .foregroundColor(MirrorTheme.Colors.navy)
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.3))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}

                // MARK: — Today Action Card
struct TodayActionCard: View {
    let entry: DailyEntry
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: entry.actionComplete ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(entry.actionComplete ? MirrorTheme.Colors.cobalt : MirrorTheme.Colors.navy.opacity(0.25))

                VStack(alignment: .leading, spacing: 4) {
                    Text("TODAY'S INTENTION")
                        .font(MirrorTheme.Fonts.workSans(9))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))

                    Text(entry.beginResponse)
                        .font(.system(size: 15))
                        .foregroundColor(entry.actionComplete ? MirrorTheme.Colors.navy.opacity(0.35) : MirrorTheme.Colors.navy)
                        .strikethrough(entry.actionComplete, color: MirrorTheme.Colors.navy.opacity(0.35))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                }

                Spacer()
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(entry.actionComplete ? MirrorTheme.Colors.cobalt.opacity(0.06) : Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        entry.actionComplete ? MirrorTheme.Colors.cobalt.opacity(0.2) : MirrorTheme.Colors.navy.opacity(0.08),
                        lineWidth: 0.5
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: — Entry Row
struct EntryRow: View {
    let entry: DailyEntry
    let onToggleAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Date + chevron (signals tappable)
            HStack {
                Text(entry.formattedDate)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.2))
            }

            // Quote
            Text("\"\(entry.quote.text)\"")
                .font(.system(size: 13, weight: .regular, design: .serif))
                .italic()
                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.45))
                .lineLimit(2)
                .lineSpacing(2)

            // Action to check off
            if !entry.beginResponse.isEmpty {
                Rectangle()
                    .fill(MirrorTheme.Colors.navy.opacity(0.07))
                    .frame(height: 0.5)

                HStack(alignment: .center, spacing: 10) {
                    Button(action: onToggleAction) {
                        Image(systemName: entry.actionComplete ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundColor(entry.actionComplete ? MirrorTheme.Colors.cobalt : MirrorTheme.Colors.navy.opacity(0.2))
                    }
                    .buttonStyle(.plain)
                    .frame(width: 20, height: 20)

                    Text(entry.beginResponse)
                        .font(.system(size: 14))
                        .foregroundColor(entry.actionComplete ? MirrorTheme.Colors.navy.opacity(0.35) : MirrorTheme.Colors.navy.opacity(0.8))
                        .strikethrough(entry.actionComplete, color: MirrorTheme.Colors.navy.opacity(0.35))
                        .lineLimit(3)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: MirrorTheme.Colors.navy.opacity(0.06), radius: 10, x: 0, y: 3)
    }

    private var fieldColor: Color {
        switch entry.quote.field {
        case .notice: return MirrorTheme.Colors.cobalt
        case .hold:   return MirrorTheme.Colors.coral
        case .begin:  return MirrorTheme.Colors.citrus
        }
    }
}

// MARK: — Chapter Picker
struct ChapterPickerView: View {
    @EnvironmentObject var store: MirrorStore
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            MirrorTheme.Colors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                    }
                    Spacer()
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 24)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("What chapter are you in?")
                                .font(.system(size: 32, weight: .regular, design: .serif))
                                .foregroundColor(MirrorTheme.Colors.navy)
                            
                            Text("Choose the one that feels most true right now.")
                                .font(.system(size: 15))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        }
                        .padding(.top, 16)
                        
                        VStack(spacing: 12) {
                            ForEach(LifeChapter.allCases, id: \.self) { chapter in
                                ChapterOptionButton(
                                    chapter: chapter,
                                    isSelected: store.currentChapter == chapter,
                                    onTap: {
                                        store.currentChapter = chapter
                                        UserDefaults.standard.set(chapter.rawValue, forKey: "mirror_chapter")
                                        dismiss()
                                    }
                                )
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                }
            }
        }
    }
}

// MARK: — Chapter Option Button
struct ChapterOptionButton: View {
    let chapter: LifeChapter
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Circle()
                    .fill(isSelected ? Color(hex: chapter.accentColor) : MirrorTheme.Colors.navy.opacity(0.1))
                    .frame(width: 12, height: 12)
                
                Text(chapter.rawValue)
                    .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(MirrorTheme.Colors.navy)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: chapter.accentColor))
                }
            }
            .padding(20)
            .background(
                isSelected 
                    ? Color(hex: chapter.accentColor).opacity(0.1)
                    : Color.white
            )
            .cornerRadius(16)
            .shadow(color: isSelected ? Color(hex: chapter.accentColor).opacity(0.2) : MirrorTheme.Colors.navy.opacity(0.04), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ContentView()
        .environmentObject(MirrorStore())
}
