import SwiftUI

struct ResultView: View {
    let game: ClassicGameManager
    let appStore: AppStore
    let winningTeam: Int
    @State private var slam: Bool = false

    private var teamColor: Color {
        winningTeam == 0 ? Palette.teamA : Palette.teamB
    }
    private var teamLabel: String {
        winningTeam == 0 ? "TEAM A" : "TEAM B"
    }
    private var winners: [Player] {
        game.players.filter { $0.team == winningTeam }
    }
    private var isTeamGame: Bool {
        guard let assignments = game.config.teamAssignments else { return false }
        let teamCounts = Dictionary(grouping: assignments, by: { $0 }).mapValues(\.count)
        return teamCounts.values.contains(where: { $0 > 1 })
    }

    var body: some View {
        ZStack {
            (isTeamGame ? teamColor : Palette.yellow).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 8) {
                Spacer()
                Text("WINNER")
                    .font(.system(size: 28, weight: .black))
                    .kerning(6)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Palette.ink)
                Text(isTeamGame ? teamLabel : (winners.first?.name.uppercased() ?? ""))
                    .font(.system(size: isTeamGame ? 140 : 100, weight: .black))
                    .kerning(-4)
                    .foregroundStyle(Palette.ink)
                    .rotationEffect(.degrees(slam ? -2 : -4))
                    .scaleEffect(slam ? 1.0 : 0.7)
                    .opacity(slam ? 1 : 0)
                HStack(spacing: 8) {
                    ForEach(winners) { p in
                        Text(p.name.uppercased())
                            .font(.system(size: 22, weight: .black))
                            .kerning(2)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Palette.ink)
                    }
                }
                Spacer()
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
        }
    }
}
