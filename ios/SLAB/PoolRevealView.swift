import SwiftUI

struct PoolRevealView: View {
    let game: CampaignGameManager
    @State private var appeared = false

    var body: some View {
        ZStack {
            Palette.yellow.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()

                // Round badge
                Text("ROUND \(game.currentRound)")
                    .font(.system(size: 28, weight: .black))
                    .kerning(6)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Palette.ink)
                    .transition(.move(edge: .top))

                // Mutation name
                Text(game.currentMutation?.name ?? "VANILLA POOL")
                    .font(.system(size: 40, weight: .black))
                    .kerning(-1)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .transition(.scale.combined(with: .opacity))

                // Mutation description
                Text(game.currentMutation?.description ?? "STANDARD CARD DISTRIBUTION")
                    .font(.system(size: 16, weight: .heavy))
                    .kerning(1)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)

                Spacer()

                // Skip hint
                Text("TAP TO SKIP")
                    .font(.system(size: 12, weight: .bold))
                    .kerning(2)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 48)

                // 5-second countdown timer
                GameTimer(duration: 5.0, alwaysUrgent: true) {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    game.acknowledgePoolReveal()
                }
                .frame(height: 10)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .onTapGesture {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            game.acknowledgePoolReveal()
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.easeOut(duration: 0.3)) { appeared = true }
        }
    }
}
