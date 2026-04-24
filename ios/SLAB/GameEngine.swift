import SwiftUI

enum GamePhase: Equatable {
    case title
    case setup
    case passToDraft(playerIndex: Int)
    case draft(playerIndex: Int)
    case passToPlay(playerIndex: Int)
    case play
    case passTurn(to: Int)
    case wildPick(from: Int)
    case swapPick(from: Int)
    case cursePick(from: Int)
    case relicPick(playerIndex: Int)
    case result(winningTeam: Int)
    case poolReveal
    case campaignScore
    case campaignResult(winnerIndex: Int)
}

enum GameMechanics {

    // MARK: - Card play validation

    static func canPlay(_ card: Card, top: Card?, declaredColor: CardColor?) -> Bool {
        guard let top = top else { return true }
        if card.kind == .wild || card.kind == .curse || card.kind == .echo { return true }
        let effectiveColor = declaredColor ?? top.color
        if card.color == effectiveColor { return true }
        if let n = card.number, let tn = top.number, n == tn { return true }
        if declaredColor == nil, card.symbol == top.symbol,
           card.color != .black, top.color != .black { return true }
        return false
    }

    // MARK: - Deck management

    static func popDeck(deck: inout [Card], discard: inout [Card]) -> Card? {
        if deck.isEmpty {
            if discard.count > 1 {
                let top = discard.removeLast()
                deck = discard
                deck.shuffle()
                discard = [top]
            }
        }
        return deck.isEmpty ? nil : deck.removeFirst()
    }

    // MARK: - Turn advancement

    static func advanceTurn(
        currentPlayer: Int,
        direction: Int,
        playerCount: Int,
        pendingSkip: inout Bool,
        pendingDraw: inout Int,
        players: inout [Player],
        deck: inout [Card],
        discard: inout [Card]
    ) -> Int {
        var next = (currentPlayer + direction + playerCount) % playerCount
        if pendingSkip {
            next = (next + direction + playerCount) % playerCount
            pendingSkip = false
        }
        if pendingDraw > 0 {
            for _ in 0..<pendingDraw {
                if let c = popDeck(deck: &deck, discard: &discard) {
                    players[next].hand.append(c)
                }
            }
            pendingDraw = 0
        }
        return next
    }

    // MARK: - Win condition

    static func teammateHandEmpty(for index: Int, players: [Player]) -> Bool {
        let team = players[index].team
        return players.allSatisfy { $0.team != team || $0.hand.isEmpty }
    }

    // MARK: - Player factory

    static func makePlayers(config: GameConfig) -> [Player] {
        (0..<config.playerCount).map { i in
            Player(
                id: i,
                name: "P\(i + 1)",
                hand: [],
                team: config.teamAssignments?[i] ?? i
            )
        }
    }

    // MARK: - Classic deck

    // MARK: - Campaign deck

    static func makeCampaignDeck(unlockedCardIDs: [String] = []) -> [Card] {
        var deck = makeClassicDeck()
        deck.append(Card(kind: .curse, color: .black, number: nil, symbol: .cross))
        deck.append(Card(kind: .curse, color: .black, number: nil, symbol: .cross))
        deck.append(Card(kind: .echo, color: .black, number: nil, symbol: .circle))
        deck.append(Card(kind: .echo, color: .black, number: nil, symbol: .circle))

        // Add unlocked cards from meta-progression
        for cardID in unlockedCardIDs {
            switch cardID {
            case "extraBolt":
                deck.append(Card(kind: .bolt, color: [.red, .blue, .green, .yellow].randomElement()!, number: nil, symbol: .bolt))
            case "extraCurse":
                deck.append(Card(kind: .curse, color: .black, number: nil, symbol: .cross))
            case "extraEcho":
                deck.append(Card(kind: .echo, color: .black, number: nil, symbol: .circle))
            case "extraWild":
                deck.append(Card(kind: .wild, color: .black, number: nil, symbol: .star))
            default: break
            }
        }
        return deck
    }

    // MARK: - Campaign scoring

    static func scoreRound(winnerIndex: Int, players: [Player]) -> Int {
        var score = 0
        for (i, player) in players.enumerated() {
            guard i != winnerIndex else { continue }
            for card in player.hand {
                switch card.kind {
                case .standard:
                    score += card.number ?? 0  // face value 0-9
                case .skip, .reverse, .swap, .bolt:
                    score += 10  // special cards = 10 points
                case .wild:
                    score += 25  // wild = 25 points
                case .curse, .echo:
                    score += 15  // campaign cards = 15 points
                }
            }
        }
        return score
    }

    // MARK: - Classic deck

    static func makeClassicDeck() -> [Card] {
        var out: [Card] = []
        let colors = CardColor.allCases.filter { $0 != .black }
        let symbols = CardSymbol.allCases
        for color in colors {
            for i in 0..<12 {
                let number = i % 10
                let symbol = symbols[i % symbols.count]
                out.append(Card(kind: .standard, color: color, number: number, symbol: symbol))
            }
        }
        let specialColors: [CardColor] = [.red, .yellow, .blue, .green]
        for c in specialColors {
            out.append(Card(kind: .skip, color: c, number: nil, symbol: .cross))
            out.append(Card(kind: .reverse, color: c, number: nil, symbol: .cross))
        }
        out.append(Card(kind: .bolt, color: .red, number: nil, symbol: .bolt))
        out.append(Card(kind: .bolt, color: .blue, number: nil, symbol: .bolt))
        out.append(Card(kind: .swap, color: .yellow, number: nil, symbol: .star))
        out.append(Card(kind: .swap, color: .green, number: nil, symbol: .star))
        out.append(Card(kind: .wild, color: .black, number: nil, symbol: .star))
        out.append(Card(kind: .wild, color: .black, number: nil, symbol: .star))
        return out
    }
}
