import SwiftUI
import Observation

@Observable
@MainActor
final class ClassicGameManager {
    let config: GameConfig

    var phase: GamePhase = .title
    var players: [Player]

    // Draft
    var draftPool: [Card] = []
    var draftIndex: Int = 0
    var draftKept: [Card] = []

    // Play
    var deck: [Card] = []
    var discard: [Card] = []
    var currentPlayer: Int = 0
    var direction: Int = 1
    var declaredColor: CardColor? = nil
    var pendingSkip: Bool = false
    var pendingDraw: Int = 0
    var effectBanner: String? = nil
    var lastPlayedId: UUID? = nil
    var hasDrawnThisTurn: Bool = false

    init(config: GameConfig = .classic2v2()) {
        self.config = config
        self.players = GameMechanics.makePlayers(config: config)
    }

    // MARK: - Lifecycle

    func start() {
        phase = .setup
    }

    func beginDraft() {
        var full = GameMechanics.makeClassicDeck()
        full.shuffle()
        deck = full
        for i in 0..<players.count {
            players[i].hand = []
        }
        phase = .passToDraft(playerIndex: 0)
    }

    func enterDraft(playerIndex: Int) {
        draftPool = Array(deck.prefix(config.draftPoolSize))
        deck.removeFirst(min(config.draftPoolSize, deck.count))
        draftIndex = 0
        draftKept = []
        phase = .draft(playerIndex: playerIndex)
    }

    func swipeCard(keep: Bool, playerIndex: Int) {
        guard draftIndex < draftPool.count else { return }
        let card = draftPool[draftIndex]
        if keep && draftKept.count < config.handSize {
            draftKept.append(card)
        }
        draftIndex += 1
        if draftKept.count >= config.handSize || draftIndex >= draftPool.count {
            finishDraft(playerIndex: playerIndex)
        }
    }

    func finishDraft(playerIndex: Int) {
        while draftKept.count < config.handSize && draftIndex < draftPool.count {
            draftKept.append(draftPool[draftIndex])
            draftIndex += 1
        }
        players[playerIndex].hand = draftKept
        if draftIndex < draftPool.count {
            deck.append(contentsOf: Array(draftPool[draftIndex...]))
            deck.shuffle()
        }
        let next = playerIndex + 1
        if next >= players.count {
            startPlayPhase()
        } else {
            phase = .passToDraft(playerIndex: next)
        }
    }

    func startPlayPhase() {
        if let idx = deck.firstIndex(where: { !$0.kind.isSpecial }) {
            let top = deck.remove(at: idx)
            discard = [top]
        } else if !deck.isEmpty {
            discard = [deck.removeFirst()]
        }
        currentPlayer = 0
        direction = 1
        declaredColor = nil
        pendingSkip = false
        pendingDraw = 0
        phase = .passToPlay(playerIndex: 0)
    }

    // MARK: - Play phase

    var topCard: Card? { discard.last }

    func canPlay(_ card: Card) -> Bool {
        GameMechanics.canPlay(card, top: topCard, declaredColor: declaredColor)
    }

    func play(card: Card) {
        guard canPlay(card) else { return }
        guard let i = players[currentPlayer].hand.firstIndex(of: card) else { return }
        players[currentPlayer].hand.remove(at: i)
        discard.append(card)
        lastPlayedId = card.id
        declaredColor = nil
        hasDrawnThisTurn = false

        // Check win -- team-based win condition per D-07
        if players[currentPlayer].hand.isEmpty &&
           GameMechanics.teammateHandEmpty(for: currentPlayer, players: players) {
            phase = .result(winningTeam: players[currentPlayer].team)
            return
        }

        switch card.kind {
        case .standard:
            showBanner(nil)
            doAdvanceTurn()
        case .skip:
            showBanner("SKIP")
            pendingSkip = true
            doAdvanceTurn()
        case .reverse:
            showBanner("REVERSE")
            direction *= -1
            doAdvanceTurn()
        case .bolt:
            showBanner("BOLT +2")
            pendingDraw = 2
            doAdvanceTurn()
        case .swap:
            showBanner("SWAP")
            phase = .swapPick(from: currentPlayer)
        case .wild:
            showBanner("WILD")
            phase = .wildPick(from: currentPlayer)
        case .curse, .echo:
            // Campaign-only cards; unreachable in Classic decks
            doAdvanceTurn()
        }
    }

    func chooseWildColor(_ color: CardColor) {
        declaredColor = color
        phase = .play
        doAdvanceTurn()
    }

    func chooseSwapTarget(_ targetIndex: Int) {
        guard targetIndex != currentPlayer else {
            phase = .play; doAdvanceTurn(); return
        }
        if !players[currentPlayer].hand.isEmpty && !players[targetIndex].hand.isEmpty {
            let myIdx = Int.random(in: 0..<players[currentPlayer].hand.count)
            let theirIdx = Int.random(in: 0..<players[targetIndex].hand.count)
            let mine = players[currentPlayer].hand[myIdx]
            let theirs = players[targetIndex].hand[theirIdx]
            players[currentPlayer].hand[myIdx] = theirs
            players[targetIndex].hand[theirIdx] = mine
        } else if players[currentPlayer].hand.isEmpty && !players[targetIndex].hand.isEmpty {
            let theirIdx = Int.random(in: 0..<players[targetIndex].hand.count)
            let theirs = players[targetIndex].hand.remove(at: theirIdx)
            players[currentPlayer].hand.append(theirs)
        } else if !players[currentPlayer].hand.isEmpty && players[targetIndex].hand.isEmpty {
            // Target has no cards to swap; no exchange occurs — this is a no-op swap.
        }
        phase = .play
        doAdvanceTurn()
    }

    func drawCard() {
        guard !hasDrawnThisTurn else { return }
        if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
            players[currentPlayer].hand.append(c)
        }
        hasDrawnThisTurn = true
        if !players[currentPlayer].hand.contains(where: { canPlay($0) }) {
            doAdvanceTurn()
        }
    }

    func autoPass() {
        if !hasDrawnThisTurn, let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
            players[currentPlayer].hand.append(c)
        }
        hasDrawnThisTurn = false
        doAdvanceTurn()
    }

    func acknowledgePass() {
        switch phase {
        case .passToDraft(let i): enterDraft(playerIndex: i)
        case .passToPlay: phase = .play
        case .passTurn: phase = .play
        default: break
        }
    }

    func reset() {
        players = GameMechanics.makePlayers(config: config)
        draftPool = []
        draftIndex = 0
        draftKept = []
        deck = []
        discard = []
        currentPlayer = 0
        direction = 1
        declaredColor = nil
        pendingSkip = false
        pendingDraw = 0
        effectBanner = nil
        phase = .title
    }

    // MARK: - Private

    private func doAdvanceTurn() {
        let next = GameMechanics.advanceTurn(
            currentPlayer: currentPlayer,
            direction: direction,
            playerCount: players.count,
            pendingSkip: &pendingSkip,
            pendingDraw: &pendingDraw,
            players: &players,
            deck: &deck,
            discard: &discard
        )
        currentPlayer = next
        hasDrawnThisTurn = false
        phase = .passTurn(to: next)
    }

    private func showBanner(_ text: String?) {
        effectBanner = text
        guard text != nil else { return }
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(900))
            self?.effectBanner = nil
        }
    }
}
