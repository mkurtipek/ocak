import SwiftUI

struct SetupView: View {
    @Bindable var game: ClassicGameManager
    @FocusState private var focused: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("PLAYERS")
                .font(.system(size: 40, weight: .black))
                .kerning(-1)
                .padding(.top, 8)

            ForEach(teamGroups, id: \.label) { group in
                teamBlock(label: group.label, color: group.color, indices: group.indices)
            }

            Spacer()

            Button {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                focused = nil
                game.beginDraft()
            } label: {
                HStack {
                    Text("DEAL")
                    Spacer()
                    Image(systemName: "rectangle.stack.fill")
                        .font(.system(size: 22, weight: .black))
                }
            }
            .buttonStyle(.neo(fill: Palette.ink, foreground: .white))
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
    }

    private var isTeamGame: Bool {
        guard let assignments = game.config.teamAssignments else { return false }
        let teamCounts = Dictionary(grouping: assignments, by: { $0 }).mapValues(\.count)
        return teamCounts.values.contains(where: { $0 > 1 })
    }

    private var teamGroups: [(label: String, color: Color, indices: [Int])] {
        guard isTeamGame, let assignments = game.config.teamAssignments else {
            return game.players.map { p in
                ("P\(p.id + 1)", Palette.ink, [p.id])
            }
        }
        let teamLabels = ["TEAM A", "TEAM B", "TEAM C", "TEAM D"]
        let teamColors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]
        var groups: [(String, Color, [Int])] = []
        let uniqueTeams = assignments.enumerated()
            .reduce(into: [Int: [Int]]()) { dict, pair in
                dict[pair.element, default: []].append(pair.offset)
            }
        for team in uniqueTeams.keys.sorted() {
            let label = team < teamLabels.count ? teamLabels[team] : "TEAM \(team)"
            let color = team < teamColors.count ? teamColors[team] : Palette.ink
            groups.append((label, color, uniqueTeams[team]!))
        }
        return groups
    }

    private func teamBlock(label: String, color: Color, indices: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Rectangle().fill(color).frame(width: 28, height: 28)
                    .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
                Text(label)
                    .font(.system(size: 22, weight: .black))
                    .kerning(2)
            }
            ForEach(indices, id: \.self) { i in
                playerRow(i, teamColor: color)
            }
        }
        .padding(16)
        .neoBlock(fill: Palette.paper)
    }

    private func playerRow(_ i: Int, teamColor: Color) -> some View {
        HStack(spacing: 12) {
            Text("P\(i + 1)")
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(teamColor)
                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
            TextField("Name", text: $game.players[i].name)
                .font(.system(size: 22, weight: .bold))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($focused, equals: i)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .background(Palette.paper)
                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
        }
    }
}
