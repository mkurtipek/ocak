import SwiftUI
import Observation

@Observable
@MainActor
final class CampaignGameManager {
    var config: GameConfig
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
    var lastNonEchoPlayedKind: CardKind? = nil
    var cursedPlayerIndex: Int? = nil

    // Campaign round state
    var scores: [Int] = []
    var currentRound: Int = 1
    var currentMutation: CampaignMutation? = nil
    var roundWinnerIndex: Int? = nil
    var roundPointsEarned: Int = 0
    var lastUnlockedCardID: String? = nil
    var lastUnlockedCosmeticID: String? = nil

    let metaStore: MetaStore

    init(config: GameConfig = .campaign(playerCount: 4), metaStore: MetaStore? = nil) {
        self.config = config
        self.metaStore = metaStore ?? MetaStore()
        self.players = GameMechanics.makePlayers(config: config)
    }

    // MARK: - Lifecycle

    func start() { phase = .setup }

    func beginMatch() {
        scores = Array(repeating: 0, count: players.count)
        currentRound = 1
        currentMutation = nil
        for i in 0..<players.count {
            players[i].relics = []
        }
        phase = .poolReveal
    }

    func acknowledgePoolReveal() {
        beginRound()
    }

    func beginRound() {
        // Select mutation (nil for Round 1, deterministic for Round 2+)
        currentMutation = CampaignMutation.select(for: currentRound)

        // Build fresh deck — NEVER modify base deck in place (Pitfall 4)
        var roundDeck = GameMechanics.makeCampaignDeck(unlockedCardIDs: metaStore.unlockedCardIDs)
        currentMutation?.apply(to: &roundDeck)
        roundDeck.shuffle()
        deck = roundDeck

        // Reset per-round state while preserving scores and currentRound
        for i in 0..<players.count {
            players[i].hand = []
        }
        discard = []
        currentPlayer = 0
        direction = 1
        declaredColor = nil
        pendingSkip = false
        pendingDraw = 0
        draftPool = []
        draftIndex = 0
        draftKept = []
        hasDrawnThisTurn = false
        effectBanner = nil
        roundWinnerIndex = nil
        roundPointsEarned = 0
        lastPlayedId = nil
        lastNonEchoPlayedKind = nil
        cursedPlayerIndex = nil

        phase = .passToDraft(playerIndex: 0)
    }

    // MARK: - Draft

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

        // quickDraw relic: each player with quickDraw draws 1 extra card per copy
        for i in 0..<players.count {
            let drawCount = players[i].relics.filter { $0 == .quickDraw }.count
            for _ in 0..<drawCount {
                if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
                    players[i].hand.append(c)
                }
            }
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

        // Curse penalty check -- BEFORE card removal (curseWard relic negates)
        if currentPlayer == cursedPlayerIndex {
            let hasCurseWard = players[currentPlayer].relics.contains(.curseWard)
            if hasCurseWard {
                showBanner("CURSE WARDED")
                cursedPlayerIndex = nil
            } else {
                for _ in 0..<2 {
                    if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
                        players[currentPlayer].hand.append(c)
                    }
                }
                showBanner("CURSED +2")
                cursedPlayerIndex = nil
            }
        }

        players[currentPlayer].hand.remove(at: i)
        discard.append(card)
        lastPlayedId = card.id
        declaredColor = nil
        hasDrawnThisTurn = false

        // Update sentinel BEFORE switch -- for all non-Echo cards
        if card.kind != .echo {
            lastNonEchoPlayedKind = card.kind
        }

        // lastStand relic: if hand reaches 1 card, auto-draw 1 per copy
        if players[currentPlayer].hand.count == 1 {
            let lastStandCount = players[currentPlayer].relics.filter { $0 == .lastStand }.count
            for _ in 0..<lastStandCount {
                if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
                    players[currentPlayer].hand.append(c)
                    showBanner("LAST STAND +1")
                }
            }
        }

        // CAMPAIGN: FFA round-end -- any player emptying hand ends the round
        if players[currentPlayer].hand.isEmpty {
            endRound(winnerIndex: currentPlayer)
            return
        }

        // Handle Echo specially -- copies last non-Echo effect
        if card.kind == .echo {
            guard let copiedKind = lastNonEchoPlayedKind else {
                showBanner("NO ECHO TARGET")
                doAdvanceTurn()
                return
            }
            // echoBoost relic: draw 1 bonus card per copy
            let boostCount = players[currentPlayer].relics.filter { $0 == .echoBoost }.count
            for _ in 0..<boostCount {
                if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
                    players[currentPlayer].hand.append(c)
                }
            }
            if boostCount > 0 { showBanner("ECHO BOOST +\(boostCount)") }
            resolveEffect(copiedKind, echoPrefix: true)
            return
        }

        resolveEffect(card.kind, echoPrefix: false)
    }

    // MARK: - Round End & Scoring

    func endRound(winnerIndex: Int) {
        let points = GameMechanics.scoreRound(winnerIndex: winnerIndex, players: players)
        scores[winnerIndex] += points
        roundWinnerIndex = winnerIndex
        roundPointsEarned = points
        if scores[winnerIndex] >= 15 {
            lastUnlockedCardID = metaStore.nextCardUnlock()
            lastUnlockedCosmeticID = metaStore.nextCosmeticUnlock()
            metaStore.recordWin()
            phase = .campaignResult(winnerIndex: winnerIndex)
        } else {
            currentRound += 1
            phase = .campaignScore
        }
    }

    func advanceFromScore() {
        let loserIndex = findLosingPlayer()
        phase = .relicPick(playerIndex: loserIndex)
    }

    private func findLosingPlayer() -> Int {
        var lowestScore = Int.max
        var loserIndex = 0
        for i in 0..<players.count {
            if scores[i] < lowestScore {
                lowestScore = scores[i]
                loserIndex = i
            }
        }
        return loserIndex
    }

    // MARK: - Card Actions

    func chooseCurseTarget(_ targetIndex: Int) {
        guard targetIndex != currentPlayer else {
            phase = .play
            doAdvanceTurn()
            return
        }
        cursedPlayerIndex = targetIndex
        phase = .play
        doAdvanceTurn()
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
        let scavengerCount = players[currentPlayer].relics.filter { $0 == .scavenger }.count
        if scavengerCount > 0 {
            // scavenger relic: draw 2, keep better, return other to deck
            var drawn: [Card] = []
            for _ in 0..<2 {
                if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
                    drawn.append(c)
                }
            }
            if drawn.count == 2 {
                let playable = drawn.filter { canPlay($0) }
                let keep: Card
                let returnCard: Card
                if playable.count == 1 {
                    keep = playable[0]
                    returnCard = drawn.first { $0.id != keep.id }!
                } else {
                    keep = drawn[0]
                    returnCard = drawn[1]
                }
                players[currentPlayer].hand.append(keep)
                deck.append(returnCard)
                deck.shuffle()
                showBanner("SCAVENGER")
            } else if let single = drawn.first {
                players[currentPlayer].hand.append(single)
            }
        } else {
            if let c = GameMechanics.popDeck(deck: &deck, discard: &discard) {
                players[currentPlayer].hand.append(c)
            }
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

    // MARK: - Reset

    func reset() {
        players = GameMechanics.makePlayers(config: config)
        draftPool = []; draftIndex = 0; draftKept = []
        deck = []; discard = []
        currentPlayer = 0; direction = 1
        declaredColor = nil; pendingSkip = false; pendingDraw = 0
        effectBanner = nil; lastPlayedId = nil; hasDrawnThisTurn = false
        lastNonEchoPlayedKind = nil; cursedPlayerIndex = nil
        scores = []; currentRound = 1; currentMutation = nil
        roundWinnerIndex = nil; roundPointsEarned = 0
        lastUnlockedCardID = nil; lastUnlockedCosmeticID = nil
        phase = .title
    }

    // MARK: - Private

    private func resolveEffect(_ kind: CardKind, echoPrefix: Bool) {
        let prefix = echoPrefix ? "ECHO " : ""
        switch kind {
        case .standard:
            if !echoPrefix { showBanner(nil) }
            doAdvanceTurn()
        case .skip:
            showBanner("\(prefix)SKIP")
            pendingSkip = true
            doAdvanceTurn()
        case .reverse:
            showBanner("\(prefix)REVERSE")
            direction *= -1
            doAdvanceTurn()
        case .bolt:
            pendingDraw = 2
            // ironShield relic: reduce bolt penalty for the target
            let predictedNext = (currentPlayer + direction + players.count) % players.count
            let shieldCount = players[predictedNext].relics.filter { $0 == .ironShield }.count
            if shieldCount > 0 {
                pendingDraw = max(1, pendingDraw - shieldCount)
                showBanner("\(prefix)BOLT +\(pendingDraw) (SHIELDED)")
            } else {
                showBanner("\(prefix)BOLT +2")
            }
            doAdvanceTurn()
        case .swap:
            showBanner("\(prefix)SWAP")
            phase = .swapPick(from: currentPlayer)
        case .wild:
            showBanner("\(prefix)WILD")
            phase = .wildPick(from: currentPlayer)
        case .curse:
            showBanner("\(prefix)CURSE")
            phase = .cursePick(from: currentPlayer)
        case .echo:
            // Should never happen -- sentinel prevents Echo in lastNonEchoPlayedKind
            showBanner(nil)
            doAdvanceTurn()
        }
    }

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

    // MARK: - Relic Selection (stub for view layer, wired in Plan 04)

    func relicOptions() -> [Relic] {
        Array(Relic.allCases.shuffled().prefix(3))
    }

    func chooseRelic(_ relic: Relic, for playerIndex: Int) {
        guard playerIndex < players.count else { return }
        players[playerIndex].relics.append(relic)
        phase = .poolReveal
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
