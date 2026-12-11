//
//  LiveMixerView.swift
//  bragboard
//
//  What the featured-event page shows while the event is on (the End of Year Mixer).
//  One look throughout: the poster blurred dark behind everything, a gold spaced-out label,
//  big white letters that drop in one by one with a gold shimmer, and the "happening now" pill.
//  Three slides crossfade on top of that background: the title (25 s), the rotating
//  messages (50 s) and Ron's talent slide (25 s).
//
//  `-debug.forceLive YES` shows it before the event starts; `-debug.liveSlide 0…2` picks the first slide.
//

#if os(tvOS)
import SwiftUI

struct LiveMixerView: View {
    let poster: UIImage?
    let title: String

    private enum Slide: Int, CaseIterable {
        case title, words, talent

        /// Title 2.5 : messages 5 : talent 2.5, of a 100-second loop
        var duration: TimeInterval {
            switch self {
            case .title: return 25
            case .words: return 50
            case .talent: return 25
            }
        }
    }

    @State private var slide = Slide(rawValue: UserDefaults.standard.integer(forKey: "debug.liveSlide")) ?? .title

    var body: some View {
        ZStack {
            PosterFill(poster: poster, blur: 40)
            Color.black.opacity(0.5).ignoresSafeArea()

            switch slide {
            case .title: TitleSlide().transition(.opacity)
            case .words: WordsSlide(eyebrow: title.uppercased()).transition(.opacity)
            case .talent: TalentSlide().transition(.opacity)
            }

            VStack {
                Spacer()
                LivePill()
            }
            .padding(.bottom, 90)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(slide.duration))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 1.2 / Kinetic.pace)) {
                    slide = Slide(rawValue: (slide.rawValue + 1) % Slide.allCases.count) ?? .title
                }
            }
        }
    }
}

// MARK: - Title slide
/// "Welcome to The Foundry's End of Year MIXER", with gold bokeh rising and star glints around the title
private struct TitleSlide: View {
    @State private var start = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate * Kinetic.pace
            let local = timeline.date.timeIntervalSince(start) * Kinetic.pace

            ZStack {
                GoldBokeh(time: time)
                Glints(time: time)

                VStack(spacing: 6) {
                    Eyebrow(text: "WELCOME TO THE FOUNDRY’S")
                        .opacity(Kinetic.rise(local, at: 0))
                        .padding(.bottom, 14)

                    Kinetic.text(["End of Year"], size: 100, local: local, delay: 0.3, time: time)

                    Kinetic.text(
                        ["MIXER"], size: 250, local: local, delay: 0.75, time: time,
                        base: Kinetic.gold, shine: Kinetic.cream, letterSpacing: 14
                    )
                }
                .padding(.bottom, 60)
            }
        }
    }
}

// MARK: - Messages slide
/// 10 messages × 5 seconds = the 50-second slide, each shown once, in order, every loop
private struct WordsSlide: View {
    let eyebrow: String

    @State private var start = Date()

    private static let hold = 5.0
    private static let messages = [
        "Welcome in! 👋",
        "May your days be merry and bright",
        "Coffee & cookies ☕",
        "Deck the halls with boughs of holly",
        "Say hi to someone new",
        "Oh, what fun it is to ride",
        "Happy holidays!",
        "Good tidings we bring to you and your kin",
        "Thanks for 2026 ✨",
        "’Tis the season to be jolly"
    ]

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate * Kinetic.pace
            let elapsed = max(0, timeline.date.timeIntervalSince(start))
            let message = Self.messages[Int(elapsed / Self.hold) % Self.messages.count]
            let local = elapsed.truncatingRemainder(dividingBy: Self.hold)
            let exit = min(1, max(0, (local - (Self.hold - 0.6 / Kinetic.pace)) / (0.5 / Kinetic.pace)))

            VStack(spacing: 34) {
                Eyebrow(text: eyebrow)
                Kinetic.text(Kinetic.balancedLines(message), size: 110, local: local * Kinetic.pace, exit: exit, time: time)
            }
            .padding(.horizontal, 100)
        }
    }
}

// MARK: - Talent slide
/// Ron's "talent connections" slide, rebuilt in the mixer look
private struct TalentSlide: View {
    @State private var start = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate * Kinetic.pace
            let local = timeline.date.timeIntervalSince(start) * Kinetic.pace

            VStack(spacing: 0) {
                Eyebrow(text: "PEI IT ALLIANCE · TALENT")
                    .opacity(Kinetic.rise(local, at: 0))

                Kinetic.text(
                    ["Connecting PEI’s tech talent", "with the employers who need them"],
                    size: 70, local: local, delay: 0.2, time: time
                )
                .padding(.top, 22)

                HStack(alignment: .top, spacing: 36) {
                    card(
                        label: "STUDENTS",
                        title: "OJT and co-op placements",
                        detail: "We’re helping students land on-the-job training and co-op roles with Island tech employers."
                    )
                    .modifier(Rise(progress: Kinetic.rise(local, at: 1.9)))

                    card(
                        label: "EXPERIENCED TALENT",
                        title: "Skilled people ready now",
                        detail: "We know exceptional people in our industry who are looking for work or ready for a bigger role."
                    )
                    .modifier(Rise(progress: Kinetic.rise(local, at: 2.2)))
                }
                .padding(.top, 52)

                contactStrip
                    .modifier(Rise(progress: Kinetic.rise(local, at: 2.6)))
                    .padding(.top, 34)
            }
            .frame(width: 1600)
            .padding(.bottom, 110)
        }
    }

    private func card(label: String, title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Capsule()
                .fill(Kinetic.gold)
                .frame(width: 56, height: 5)

            Text(label)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .tracking(4)
                .foregroundColor(Kinetic.gold)

            Text(title)
                .font(.system(size: 42, weight: .heavy, design: .rounded))
                .foregroundColor(.white)

            Text(detail)
                .font(.system(size: 26, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.75))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 44)
        .padding(.vertical, 36)
        .frame(width: 782, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 28).fill(Color.white.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(Color.white.opacity(0.14), lineWidth: 1.5))
    }

    private var contactStrip: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Hiring, or looking for your next role?")
                    .foregroundColor(.white)
                Text("Let’s talk.")
                    .foregroundColor(Kinetic.gold)
            }
            .font(.system(size: 40, weight: .heavy, design: .rounded))

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text("Ron Myers")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("ron@peiitalliance.com")
                Text("902-314-2965")
            }
            .font(.system(size: 26, weight: .medium, design: .rounded))
            .foregroundColor(.white.opacity(0.8))
        }
        .padding(.horizontal, 48)
        .padding(.vertical, 32)
        .frame(width: 1600)
        .background(RoundedRectangle(cornerRadius: 28).fill(Kinetic.gold.opacity(0.14)))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(Kinetic.gold.opacity(0.55), lineWidth: 2))
    }
}

// MARK: - Shared look
private enum Kinetic {
    static let gold = FeaturedEventSlide.gold
    static let cream = Color(red: 1.0, green: 0.94, blue: 0.80)

    /// Speed of every animation on these slides (letters, shimmer, bokeh, glints, pill, crossfades).
    /// The slide clocks are multiplied by it, so 0.75 plays everything at three-quarter speed.
    static let pace = 0.75

    /// Letters drop in one after another, in reading order across the lines, and lift away
    /// together as `exit` goes to 1. A band of `shine` sweeps across the `base` colour.
    static func text(
        _ lines: [String], size: CGFloat, local: Double, delay: Double = 0, exit: Double = 0,
        time: Double, base: Color = .white, shine: Color = gold, letterSpacing: CGFloat = 0
    ) -> some View {
        let block = VStack(spacing: size * 0.04) {
            ForEach(lines.indices, id: \.self) { lineIndex in
                line(lines, lineIndex: lineIndex, local: local - delay, exit: exit, spacing: letterSpacing)
            }
        }
        .font(.system(size: size, weight: .heavy, design: .rounded))

        let band = (time * 0.35).truncatingRemainder(dividingBy: 1.6) - 0.3

        return block
            .foregroundColor(base)
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0),
                        .init(color: shine, location: 0.5),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: UnitPoint(x: band - 0.25, y: 0.5),
                    endPoint: UnitPoint(x: band + 0.25, y: 0.5)
                )
                .mask(block)
            }
    }

    private static func line(_ lines: [String], lineIndex: Int, local: Double, exit: Double, spacing: CGFloat) -> some View {
        let letters = Array(lines[lineIndex])
        let before = lines[..<lineIndex].reduce(0) { $0 + $1.count }

        return HStack(spacing: spacing) {
            ForEach(letters.indices, id: \.self) { index in
                letter(letters[index], order: before + index, local: local, exit: exit)
            }
        }
    }

    private static func letter(_ character: Character, order: Int, local: Double, exit: Double) -> some View {
        let enter = min(1, max(0, (local - Double(order) * 0.03) / 0.45))
        let eased = 1 - pow(1 - enter, 3)

        return Text(String(character))
            .opacity(eased * (1 - exit))
            .offset(y: (1 - eased) * 60 - exit * 40)
            .scaleEffect(0.6 + 0.4 * eased)
    }

    /// Eased 0 → 1 over 0.6 s, starting `delay` seconds into the slide
    static func rise(_ local: Double, at delay: Double) -> Double {
        let progress = min(1, max(0, (local - delay) / 0.6))
        return 1 - pow(1 - progress, 3)
    }

    /// Long lines (the carol lyrics) break into two lines of about the same length
    static func balancedLines(_ text: String) -> [String] {
        let words = text.split(separator: " ").map(String.init)
        guard text.count > 20, words.count > 1 else { return [text] }

        var best = [text]
        var bestGap = Int.max
        for cut in 1..<words.count {
            let first = words[..<cut].joined(separator: " ")
            let second = words[cut...].joined(separator: " ")
            let gap = abs(first.count - second.count)
            if gap < bestGap {
                bestGap = gap
                best = [first, second]
            }
        }
        return best
    }
}

private struct Eyebrow: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 28, weight: .bold, design: .rounded))
            .tracking(6)
            .foregroundColor(Kinetic.gold)
    }
}

/// Fades in while sliding up into place
private struct Rise: ViewModifier {
    let progress: Double

    func body(content: Content) -> some View {
        content
            .opacity(progress)
            .offset(y: (1 - progress) * 40)
    }
}

// MARK: - Gold bokeh, rising
private struct GoldBokeh: View {
    let time: Double

    var body: some View {
        Canvas { context, size in
            context.addFilter(.blur(radius: 6))

            for i in 0..<22 {
                let radius = 12 + noise(i, 1) * 34
                let speed = 18 + noise(i, 2) * 40
                let span = size.height + radius * 4
                let rise = (time * speed + noise(i, 3) * span).truncatingRemainder(dividingBy: span)
                let y = size.height + radius * 2 - rise
                let x = noise(i, 4) * size.width + sin(time * 0.4 + noise(i, 5) * 6.28) * 40
                let fade = min(1, rise / 200) * min(1, (span - rise) / 300)

                context.opacity = (0.12 + noise(i, 6) * 0.22) * fade
                context.fill(
                    Circle().path(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                    with: .color(Kinetic.gold)
                )
            }
        }
        .ignoresSafeArea()
        .blendMode(.screen)
        .allowsHitTesting(false)
    }
}

// MARK: - Star glints around the title
private struct Glints: View {
    let time: Double

    private struct Glint {
        let center: CGPoint
        let radius: Double
        let strength: Double
        let color: Color
    }

    var body: some View {
        Canvas { context, size in
            let glints = currentGlints(in: size)

            context.drawLayer { glow in
                glow.addFilter(.blur(radius: 10))
                for glint in glints {
                    glow.opacity = glint.strength * 0.8
                    glow.fill(star(glint.center, glint.radius * 1.7), with: .color(glint.color))
                }
            }

            for glint in glints {
                context.opacity = glint.strength
                context.fill(star(glint.center, glint.radius), with: .color(glint.color))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    /// Each glint swells and fades over its own period, then reappears somewhere new on a ring around the title
    private func currentGlints(in size: CGSize) -> [Glint] {
        var glints: [Glint] = []

        for i in 0..<12 {
            let period = 2.6 + noise(i, 1) * 2.0
            let shifted = time + noise(i, 2) * period
            let cycle = Int(floor(shifted / period))
            let progress = shifted.truncatingRemainder(dividingBy: period) / period
            let strength = pow(max(0, sin(progress * .pi)), 4)

            let seed = i * 31 + cycle
            let angle = noise(seed, 3) * 2 * .pi
            let rx = 0.30 + noise(seed, 4) * 0.12
            let ry = 0.24 + noise(seed, 5) * 0.10
            let center = CGPoint(
                x: size.width * (0.5 + cos(angle) * rx),
                y: size.height * (0.45 + sin(angle) * ry)
            )
            let radius = (10 + noise(seed, 6) * 16) * strength

            guard radius > 0.5 else { continue }
            glints.append(Glint(center: center, radius: radius, strength: strength, color: i % 3 == 0 ? .white : Kinetic.gold))
        }

        return glints
    }

    /// A four-pointed star
    private func star(_ center: CGPoint, _ radius: Double) -> Path {
        var path = Path()
        let inner = radius * 0.22

        for k in 0..<8 {
            let angle = Double(k) * .pi / 4 - .pi / 2
            let length = k % 2 == 0 ? radius : inner
            let point = CGPoint(x: center.x + cos(angle) * length, y: center.y + sin(angle) * length)
            if k == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }
}

/// Stable pseudo-random 0..<1 per (index, salt), so particles keep their character frame to frame
private func noise(_ index: Int, _ salt: Int) -> Double {
    var x = UInt64(truncatingIfNeeded: index &* 2_654_435_761 &+ salt &* 40_503)
    x ^= x >> 33
    x &*= 0xff51afd7ed558ccd
    x ^= x >> 33
    x &*= 0xc4ceb9fe1a85ec53
    x ^= x >> 33
    return Double(x % 100_000) / 100_000
}

// MARK: - Poster, full screen
private struct PosterFill: View {
    let poster: UIImage?
    var blur: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            Group {
                if let poster {
                    Image(uiImage: poster).resizable().scaledToFill()
                } else {
                    FeaturedEventSlide.midnight
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .blur(radius: poster == nil ? 0 : blur) // a plain colour blurred would let the page behind show at the edges
            .clipped()
        }
        .ignoresSafeArea()
    }
}

// MARK: - "Happening now" pill with a pulsing dot
private struct LivePill: View {
    @State private var pulse = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.6))
                    .frame(width: 16, height: 16)
                    .scaleEffect(pulse ? 2.4 : 1)
                    .opacity(pulse ? 0 : 1)
                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
            }
            Text("HAPPENING NOW")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 16)
        .background(Capsule().fill(Color.green))
        .shadow(color: Color.green.opacity(0.6), radius: 20)
        .onAppear {
            withAnimation(.easeOut(duration: 1.4 / Kinetic.pace).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
    }
}
#endif
