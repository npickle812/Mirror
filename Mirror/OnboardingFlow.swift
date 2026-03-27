import SwiftUI
import UserNotifications

// MARK: — Onboarding Flow
struct OnboardingFlow: View {
    @EnvironmentObject var store: MirrorStore
    @State private var step: Step = .welcome
    @State private var selectedChapter: LifeChapter = .growing
    @State private var reminderTime = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
    @State private var permissionDenied = false

    enum Step: Int { case welcome = 0, chapter = 1, notification = 2 }

    var body: some View {
        ZStack(alignment: .top) {
            MirrorTheme.Colors.background.ignoresSafeArea()

            // Transitioning screen content
            ZStack {
                switch step {
                case .welcome:
                    WelcomeScreen { withAnimation(.easeInOut(duration: 0.3)) { step = .chapter } }
                        .transition(.asymmetric(insertion: .opacity, removal: .opacity))
                case .chapter:
                    OnboardingChapterScreen(selectedChapter: $selectedChapter)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                case .notification:
                    NotificationSetupScreen(reminderTime: $reminderTime, permissionDenied: permissionDenied, onSkip: { store.completeOnboarding() })
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                }
            }
            .animation(.easeInOut(duration: 0.3), value: step)

            // Sticky logo + progress dots — visible for steps 1 & 2
            if step != .welcome {
                HStack(alignment: .center) {
                    Image("MirrorLogoLight")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 26)
                    Spacer()
                    OnboardingProgressDots(total: 2, current: step.rawValue - 1)
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 56)
                .transition(.opacity)
            }
        }
        // Sticky bottom bar — visible for steps 1 & 2
        .overlay(alignment: .bottom) {
            if step != .welcome {
                stickyBottomBar
                    .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private var stickyBottomBar: some View {
        switch step {
        case .chapter:
            OnboardingBottomBar(
                ctaLabel: "Continue",
                ctaEnabled: true,
                onCTA: {
                    store.currentChapter = selectedChapter
                    UserDefaults.standard.set(selectedChapter.rawValue, forKey: "mirror_chapter")
                    withAnimation(.easeInOut(duration: 0.3)) { step = .notification }
                }
            )
        case .notification:
            OnboardingBottomBar(
                ctaLabel: "Set reminder",
                ctaEnabled: true,
                onCTA: requestAndSchedule
            )
        default:
            EmptyView()
        }
    }

    private func requestAndSchedule() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                if granted {
                    scheduleNotification(at: reminderTime)
                    store.completeOnboarding()
                } else {
                    withAnimation { permissionDenied = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { store.completeOnboarding() }
                }
            }
        }
    }

    private func scheduleNotification(at time: Date) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Time to reflect."
        content.body = "What would my next best self do today?"
        content.sound = .default

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: "mirror_daily_reminder",
            content: content,
            trigger: trigger
        )
        center.removePendingNotificationRequests(withIdentifiers: ["mirror_daily_reminder"])
        center.add(request)
        UserDefaults.standard.set(time.timeIntervalSince1970, forKey: "mirror_reminder_time")
    }
}

// MARK: — Progress Dots
private struct OnboardingProgressDots: View {
    let total: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i == current ? MirrorTheme.Colors.navy : MirrorTheme.Colors.navy.opacity(0.15))
                    .frame(width: i == current ? 22 : 6, height: 6)
                    .animation(.easeInOut(duration: 0.25), value: current)
            }
        }
    }
}

// MARK: — Onboarding Bottom Bar
private struct OnboardingBottomBar: View {
    let ctaLabel: String
    let ctaEnabled: Bool
    let onCTA: () -> Void

    var body: some View {
        Button(action: onCTA) {
            Text(ctaLabel)
                .font(MirrorTheme.Fonts.workSans(17, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(ctaEnabled ? MirrorTheme.Colors.coral : MirrorTheme.Colors.navy.opacity(0.2))
                .clipShape(Capsule())
                .animation(.easeInOut(duration: 0.2), value: ctaEnabled)
        }
        .disabled(!ctaEnabled)
        .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
        .padding(.vertical, 16)
        .padding(.bottom, 20)
        .background(MirrorTheme.Colors.background)
    }
}

// MARK: — Welcome Screen
struct WelcomeScreen: View {
    let onNext: () -> Void
    @State private var appeared = false
    @State private var illuOpacities: [Double] = [1, 0, 0, 0]

    private let illustrations = ["IlluComposite", "IlluHeart", "IlluGrowth", "IlluChecklist"]

    var body: some View {
        ZStack {
            MirrorTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Illustration — smaller hero
                ZStack {
                    ForEach(illustrations.indices, id: \.self) { i in
                        Image(illustrations[i])
                            .resizable()
                            .scaledToFit()
                            .opacity(illuOpacities[i])
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.top, 48)
                .opacity(appeared ? 1 : 0)
                .animation(.easeOut(duration: 0.35).delay(0.1), value: appeared)

                // App icon + wordmark
                VStack(spacing: 14) {
                    Image("MirrorIcon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .shadow(color: MirrorTheme.Colors.navy.opacity(0.12), radius: 14, x: 0, y: 5)

                    Image("MirrorLogoLight")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 32)
                }
                .padding(.top, 20)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)
                .animation(.easeOut(duration: 0.35).delay(0.2), value: appeared)

                // Tagline
                Text("A daily reflection practice\nfor curious minds.")
                    .font(MirrorTheme.Fonts.lora(17, italic: true))
                    .foregroundColor(MirrorTheme.Colors.navy.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 16)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.35).delay(0.32), value: appeared)

                Spacer()

                // CTA
                Button(action: onNext) {
                    Text("Get started")
                        .font(MirrorTheme.Fonts.workSans(17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(MirrorTheme.Colors.coral)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                .padding(.bottom, 48)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
                .animation(.easeOut(duration: 0.35).delay(0.44), value: appeared)
            }
        }
        .onAppear {
            appeared = true
            startIllustrationCycle()
        }
    }

    private func startIllustrationCycle() {
        func crossfade(from: Int, to: Int, after delay: Double) {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    illuOpacities[from] = 0
                    illuOpacities[to] = 1
                }
            }
        }
        crossfade(from: 0, to: 1, after: 1.2)
        crossfade(from: 1, to: 2, after: 2.4)
        crossfade(from: 2, to: 3, after: 3.6)
        crossfade(from: 3, to: 0, after: 4.8)
    }
}

// MARK: — Chapter Selection Screen (content only — logo + bar are sticky in parent)
struct OnboardingChapterScreen: View {
    @Binding var selectedChapter: LifeChapter

    var body: some View {
        ZStack {
            MirrorTheme.Colors.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Space for sticky logo
                    Color.clear.frame(height: 120)

                    Text("CHAPTER")
                        .font(MirrorTheme.Fonts.workSans(10))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.coral)

                    Text("What chapter are you in?")
                        .font(MirrorTheme.Fonts.lora(34))
                        .foregroundColor(MirrorTheme.Colors.navy)
                        .lineSpacing(3)
                        .padding(.top, 6)

                    Text("Choose the one that feels most true right now.")
                        .font(MirrorTheme.Fonts.workSans(14))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        .padding(.top, 8)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(spacing: 10) {
                        ForEach(LifeChapter.allCases, id: \.self) { chapter in
                            OnboardingChapterCard(
                                chapter: chapter,
                                isSelected: selectedChapter == chapter,
                                onTap: { selectedChapter = chapter }
                            )
                        }
                    }
                    .padding(.top, 24)

                    // Space for sticky bottom bar
                    Color.clear.frame(height: 100)
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
            }
        }
    }
}

// MARK: — Onboarding Chapter Card
struct OnboardingChapterCard: View {
    let chapter: LifeChapter
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Circle()
                    .fill(isSelected ? Color(hex: chapter.accentColor) : MirrorTheme.Colors.navy.opacity(0.12))
                    .frame(width: 10, height: 10)
                    .animation(.easeInOut(duration: 0.18), value: isSelected)

                VStack(alignment: .leading, spacing: 3) {
                    Text(chapter.rawValue)
                        .font(MirrorTheme.Fonts.lora(17))
                        .foregroundColor(MirrorTheme.Colors.navy)

                    Text(chapterDescription)
                        .font(MirrorTheme.Fonts.workSans(12))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.45))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: chapter.accentColor))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(isSelected ? Color(hex: chapter.accentColor).opacity(0.07) : Color.white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? Color(hex: chapter.accentColor).opacity(0.4) : MirrorTheme.Colors.navy.opacity(0.06),
                        lineWidth: isSelected ? 1 : 0.5
                    )
            )
            .animation(.easeInOut(duration: 0.18), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var chapterDescription: String {
        switch chapter {
        case .inTransition:   return "It's ok to not have it figured out"
        case .findingFooting: return "Building clarity on what's true"
        case .growing:        return "Action-oriented, forward motion"
        case .leading:        return "Identity at scale, for others"
        }
    }
}

// MARK: — Notification Setup Screen (content only — logo + bar are sticky in parent)
struct NotificationSetupScreen: View {
    @Binding var reminderTime: Date
    let permissionDenied: Bool
    var onSkip: (() -> Void)? = nil

    var body: some View {
        ZStack {
            MirrorTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    // Space for sticky logo
                    Color.clear.frame(height: 120)

                    Text("DAILY REMINDER")
                        .font(MirrorTheme.Fonts.workSans(10))
                        .tracking(1.5)
                        .foregroundColor(MirrorTheme.Colors.cobalt)

                    Text("Your daily moment")
                        .font(MirrorTheme.Fonts.lora(34))
                        .foregroundColor(MirrorTheme.Colors.navy)
                        .lineSpacing(3)
                        .padding(.top, 6)

                    Text("When do you want Mirror to invite you to reflect?")
                        .font(MirrorTheme.Fonts.workSans(14))
                        .foregroundColor(MirrorTheme.Colors.navy.opacity(0.5))
                        .padding(.top, 8)
                        .fixedSize(horizontal: false, vertical: true)

                    if let skip = onSkip {
                        Button(action: skip) {
                            Text("Maybe later")
                                .font(MirrorTheme.Fonts.workSans(13))
                                .foregroundColor(MirrorTheme.Colors.navy.opacity(0.38))
                                .underline()
                        }
                        .padding(.top, 12)
                    }
                }
                .padding(.horizontal, MirrorTheme.Spacing.screenPadding)

                Spacer()

                DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)

                Spacer()

                if permissionDenied {
                    Text("Notifications are turned off. Enable them in Settings > Mirror.")
                        .font(MirrorTheme.Fonts.workSans(12))
                        .foregroundColor(MirrorTheme.Colors.coral)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, MirrorTheme.Spacing.screenPadding)
                        .padding(.bottom, 8)
                        .transition(.opacity)
                }

                // Space for sticky bottom bar
                Color.clear.frame(height: 96)
            }
        }
    }
}
