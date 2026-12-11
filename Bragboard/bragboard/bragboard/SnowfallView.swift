//
//  SnowfallView.swift
//  bragboard
//
//  Light snow drawn over every page while Holiday mode is on.
//  Each flake's position is worked out from the clock, so there is no per-frame state to update.
//

#if os(tvOS)
import SwiftUI

struct SnowfallView: View {
    private struct Flake {
        let x: Double        // 0...1 across the screen
        let start: Double    // 0...1 down the screen at time zero, so flakes don't fall in a line
        let size: Double     // points
        let speed: Double    // points per second
        let sway: Double     // points either side of its column
        let phase: Double
        let opacity: Double
    }

    /// Held in state so the flakes keep their places when the dashboard redraws
    @State private var flakes: [Flake] = (0..<90).map { _ in
        Flake(
            x: .random(in: 0...1),
            start: .random(in: 0...1),
            size: .random(in: 4...10),
            speed: .random(in: 45...120),
            sway: .random(in: 10...40),
            phase: .random(in: 0...(2 * .pi)),
            opacity: .random(in: 0.35...0.85)
        )
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate

                for flake in flakes {
                    let fall = size.height + flake.size * 2
                    let y = (time * flake.speed + flake.start * fall).truncatingRemainder(dividingBy: fall) - flake.size
                    let x = flake.x * size.width + sin(time * 0.6 + flake.phase) * flake.sway

                    context.opacity = flake.opacity
                    context.fill(
                        Circle().path(in: CGRect(x: x, y: y, width: flake.size, height: flake.size)),
                        with: .color(.white)
                    )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
#endif
