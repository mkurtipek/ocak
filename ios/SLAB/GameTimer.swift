import SwiftUI
import Combine

struct GameTimer: View {
    let duration: TimeInterval
    let onExpire: () -> Void
    let alwaysUrgent: Bool

    @State private var timeLeft: Double
    @State private var expired: Bool = false

    init(duration: TimeInterval, alwaysUrgent: Bool = false, onExpire: @escaping () -> Void) {
        self.duration = duration
        self.alwaysUrgent = alwaysUrgent
        self.onExpire = onExpire
        self._timeLeft = State(initialValue: duration)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(Palette.paper)
                Rectangle()
                    .fill(barColor)
                    .frame(width: geo.size.width * CGFloat(timeLeft / duration))
            }
            .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
        }
        .onReceive(Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()) { _ in
            guard !expired else { return }
            timeLeft = max(0, timeLeft - 0.1)
            if timeLeft <= 0 {
                expired = true
                onExpire()
            }
        }
    }

    private var barColor: Color {
        if alwaysUrgent { return Palette.red }
        return timeLeft < 5 ? Palette.red : Palette.ink
    }
}
