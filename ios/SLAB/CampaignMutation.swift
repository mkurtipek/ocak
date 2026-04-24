import Foundation

enum CampaignMutation: String, CaseIterable, Equatable {
    case heavySpecials
    case colorDrought
    case wildSurge
    case boltStorm
    case curseStorm
    case echoChamber

    var name: String {
        switch self {
        case .heavySpecials: return "HEAVY SPECIALS"
        case .colorDrought: return "COLOR DROUGHT"
        case .wildSurge: return "WILD SURGE"
        case .boltStorm: return "BOLT STORM"
        case .curseStorm: return "CURSE STORM"
        case .echoChamber: return "ECHO CHAMBER"
        }
    }

    var description: String {
        switch self {
        case .heavySpecials: return "EXTRA SKIP, REVERSE, AND BOLT CARDS"
        case .colorDrought: return "ONE COLOR REMOVED FROM THE POOL"
        case .wildSurge: return "EXTRA WILD CARDS ADDED"
        case .boltStorm: return "EXTRA BOLT CARDS ADDED"
        case .curseStorm: return "EXTRA CURSE CARDS ADDED"
        case .echoChamber: return "EXTRA ECHO CARDS ADDED"
        }
    }

    func apply(to deck: inout [Card]) {
        let colors: [CardColor] = [.red, .yellow, .blue, .green]
        switch self {
        case .heavySpecials:
            // Add 4 extra specials (one of each type in random colors)
            deck.append(Card(kind: .skip, color: colors.randomElement()!, number: nil, symbol: .cross))
            deck.append(Card(kind: .reverse, color: colors.randomElement()!, number: nil, symbol: .cross))
            deck.append(Card(kind: .bolt, color: colors.randomElement()!, number: nil, symbol: .bolt))
            deck.append(Card(kind: .skip, color: colors.randomElement()!, number: nil, symbol: .cross))

        case .colorDrought:
            let removeColor = colors.randomElement()!
            deck.removeAll { $0.color == removeColor }

        case .wildSurge:
            for _ in 0..<3 {
                deck.append(Card(kind: .wild, color: .black, number: nil, symbol: .star))
            }

        case .boltStorm:
            for _ in 0..<4 {
                deck.append(Card(kind: .bolt, color: colors.randomElement()!, number: nil, symbol: .bolt))
            }

        case .curseStorm:
            for _ in 0..<3 {
                deck.append(Card(kind: .curse, color: .black, number: nil, symbol: .cross))
            }

        case .echoChamber:
            for _ in 0..<3 {
                deck.append(Card(kind: .echo, color: .black, number: nil, symbol: .circle))
            }
        }
    }

    /// Select mutation for a given round. Round 1 returns nil (vanilla). Round 2+ cycles through mutations.
    static func select(for round: Int) -> CampaignMutation? {
        guard round > 1 else { return nil }
        let available = CampaignMutation.allCases
        return available[(round - 2) % available.count]
    }
}
