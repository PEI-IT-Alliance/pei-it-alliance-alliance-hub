//
//  FeaturedEventSlide.swift
//  bragboard
//
//  The featured-event page (the End of Year Mixer) — shown in the Tech Week slot when there is no Tech Week.
//
//  Before the event: four looks, style 1 by default. Preview the others with the launch
//  argument `-debug.featuredStyle 1…4`. While the event is on, it shows LiveMixerView.
//

#if os(tvOS)
import SwiftUI

struct FeaturedEventSlide: View {
    let session: LocariusEvent
    let poster: UIImage?
    let dayHeadline: String
    let status: String
    let isLive: Bool

    @AppStorage("debug.featuredStyle") private var style = 1

    /// The gold of the mixer poster's lettering
    static let gold = Color(red: 0.90, green: 0.70, blue: 0.34)
    static let midnight = Color(red: 0.04, green: 0.06, blue: 0.15)

    var body: some View {
        if isLive || UserDefaults.standard.bool(forKey: "debug.forceLive") {
            LiveMixerView(poster: poster, title: session.techWeekTitle)
        } else {
            switch style {
            case 2: fullBleed
            case 3: midnightGold
            case 4: countdownHero
            default: blurredBackdrop
            }
        }
    }

    // MARK: - 1. Blurred poster backdrop
    private var blurredBackdrop: some View {
        ZStack {
            blurredPoster
            LinearGradient(
                colors: [.black.opacity(0.35), .black.opacity(0.15), .black.opacity(0.6)],
                startPoint: .leading, endPoint: .trailing
            )
            .ignoresSafeArea()

            HStack(spacing: 70) {
                posterCard(width: 1000)
                    .shadow(color: .black.opacity(0.6), radius: 40, x: 0, y: 20)

                details(design: .rounded, titleColor: .white, showSummary: true)
                    .frame(width: 620, alignment: .leading)
            }
            .padding(.horizontal, 90)
            .padding(.vertical, 110)
        }
    }

    // MARK: - 2. Full-bleed poster
    private var fullBleed: some View {
        ZStack {
            posterFill
            LinearGradient(colors: [.clear, .clear, .black.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack {
                // Top centre — the poster keeps its logos in the corners
                statusBadge(size: 30)
                Spacer()
                HStack {
                    Spacer()
                    HStack(spacing: 24) {
                        qrTile(size: 150)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Scan to RSVP")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                            Text("\(session.timeOfDay)  ·  \(session.capacityLine)")
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                                .opacity(0.85)
                        }
                        .foregroundColor(.white)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 30))
                }
            }
            .padding(.horizontal, 70)
            .padding(.top, 60)
            .padding(.bottom, 80)
        }
    }

    // MARK: - 3. Midnight and gold
    private var midnightGold: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.10, blue: 0.24), Self.midnight],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [Self.gold.opacity(0.30), .clear],
                center: UnitPoint(x: 0.3, y: 0.5), startRadius: 40, endRadius: 900
            )
            .ignoresSafeArea()

            HStack(spacing: 70) {
                posterCard(width: 1000)
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Self.gold, lineWidth: 3))
                    .shadow(color: Self.gold.opacity(0.4), radius: 40)

                details(design: .serif, titleColor: Self.gold, showSummary: false)
                    .frame(width: 620, alignment: .leading)
            }
            .padding(.horizontal, 90)
            .padding(.vertical, 110)
        }
    }

    // MARK: - 4. Live countdown
    private var countdownHero: some View {
        ZStack {
            blurredPoster
            Color.black.opacity(0.5).ignoresSafeArea()

            HStack(alignment: .center, spacing: 80) {
                VStack(alignment: .leading, spacing: 34) {
                    posterCard(width: 860)
                        .shadow(color: .black.opacity(0.6), radius: 40, x: 0, y: 20)

                    HStack(spacing: 24) {
                        qrTile(size: 130)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Scan to RSVP")
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                            Text("\(session.timeOfDay)  ·  \(session.capacityLine)")
                                .font(.system(size: 22, weight: .semibold, design: .rounded))
                                .opacity(0.85)
                        }
                        .foregroundColor(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 22) {
                    Text(dayHeadline)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .tracking(3)
                        .foregroundColor(Self.gold)

                    Text(session.techWeekTitle)
                        .font(.system(size: 56, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                        .fixedSize(horizontal: false, vertical: true)

                    countdown
                        .padding(.top, 20)
                }
                .frame(width: 740, alignment: .leading)
            }
            .padding(.horizontal, 90)
        }
    }

    /// Ticks every second — days, hours, minutes, seconds to the start, then HAPPENING NOW
    private var countdown: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = max(0, Int((session.startDate ?? context.date).timeIntervalSince(context.date)))

            if session.isHappeningNow(at: context.date) {
                Text("HAPPENING NOW")
                    .font(.system(size: 76, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 26)
                    .background(RoundedRectangle(cornerRadius: 26).fill(Color.green.opacity(0.85)))
            } else {
                HStack(spacing: 18) {
                    countdownBlock(remaining / 86400, "DAYS")
                    countdownBlock((remaining % 86400) / 3600, "HRS")
                    countdownBlock((remaining % 3600) / 60, "MIN")
                    countdownBlock(remaining % 60, "SEC")
                }
            }
        }
    }

    private func countdownBlock(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 6) {
            Text(String(format: "%02d", value))
                .font(.system(size: 104, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .tracking(3)
                .foregroundColor(Self.gold)
        }
        .frame(width: 168, height: 200)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.white.opacity(0.12)))
    }

    // MARK: - Shared pieces
    private var blurredPoster: some View {
        GeometryReader { geometry in
            if let poster {
                Image(uiImage: poster)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .blur(radius: 50)
                    .clipped()
            } else {
                Self.midnight
            }
        }
        .ignoresSafeArea()
    }

    private var posterFill: some View {
        GeometryReader { geometry in
            if let poster {
                Image(uiImage: poster)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            } else {
                Self.midnight
            }
        }
        .ignoresSafeArea()
    }

    private func posterCard(width: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24).fill(Color.black.opacity(0.25))
            if let poster {
                Image(uiImage: poster).resizable().scaledToFill()
            } else {
                Image("PIA logo-02").resizable().scaledToFit().padding(80)
            }
        }
        .frame(width: width, height: width * 9 / 16)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func details(design: Font.Design, titleColor: Color, showSummary: Bool) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(dayHeadline)
                .font(.system(size: 26, weight: .bold, design: design))
                .tracking(3)
                .foregroundColor(Self.gold)

            Text(session.techWeekTitle)
                .font(.system(size: 62, weight: .heavy, design: design))
                .foregroundColor(titleColor)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)

            Text("\(session.timeOfDay)  ·  \(session.capacityLine)")
                .font(.system(size: 30, weight: .semibold, design: design))
                .foregroundColor(.white.opacity(0.9))

            statusBadge(size: 26)

            if showSummary {
                Text(session.summary)
                    .font(.system(size: 22))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            HStack(spacing: 24) {
                qrTile(size: 150)
                Text("Scan to RSVP")
                    .font(.system(size: 32, weight: .bold, design: design))
                    .foregroundColor(.white)
            }
        }
    }

    /// Gold pill, or green once the event is on
    private func statusBadge(size: CGFloat) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(isLive ? Color.white : Self.midnight)
                .frame(width: size * 0.5, height: size * 0.5)
            Text(status)
                .font(.system(size: size, weight: .heavy, design: .rounded))
                .foregroundColor(isLive ? .white : Self.midnight)
        }
        .padding(.horizontal, size)
        .padding(.vertical, size * 0.5)
        .background(Capsule().fill(isLive ? Color.green : Self.gold))
    }

    private func qrTile(size: CGFloat) -> some View {
        Group {
            if let qr = TechWeekQRCode.image(for: session.url) {
                Image(uiImage: qr)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
            }
        }
        .frame(width: size, height: size)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Self.gold, lineWidth: 4))
    }
}
#endif
