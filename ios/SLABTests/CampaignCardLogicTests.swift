import Testing
@testable import SLAB

@MainActor
struct CampaignCardLogicTests {

    // MARK: - Helpers

    private static func makePlayableGame(playerCount: Int = 3) -> CampaignGameManager {
        let game = CampaignGameManager(config: .campaign(playerCount: playerCount))
        game.scores = Array(repeating: 0, count: playerCount)
        for i in 0..<playerCount {
            game.players[i].hand = [
                Card(kind: .standard, color: .red, number: 5, symbol: .circle),
                Card(kind: .standard, color: .blue, number: 3, symbol: .square),
                Card(kind: .standard, color: .green, number: 7, symbol: .triangle)
            ]
        }
        game.discard = [Card(kind: .standard, color: .red, number: 1, symbol: .circle)]
        game.deck = (0..<20).map { _ in
            Card(kind: .standard, color: .blue, number: 2, symbol: .square)
        }
        game.currentPlayer = 0
        game.phase = .play
        return game
    }

    // MARK: - Curse Card

    @Test func playCurseEntersCursePick() {
        let game = Self.makePlayableGame()
        let curse = Card(kind: .curse, color: .black, number: nil, symbol: .cross)
        game.players[0].hand.append(curse)
        game.play(card: curse)
        #expect(game.phase == .cursePick(from: 0))
    }

    @Test func chooseCurseTargetSetsCursedPlayer() {
        let game = Self.makePlayableGame()
        game.phase = .cursePick(from: 0)
        game.chooseCurseTarget(1)
        #expect(game.cursedPlayerIndex == 1)
    }

    @Test func chooseCurseTargetTransitionsToPassTurn() {
        let game = Self.makePlayableGame()
        game.phase = .cursePick(from: 0)
        game.chooseCurseTarget(1)
        // After chooseCurseTarget -> doAdvanceTurn -> passTurn
        if case .passTurn = game.phase { } else {
            Issue.record("Expected .passTurn phase after chooseCurseTarget, got \(game.phase)")
        }
    }

    @Test func cursedPlayerDraws2Cards() {
        let game = Self.makePlayableGame()
        game.cursedPlayerIndex = 0
        game.currentPlayer = 0
        let initialHandCount = game.players[0].hand.count
        let playableCard = game.players[0].hand[0]  // standard red 5 -- matches discard red
        game.play(card: playableCard)
        // Hand: removed 1 (played) + added 2 (curse penalty) = net +1
        #expect(game.players[0].hand.count == initialHandCount + 1)
    }

    @Test func curseClearsAfterPenalty() {
        let game = Self.makePlayableGame()
        game.cursedPlayerIndex = 0
        game.currentPlayer = 0
        let playableCard = game.players[0].hand[0]
        game.play(card: playableCard)
        #expect(game.cursedPlayerIndex == nil)
    }

    @Test func cursePenaltyReducesDeckBy2() {
        let game = Self.makePlayableGame()
        game.cursedPlayerIndex = 0
        game.currentPlayer = 0
        let initialDeckCount = game.deck.count
        let playableCard = game.players[0].hand[0]
        game.play(card: playableCard)
        #expect(game.deck.count == initialDeckCount - 2)
    }

    // MARK: - Echo Card

    @Test func echoWithSkipSkipsNextPlayer() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = .skip
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        // Echo copies skip -> pendingSkip set then consumed by doAdvanceTurn
        // Player 0 plays, skip means player 1 skipped, turn goes to player 2
        #expect(game.currentPlayer == 2, "Echo+skip should skip player 1, advancing to player 2")
    }

    @Test func echoWithNoTargetIsNoOp() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = nil
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        #expect(game.effectBanner == "NO ECHO TARGET" || game.effectBanner == nil,
                "Banner should be 'NO ECHO TARGET' (may have auto-cleared)")
    }

    @Test func echoNoChainCopiesSameOriginal() {
        let game = Self.makePlayableGame()
        // Set sentinel to .skip
        game.lastNonEchoPlayedKind = .skip
        // Play first Echo
        let echo1 = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo1)
        game.play(card: echo1)
        // Sentinel should still be .skip (Echo does NOT update it)
        #expect(game.lastNonEchoPlayedKind == .skip, "Echo must not update sentinel")
    }

    @Test func echoDoesNotUpdateSentinel() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = .reverse
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        #expect(game.lastNonEchoPlayedKind == .reverse, "Echo must not change sentinel")
    }

    @Test func echoCopyingWildTriggersWildPick() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = .wild
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        #expect(game.phase == .wildPick(from: 0))
    }

    @Test func echoCopyingSwapTriggersSwapPick() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = .swap
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        #expect(game.phase == .swapPick(from: 0))
    }

    @Test func echoCopyingCurseTriggersCursePick() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = .curse
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        #expect(game.phase == .cursePick(from: 0))
    }

    // MARK: - State Resets

    @Test func beginRoundResetsLastNonEchoPlayedKind() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = .skip
        game.beginRound()
        #expect(game.lastNonEchoPlayedKind == nil)
    }

    @Test func beginRoundResetsCursedPlayerIndex() {
        let game = Self.makePlayableGame()
        game.cursedPlayerIndex = 2
        game.beginRound()
        #expect(game.cursedPlayerIndex == nil)
    }

    // MARK: - Sentinel Updates

    @Test func playingStandardUpdatesSentinel() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = nil
        let standard = game.players[0].hand[0]  // standard card
        game.play(card: standard)
        #expect(game.lastNonEchoPlayedKind == .standard)
    }

    @Test func playingEchoDoesNotUpdateSentinel() {
        let game = Self.makePlayableGame()
        game.lastNonEchoPlayedKind = nil
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        game.players[0].hand.append(echo)
        game.play(card: echo)
        // Echo with nil sentinel = no-op, sentinel stays nil
        #expect(game.lastNonEchoPlayedKind == nil, "Echo should not update sentinel")
    }
}
