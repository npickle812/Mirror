import Foundation

// MARK: — Quote Library
enum QuoteLibrary {

    static let all: [MirrorQuote] = iPEC + sinek + brene + adamGrant + isolationJournals + mirrorOriginals

    // MARK: — Quote selection
    static func quoteForToday(chapter: LifeChapter) -> MirrorQuote {
        let quotes = filteredQuotes(for: chapter)
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return quotes[dayOfYear % quotes.count]
    }

    static func randomQuote(for chapter: LifeChapter) -> MirrorQuote {
        let quotes = filteredQuotes(for: chapter)
        return quotes.randomElement() ?? quotes[0]
    }

    static func filteredQuotes(for chapter: LifeChapter) -> [MirrorQuote] {
        switch chapter {
        case .inTransition:
            return all.filter { $0.tags.contains(where: {
                ["resilience", "presence", "reframe", "trust", "permission",
                 "transition", "courage", "fear", "self-acceptance", "awareness"].contains($0)
            })}
        case .findingFooting:
            return all.filter { $0.tags.contains(where: {
                ["identity", "awareness", "belief", "choice", "authenticity",
                 "beginning", "momentum", "action", "growth", "rethinking"].contains($0)
            })}
        case .growing:
            return all.filter { !$0.isLeadershipTheme }
        case .leading:
            return all
        }
    }

    // MARK: — iPEC Foundation Principles (25)
    static let iPEC: [MirrorQuote] = [
        MirrorQuote(text: "You cannot make a mistake.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["growth", "permission"]),
        MirrorQuote(text: "Each moment describes who you are, and gives you the opportunity to decide if that's who you want to be.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .begin, tags: ["identity", "choice"]),
        MirrorQuote(text: "Absolute passion is the highest form of consciousness.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["energy", "purpose"]),
        MirrorQuote(text: "Our level of true awareness is directly related to our lack of judging.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["awareness", "presence"]),
        MirrorQuote(text: "Each one of us is a perfect, unique energy force.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["identity", "energy"]),
        MirrorQuote(text: "The answers to all questions lie within.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["trust", "inner wisdom"]),
        MirrorQuote(text: "The only constant is change.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["growth", "resilience"]),
        MirrorQuote(text: "Each of us is greater and wiser than we appear to be.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["identity", "potential"]),
        MirrorQuote(text: "All experiences are opportunities for growth.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["reframe", "growth"]),
        MirrorQuote(text: "Life offers neither problems nor challenges, only opportunities.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["reframe", "energy"]),
        MirrorQuote(text: "Life is a perfect adventure; a game that cannot be won or lost, only played.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["play", "perspective"]),
        MirrorQuote(text: "Each person we meet is our teacher and student.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["relationships", "growth"]),
        MirrorQuote(text: "Faith is more powerful than proof.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["trust", "belief"]),
        MirrorQuote(text: "Self-mastery occurs when the ego is transcended.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["growth", "identity"]),
        MirrorQuote(text: "Doing is work, being is effortless.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["presence", "energy"]),
        MirrorQuote(text: "Anyone's journey is as unique and valuable as anyone else's journey.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["comparison", "worth"]),
        MirrorQuote(text: "A purpose can be found in everything that happens.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["meaning", "reframe"]),
        MirrorQuote(text: "Now is all there ever is.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["presence", "mindfulness"]),
        MirrorQuote(text: "Pain is inevitable, suffering is optional.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["resilience", "choice"]),
        MirrorQuote(text: "The best way to teach love is to be love.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .begin, tags: ["values", "integrity"]),
        MirrorQuote(text: "We either grow or die.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .begin, tags: ["growth", "momentum"]),
        MirrorQuote(text: "The greatest freedom is the freedom of choice.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .begin, tags: ["choice", "agency"]),
        MirrorQuote(text: "Energy attracts like energy.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .notice, tags: ["energy", "awareness"]),
        MirrorQuote(text: "We are each here for a special purpose.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["purpose", "identity"]),
        MirrorQuote(text: "Truth is power.", author: "Bruce D. Schneider, iPEC", sourceURL: "https://ipeccoaching.com", field: .hold, tags: ["honesty", "courage"]),
    ]

    // MARK: — Simon Sinek (12)
    static let sinek: [MirrorQuote] = [
        MirrorQuote(text: "Progress is more important than perfection.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .begin, tags: ["growth", "momentum"]),
        MirrorQuote(text: "When in doubt, be yourself.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .hold, tags: ["identity", "authenticity"]),
        MirrorQuote(text: "True strength lies in the courage to admit our weaknesses.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .hold, tags: ["courage", "vulnerability"]),
        MirrorQuote(text: "The goal is not to be perfect by the end. The goal is to be better today.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .begin, tags: ["growth", "progress"]),
        MirrorQuote(text: "Great companies don't hire skilled people and motivate them. Great companies hire motivated people and inspire them.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .notice, tags: ["leadership", "inspiration"], isLeadershipTheme: true),
        MirrorQuote(text: "Money is the fuel to advance a Cause. Money is never a Cause itself.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .hold, tags: ["purpose", "values", "leadership"], isLeadershipTheme: true),
        MirrorQuote(text: "We cannot put a price on our principles. There is no amount of money that can justify doing what we do not believe in.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .hold, tags: ["integrity", "values", "leadership"], isLeadershipTheme: true),
        MirrorQuote(text: "Leadership is not about being in charge. It is about taking care of those in your charge.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .hold, tags: ["leadership", "service"], isLeadershipTheme: true),
        MirrorQuote(text: "Working hard for something we don't care about is called stress. Working hard for something we love is called passion.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .notice, tags: ["purpose", "energy"]),
        MirrorQuote(text: "Dream big. Start small. But most of all, start.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .begin, tags: ["action", "momentum"]),
        MirrorQuote(text: "You don't hire for skills, you hire for attitude. You can always teach skills.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .notice, tags: ["leadership", "values"], isLeadershipTheme: true),
        MirrorQuote(text: "If your words are simple, people can understand them. If they can understand them, they can repeat them. And if they can be repeated, your ideas will spread.", author: "Simon Sinek", sourceHandle: "@simonsinek", sourceURL: "https://instagram.com/simonsinek", field: .begin, tags: ["leadership", "communication"], isLeadershipTheme: true),
    ]

    // MARK: — Brene Brown (18)
    static let brene: [MirrorQuote] = [
        MirrorQuote(text: "Vulnerability is not winning or losing; it's having the courage to show up and be seen when we have no control over the outcome.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["vulnerability", "courage"]),
        MirrorQuote(text: "Owning our story and loving ourselves through that process is the bravest thing we will ever do.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .begin, tags: ["self-acceptance", "courage"]),
        MirrorQuote(text: "You can choose courage or you can choose comfort. You cannot have both.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["courage", "choice"]),
        MirrorQuote(text: "Authenticity is a collection of choices that we make every day. It's about the choice to show up and be real.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["authenticity", "identity"]),
        MirrorQuote(text: "Only when we are brave enough to explore the darkness will we discover the infinite power of our light.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["courage", "shadow work"]),
        MirrorQuote(text: "We cannot selectively numb emotions. When we numb the painful ones, we also numb the positive ones.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["emotions", "awareness"]),
        MirrorQuote(text: "The dark does not destroy the light; it defines it. It's our fear of the dark that casts our joy into the shadows.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["reframe", "fear"]),
        MirrorQuote(text: "I don't have to chase extraordinary moments to find happiness — it's right in front of me if I'm paying attention and practicing gratitude.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .begin, tags: ["presence", "gratitude"]),
        MirrorQuote(text: "Vulnerability sounds like truth and feels like courage. Truth and courage aren't always comfortable, but they're never weakness.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["vulnerability", "courage"]),
        MirrorQuote(text: "True belonging never asks us to change who we are. True belonging requires us to be who we are.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["belonging", "identity"]),
        MirrorQuote(text: "Worthiness doesn't have prerequisites.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["worth", "self-acceptance"]),
        MirrorQuote(text: "Let go of who you think you're supposed to be; embrace who you are.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .begin, tags: ["identity", "authenticity"]),
        MirrorQuote(text: "Talk to yourself like you would to someone you love.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["self-compassion", "inner voice"]),
        MirrorQuote(text: "You are imperfect, you are wired for struggle, but you are worthy of love and belonging.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["worth", "resilience"]),
        MirrorQuote(text: "Courage starts with showing up and letting ourselves be seen.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .begin, tags: ["courage", "presence"]),
        MirrorQuote(text: "Imperfections are not inadequacies; they are reminders that we're all in this together.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["self-compassion", "connection"]),
        MirrorQuote(text: "You either walk inside your story and own it, or you stand outside your story and hustle for your worthiness.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .notice, tags: ["identity", "courage"]),
        MirrorQuote(text: "What we know matters, but who we are matters more.", author: "Brene Brown", sourceURL: "https://brenebrown.com", field: .hold, tags: ["identity", "values"]),
    ]

    // MARK: — Adam Grant (18)
    static let adamGrant: [MirrorQuote] = [
        MirrorQuote(text: "In the deepest sense of the word, a friend is someone who sees more potential in you than you see in yourself.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .hold, tags: ["potential", "relationships"]),
        MirrorQuote(text: "Argue like you're right and listen like you're wrong.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["openness", "growth"]),
        MirrorQuote(text: "The purpose of learning isn't to affirm our beliefs; it's to evolve them.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["growth", "rethinking"]),
        MirrorQuote(text: "Authenticity means erasing the gap between what you firmly believe inside and what you reveal to the outside world.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .begin, tags: ["authenticity", "integrity"]),
        MirrorQuote(text: "Passions are developed, not just discovered.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .hold, tags: ["purpose", "growth"]),
        MirrorQuote(text: "Being original doesn't require being first. It just means being different and better.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .begin, tags: ["originality", "creativity"]),
        MirrorQuote(text: "The most meaningful way to succeed is to help others succeed.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .begin, tags: ["contribution", "leadership"]),
        MirrorQuote(text: "If knowledge is power, knowing what we don't know is wisdom.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["humility", "awareness"]),
        MirrorQuote(text: "Personality is how you respond on a typical day, character is how you show up on a hard day.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["identity", "values"]),
        MirrorQuote(text: "Instead of seeking feedback, ask for advice. Feedback focuses on how well you did last time. Advice shifts attention to how you can do better next time.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .begin, tags: ["growth", "action"]),
        MirrorQuote(text: "What look like differences in natural ability are often differences in opportunity and motivation.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .hold, tags: ["potential", "reframe"]),
        MirrorQuote(text: "Growth is not about the genius you possess — it's about the character you develop.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["growth", "identity"]),
        MirrorQuote(text: "The best way to accelerate growth is to embrace, seek, and amplify discomfort.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .begin, tags: ["growth", "courage"]),
        MirrorQuote(text: "When they define themselves by values rather than opinions, they buy themselves the flexibility to update their practices.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["identity", "values"]),
        MirrorQuote(text: "A hallmark of wisdom is knowing when it's time to abandon some of your most treasured tools — and some of the most cherished parts of your identity.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .hold, tags: ["growth", "rethinking"]),
        MirrorQuote(text: "It is neither work nor play, purpose nor purposelessness that satisfies us. It is the dance between.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .hold, tags: ["purpose", "balance"]),
        MirrorQuote(text: "What we want to attain is confident humility: having faith in our capability while appreciating that we may not have the right solution.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .notice, tags: ["humility", "growth"]),
        MirrorQuote(text: "Teaching others can build our competence. But it's coaching others that elevates our confidence.", author: "Adam Grant", sourceURL: "https://adamgrant.net", field: .begin, tags: ["leadership", "contribution"]),
    ]

    // MARK: — Isolation Journals / Suleika Jaouad (4)
    static let isolationJournals: [MirrorQuote] = [
        MirrorQuote(text: "Engage with discomfort, ask questions, dream daringly, uncover your truest self.", author: "Suleika Jaouad", sourceURL: "https://www.theisolationjournals.com", field: .begin, tags: ["courage", "growth"]),
        MirrorQuote(text: "Learn to hold the cruel and beautiful facts of life in the same palm.", author: "Suleika Jaouad", sourceURL: "https://www.theisolationjournals.com", field: .hold, tags: ["duality", "resilience"]),
        MirrorQuote(text: "Writing has always been a part of my life — through your prompts I remembered its healing properties.", author: "Suleika Jaouad", sourceURL: "https://www.theisolationjournals.com", field: .notice, tags: ["reflection", "healing"]),
        MirrorQuote(text: "A room of your own you can carry anywhere, where you can meet yourself — past, present, and future — and decide where you're headed next.", author: "Suleika Jaouad", sourceURL: "https://www.theisolationjournals.com", field: .hold, tags: ["reflection", "identity"]),
    ]

    // MARK: — Mirror Originals (3)
    static let mirrorOriginals: [MirrorQuote] = [
        MirrorQuote(text: "What would it mean to show up fully today — not perfectly, but honestly?", author: "Mirror", field: .notice, tags: ["presence", "authenticity"]),
        MirrorQuote(text: "The version of you that exists three years from now is already inside you, waiting.", author: "Mirror", field: .hold, tags: ["potential", "identity"]),
        MirrorQuote(text: "Courage isn't the absence of fear. It's deciding that something else matters more.", author: "Mirror", field: .begin, tags: ["courage", "values"]),
    ]
}
