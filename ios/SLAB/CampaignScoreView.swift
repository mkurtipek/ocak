import SwiftUI

struct CampaignScoreView: View {
    let game: CampaignGameManager

    private let playerColors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]

    private var sortedIndices: [Int] {
        (0..<game.players.count).sorted { game.scores[$0] > game.scores[$1] }
    }

    // Incoming mutation for next round
    private var nextMutation: CampaignMutation? {
        CampaignMutation.select(for: game.currentRound)
    }

    var body: some View {
        ZStack {
            Palette.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                // Title
                Text("SCORES")
                    .font(.system(size: 28, weight: .black))
                    .kerning(6)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 24)
                Rectangle()
                    .fill(Palette.ink)
                    .frame(width: 80, height: 4)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)

                // Score rows
                VStack(spacing: 8) {
                    ForEach(sortedIndices, id: \.self) { i in
                        let isWinner = i == game.roundWinnerIndex
                        HStack(spacing: 12) {
                            // Player color chip
                            Rectangle()
                                .fill(playerColors[i % playerColors.count])
                                .frame(width: 16, height: 16)
                                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 2))

                            // Player name
                            Text(game.players[i].name.uppercased())
                                .font(.system(size: 18, weight: .black))
                                .kerning(1.5)
                                .foregroundStyle(isWinner ? .white : Palette.ink)

                            Spacer()

                            // Points earned this round
                            if isWinner {
                                Text("+\(game.roundPointsEarned)")
                                    .font(.system(size: 16, weight: .heavy))
                                    .foregroundStyle(.white.opacity(0.85))
                            } else {
                                Text("+0")
                                    .font(.system(size: 16, weight: .heavy))
                                    .foregroundStyle(.secondary)
                            }

                            // Total score
                            Text("\(game.scores[i])")
                                .font(.system(size: 22, weight: .black))
                                .foregroundStyle(isWinner ? .white : Palette.ink)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .neoBlock(fill: isWinner ? Palette.green : Palette.paper)
                    }
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 32)

                // Incoming mutation preview
                if let mutation = nextMutation {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("COMING NEXT")
                            .font(.system(size: 12, weight: .bold))
                            .kerning(2)
                            .foregroundStyle(.secondary)
                        Text(mutation.name)
                            .font(.system(size: 20, weight: .heavy))
                            .kerning(1)
                            .foregroundStyle(Palette.ink)
                        Text(mutation.description)
                            .font(.system(size: 14, weight: .bold))
                            .kerning(0.5)
                            .foregroundStyle(Palette.ink)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .neoBlock(fill: Palette.yellow)
                    .padding(.horizontal, 24)
                }

                Spacer()

                // CONTINUE button
                Button {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    game.advanceFromScore()
                } label: {
                    HStack {
                        Text("CONTINUE")
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 22, weight: .black))
                    }
                }
                .buttonStyle(.neo(fill: Palette.yellow))
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
