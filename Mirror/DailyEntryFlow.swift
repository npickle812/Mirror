import SwiftUI

// MARK: — Entry Flow Container
struct DailyEntryFlow: View {
    var onComplete: () -> Void = {}
    @EnvironmentObject var store: MirrorStore
    @Environment(\.dismiss) var dismiss

    @State private var currentStep: Int = 0
    @State private var noticeText: String = ""
    @State private var holdText: String = ""
    @State private var beginText: String = ""
    @State private var showCompletion: Bool = false

    let fields: [EntryField] = [.notice, .hold, .begin]

    var body: some View {
        ZStack {
            MirrorTheme.Colors.background.ignoresSafeArea()

            // White fill so the panel looks flush to the screen bottom
            VStack {
                Spacer()
                Color.white
                    .frame(maxWidth: .infinity)
                    .ignoresSafeArea(edges: .bottom)
                    .frame(height: 60)
            }

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button(action: { handleBack() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                    }
                    Spacer()
                    Text(store.todaysQuote.formattedDate ?? "Today")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.38))
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.35))
                    }
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 16)

                // Progress dots — pinned outside TabView
                EntryProgressDots(currentStep: currentStep, fields: fields)
                    .padding(.top, 14)

                // Quote — static, shown across all three steps
                VStack(alignment: .leading, spacing: 8) {
                    Text("\"\(store.todaysQuote.text)\"")
                        .font(.system(size: 17, weight: .regular, design: .serif))
                        .italic()
                        .foregroundColor(MirrorTheme.Colors.navy)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("— \(store.todaysQuote.author)")
                        .font(MirrorTheme.Fonts.workSans(11))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 20)
                .padding(.bottom, 24)

                // White panel — question + input for each step
                TabView(selection: $currentStep) {
                    ForEach(fields.indices, id: \.self) { idx in
                        FieldScreen(
                            field: fields[idx],
                            text: binding(for: fields[idx])
                        )
                        .tag(idx)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .background(Color.white)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28))
                .shadow(color: MirrorTheme.Colors.navy.opacity(0.07), radius: 16, x: 0, y: -4)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                Button(action: handleNext) {
                    Text(currentStep == fields.count - 1 ? "Save entry" : "Next →")
                        .font(MirrorTheme.Fonts.workSans(13, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 13)
                        .background(MirrorTheme.Colors.coral)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
            .padding(.vertical, 12)
            .background(Color.white)
        }
        .onAppear {
            loadExistingEntry()
        }
        .sheet(isPresented: $showCompletion) {
            EntryCompleteView(onDismiss: {
                dismiss()
                onComplete()
            })
            .environmentObject(store)
        }
    }
    
    private func loadExistingEntry() {
        // Load today's entry if it exists
        if let todaysEntry = store.todaysEntry {
            noticeText = todaysEntry.noticeResponse
            holdText = todaysEntry.holdResponse
            beginText = todaysEntry.beginResponse
        }
    }

    private func binding(for field: EntryField) -> Binding<String> {
        switch field {
        case .notice: return $noticeText
        case .hold:   return $holdText
        case .begin:  return $beginText
        }
    }

    private func handleNext() {
        if currentStep < fields.count - 1 {
            currentStep += 1
        } else {
            saveEntry()
        }
    }

    private func handleBack() {
        if currentStep > 0 {
            currentStep -= 1
        } else {
            dismiss()
        }
    }

    private func saveEntry() {
        let entry = DailyEntry(
            quote: store.todaysQuote,
            chapter: store.currentChapter,
            noticeResponse: noticeText,
            holdResponse: holdText,
            beginResponse: beginText,
            isComplete: true
        )
        store.saveEntry(entry)
        showCompletion = true
    }
}

// MARK: — Progress Dots (Entry Flow)
struct EntryProgressDots: View {
    let currentStep: Int
    let fields: [EntryField]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(fields.indices, id: \.self) { idx in
                Capsule()
                    .fill(dotColor(for: idx))
                    .frame(width: idx == currentStep ? 28 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.25), value: currentStep)
            }
        }
    }

    private func dotColor(for idx: Int) -> Color {
        if idx < currentStep  { return MirrorTheme.Colors.cobalt }
        if idx == currentStep { return MirrorTheme.Colors.coral }
        return MirrorTheme.Colors.navy.opacity(0.15)
    }
}

// MARK: — Field Screen
struct FieldScreen: View {
    let field: EntryField
    @Binding var text: String

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Static header — stays visible, never scrolled away by keyboard
            VStack(alignment: .leading, spacing: 0) {
                // Field label
                HStack(spacing: 6) {
                    Circle()
                        .fill(fieldColor)
                        .frame(width: 7, height: 7)
                    Text(field.rawValue.uppercased())
                        .font(MirrorTheme.Fonts.workSans(10, weight: .medium))
                        .tracking(1.2)
                        .foregroundColor(fieldTextColor)
                }
                .padding(.top, 24)

                // Question
                Text(field.question)
                    .font(MirrorTheme.Fonts.lora(22))
                    .foregroundColor(MirrorTheme.Colors.navy)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 14)

                // Subtext
                Text(field.subtext)
                    .font(MirrorTheme.Fonts.workSans(13))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 6)

                // Thin separator
                Rectangle()
                    .fill(MirrorTheme.Colors.navy.opacity(0.08))
                    .frame(height: 0.5)
                    .padding(.top, 20)
            }
            .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

            // Text input — fills remaining space, TextEditor scrolls internally for long text
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(field.placeholder)
                        .font(MirrorTheme.Fonts.workSans(15))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.3))
                        .padding(.top, 8)
                        .padding(.leading, 5)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $text)
                    .font(MirrorTheme.Fonts.workSans(15))
                    .foregroundColor(MirrorTheme.Colors.navy)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .focused($isFocused)
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
            .padding(.top, 8)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isFocused = true
            }
        }
    }

    private var fieldColor: Color {
        switch field {
        case .notice: return MirrorTheme.Colors.cobalt
        case .hold:   return MirrorTheme.Colors.coral
        case .begin:  return MirrorTheme.Colors.citrus
        }
    }

    private var fieldTextColor: Color {
        switch field {
        case .notice: return MirrorTheme.Colors.cobalt
        case .hold:   return MirrorTheme.Colors.coral
        case .begin:  return MirrorTheme.Colors.citrusDark
        }
    }
}

// MARK: — Entry Complete
struct EntryCompleteView: View {
    @EnvironmentObject var store: MirrorStore
    @Environment(\.dismiss) var dismiss
    let onDismiss: () -> Void

    @State private var appeared = false
    @State private var checkTrim: CGFloat = 0
    @State private var checkmarkScale: CGFloat = 0

    private var celebrationTitle: String {
        let messages = [
            "You showed up.", "That's the work.", "You chose yourself.",
            "Keep going.", "This is the practice.", "One day at a time.",
            "You're doing it.", "That mattered."
        ]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return messages[day % messages.count]
    }

    private var celebrationSubtitle: String {
        let messages = [
            "Reflection is how we grow.", "That's the whole practice.",
            "Every entry is a step forward.", "You're building something real.",
            "Small moments create big shifts.", "This is what growth looks like.",
            "Showing up is the hardest part.", "The work continues to work on you."
        ]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return messages[(day + 3) % messages.count]
    }

    var body: some View {
        ZStack {
            MirrorTheme.Colors.navy.ignoresSafeArea()

            // Subtle background squiggle
            Image("Squiggles04")
                .resizable()
                .renderingMode(.original)
                .scaledToFill()
                .frame(width: 520)
                .offset(x: 60, y: 180)
                .rotationEffect(.degrees(-15))
                .opacity(0.18)
                .ignoresSafeArea()
                .clipped()

            VStack(spacing: 0) {
                Spacer()

                // Animated check circle
                ZStack {
                    Circle()
                        .trim(from: 0, to: checkTrim)
                        .stroke(MirrorTheme.Colors.coral,
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        .frame(width: 64, height: 64)
                        .rotationEffect(.degrees(-90))

                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(MirrorTheme.Colors.coral)
                        .scaleEffect(checkmarkScale)
                }
                .opacity(appeared ? 1 : 0)

                Text("\(store.streak) day streak")
                    .font(MirrorTheme.Fonts.workSans(12, weight: .semibold))
                    .tracking(1.0)
                    .foregroundColor(MirrorTheme.Colors.coral)
                    .padding(.top, 20)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.5), value: appeared)

                Text(celebrationTitle)
                    .font(MirrorTheme.Fonts.lora(38))
                    .foregroundColor(MirrorTheme.Colors.cream)
                    .multilineTextAlignment(.center)
                    .padding(.top, 24)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 10)
                    .animation(.easeOut(duration: 0.5).delay(0.3), value: appeared)

                Text(celebrationSubtitle)
                    .font(MirrorTheme.Fonts.workSans(15))
                    .foregroundColor(MirrorTheme.Colors.cream.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)
                    .padding(.horizontal, 40)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: appeared)

                if let entry = store.todaysEntry, !entry.beginResponse.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("TODAY'S INTENTION")
                            .font(MirrorTheme.Fonts.workSans(9, weight: .bold))
                            .tracking(1.5)
                            .foregroundColor(MirrorTheme.Colors.periwinkle.opacity(0.7))
                        Text(entry.beginResponse)
                            .font(MirrorTheme.Fonts.workSans(15))
                            .foregroundColor(MirrorTheme.Colors.cream.opacity(0.8))
                            .lineSpacing(4)
                            .lineLimit(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 0.5))
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                    .padding(.top, 32)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.6), value: appeared)
                }

                Spacer()
            }
        }
        .onAppear {
            appeared = true
            withAnimation(.easeInOut(duration: 0.5).delay(0.15)) {
                checkTrim = 1
            }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55).delay(0.6)) {
                checkmarkScale = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
                onDismiss()
            }
        }
    }
}


// MARK: — Diary View (Read-only view of completed entry)
struct DiaryView: View {
    @EnvironmentObject var store: MirrorStore
    @Environment(\.dismiss) var dismiss
    let entry: DailyEntry
    @State private var showEditFlow = false
    
    var body: some View {
        ZStack {
            MirrorTheme.Colors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                    }
                    Spacer()
                    Text(entry.formattedDate)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.38))
                    Spacer()
                    
                    // Edit button (only for today's entry)
                    if Calendar.current.isDateInToday(entry.date) {
                        Button(action: { showEditFlow = true }) {
                            Text("Edit")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(MirrorTheme.Colors.coral)
                        }
                    } else {
                        Color.clear.frame(width: 40)
                    }
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 16)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        // Quote
                        VStack(alignment: .leading, spacing: 12) {
                            Text("TODAY'S QUOTE")
                                .font(.system(size: 9, weight: .bold))
                                .tracking(1.2)
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))

                            Text("\"\(entry.quote.text)\"")
                                .font(.system(size: 18, weight: .regular, design: .serif))
                                .italic()
                                .foregroundColor(MirrorTheme.Colors.navy)
                                .lineSpacing(4)
                            
                            Text("— \(entry.quote.author)")
                                .font(.system(size: 12))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.4))
                        }
                        .padding(.top, 40)

                        // Notice
                        if !entry.noticeResponse.isEmpty {
                            DiarySection(
                                title: "Notice",
                                color: MirrorTheme.Colors.cobalt,
                                content: entry.noticeResponse
                            )
                        }
                        
                        // Hold
                        if !entry.holdResponse.isEmpty {
                            DiarySection(
                                title: "Hold",
                                color: MirrorTheme.Colors.coral,
                                content: entry.holdResponse
                            )
                        }
                        
                        // Begin
                        if !entry.beginResponse.isEmpty {
                            DiarySection(
                                title: "Begin",
                                color: MirrorTheme.Colors.citrus,
                                content: entry.beginResponse
                            )
                        }
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                }
            }
        }
        .fullScreenCover(isPresented: $showEditFlow) {
            DailyEntryFlow()
                .environmentObject(store)
        }
    }
    
    private var fieldColor: Color {
        switch entry.quote.field {
        case .notice: return MirrorTheme.Colors.cobalt
        case .hold:   return MirrorTheme.Colors.coral
        case .begin:  return MirrorTheme.Colors.citrus
        }
    }
}

struct DiarySection: View {
    let title: String
    let color: Color
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                Text(title.uppercased())
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundColor(color)
            }
            
            Text(content)
                .font(.system(size: 15))
                .foregroundColor(MirrorTheme.Colors.navy)
                .lineSpacing(4)
        }
    }
}

// MARK: — Preview helper
extension MirrorQuote {
    var formattedDate: String? {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d"
        return f.string(from: Date())
    }
}
