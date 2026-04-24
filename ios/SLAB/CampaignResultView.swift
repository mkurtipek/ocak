import SwiftUI

struct CampaignResultView: View {
    let game: CampaignGameManager
    let appStore: AppStore
    let winnerIndex: Int
    @State private var slam: Bool = false
    @State private var showUnlock: Bool = false

    private let playerColors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]

    private var sortedStandings: [(rank: Int, name: String, score: Int)] {
        let sorted = (0..<game.players.count)
            .sorted { game.scores[$0] > game.scores[$1] }
        return sorted.enumerated().map { (offset, i) in
            (rank: offset + 1, name: game.players[i].name, score: game.scores[i])
        }
    }

    var body: some View {
        ZStack {
            Palette.yellow.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 8) {
                Spacer()

                // WINNER badge
                Text("WINNER")
                    .font(.system(size: 28, weight: .black))
                    .kerning(6)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Palette.ink)

                // Winner name with slam animation
                Text(game.players[winnerIndex].name.uppercased())
                    .font(.system(size: 100, weight: .black))
                    .kerning(-4)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .rotationEffect(.degrees(slam ? -2 : -4))
                    .scaleEffect(slam ? 1.0 : 0.7)
                    .opacity(slam ? 1 : 0)

                // Winner score
                Text("\(game.scores[winnerIndex]) POINTS")
                    .font(.system(size: 22, weight: .black))
                    .kerning(2)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Palette.ink)

                // Final standings (non-winner players)
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(sortedStandings.filter({ $0.rank > 1 }), id: \.rank) { standing in
                        Text("\(standing.rank). \(standing.name.uppercased()) -- \(standing.score)")
                            .font(.system(size: 16, weight: .heavy))
                            .kerning(1)
                            .foregroundStyle(Palette.ink)
                    }
                }
                .padding(.top, 8)

                // Unlock reveal per D-20
                if showUnlock, game.lastUnlockedCardID != nil || game.lastUnlockedCosmeticID != nil {
                    UnlockRevealView(
                        unlockedCardID: game.lastUnlockedCardID,
                        unlockedCosmeticID: game.lastUnlockedCosmeticID
                    )
                    .padding(.top, 16)
                }

                Spacer()

                // PLAY AGAIN button
                Button {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    game.reset()
                    game.start()
                } label: {
                    HStack {
                        Text("PLAY AGAIN")
                        Spacer()
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 22, weight: .black))
                    }
                }
                .buttonStyle(.neo(fill: Palette.yellow))

                // HOME button
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    game.reset()
                    appStore.route = .hub
                } label: {
                    HStack {
                        Image(systemName: "house.fill")
                            .font(.system(size: 18, weight: .black))
                        Text("HOME")
                        Spacer()
                    }
                }
                .buttonStyle(.neo(fill: .white))
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.easeOut(duration: 0.3)) { slam = true }
            if game.lastUnlockedCardID != nil || game.lastUnlockedCosmeticID != nil {
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(600))
                    withAnimation(.easeOut(duration: 0.3)) { showUnlock = true }
                }
            }
        }
    }
}
