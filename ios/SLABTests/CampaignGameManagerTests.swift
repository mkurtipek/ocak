import Testing
@testable import SLAB

@MainActor
struct CampaignGameManagerTests {

    @Test func initCreatesPlayersFromConfig() {
        let game = CampaignGameManager(config: .campaign(playerCount: 3))
        #expect(game.players.count == 3)
        #expect(game.phase == .title)
    }

    @Test func initFFANoTeams() {
        let game = CampaignGameManager(config: .campaign(playerCount: 4))
        // In FFA, each player has a unique team (their own index)
        let teams = Set(game.players.map(\.team))
        #expect(teams.count == 4, "FFA should have 4 unique team values")
    }

    @Test func startTransitionsToSetup() {
        let game = CampaignGameManager()
        game.start()
        #expect(game.phase == .setup)
    }

    @Test func resetClearsState() {
        let game = CampaignGameManager()
        game.start()
        game.reset()
        #expect(game.phase == .title)
    }

    // MARK: - Match Lifecycle

    @Test func beginMatchInitializesScores() {
        let game = CampaignGameManager(config: .campaign(playerCount: 3))
        game.start()
        for i in 0..<game.players.count { game.players[i].name = "P\(i+1)" }
        game.beginMatch()
        #expect(game.scores == [0, 0, 0])
        #expect(game.currentRound == 1)
        #expect(game.currentMutation == nil)
        #expect(game.phase == .poolReveal)
    }

    @Test func acknowledgePoolRevealTransitionsToDraft() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        #expect(game.phase == .poolReveal)
        game.acknowledgePoolReveal()
        #expect(game.phase == .passToDraft(playerIndex: 0))
    }

    @Test func beginRoundResetsDraftState() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        // After beginRound, deck should be non-empty and draft state reset
        #expect(!game.deck.isEmpty)
        #expect(game.discard.isEmpty)
        #expect(game.currentPlayer == 0)
        #expect(game.direction == 1)
    }

    @Test func round1HasNoMutation() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        #expect(game.currentMutation == nil, "Round 1 should be vanilla (no mutation)")
    }

    // MARK: - Round End & Scoring

    @Test func endRoundScoresCorrectly() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        // Manually set up a known state
        game.scores = [0, 0]
        game.players[0].hand = []  // winner
        game.players[1].hand = [
            Card(kind: .standard, color: .red, number: 5, symbol: .circle),
            Card(kind: .skip, color: .blue, number: nil, symbol: .cross)
        ]
        game.endRound(winnerIndex: 0)
        // 5 (number) + 10 (skip) = 15
        #expect(game.scores[0] == 15)
        #expect(game.roundWinnerIndex == 0)
        #expect(game.roundPointsEarned == 15)
    }

    @Test func endRoundTriggersResultWhenScoreReaches15() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        game.scores = [14, 0]
        game.players[0].hand = []
        game.players[1].hand = [
            Card(kind: .standard, color: .red, number: 5, symbol: .circle)
        ]
        game.endRound(winnerIndex: 0)
        // 14 + 5 = 19 >= 15
        #expect(game.phase == .campaignResult(winnerIndex: 0))
    }

    @Test func endRoundShowsScoreScreenWhenBelow15() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        game.scores = [0, 0]
        game.players[0].hand = []
        game.players[1].hand = [
            Card(kind: .standard, color: .red, number: 3, symbol: .circle)
        ]
        game.endRound(winnerIndex: 0)
        // 0 + 3 = 3 < 15
        #expect(game.phase == .campaignScore)
        #expect(game.currentRound == 2)
    }

    @Test func advanceFromScoreGoesToRelicPick() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        game.scores = [0, 0]
        game.players[0].hand = []
        game.players[1].hand = [
            Card(kind: .standard, color: .red, number: 2, symbol: .circle)
        ]
        game.endRound(winnerIndex: 0)
        #expect(game.phase == .campaignScore)
        // After endRound: scores = [2, 0], player 1 is loser (lowest score)
        game.advanceFromScore()
        #expect(game.phase == .relicPick(playerIndex: 1))
    }

    // MARK: - Mutation Application

    @Test func round2HasMutation() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        // Simulate reaching round 2
        game.currentRound = 2
        game.beginRound()
        #expect(game.currentMutation != nil, "Round 2+ should have a mutation")
    }

    // MARK: - FFA Win Condition

    @Test func playEmptyingHandEndsRound() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        // Set up: player 0 has one playable card, player 1 has cards
        let topCard = Card(kind: .standard, color: .red, number: 1, symbol: .circle)
        game.discard = [topCard]
        let lastCard = Card(kind: .standard, color: .red, number: 5, symbol: .square)
        game.players[0].hand = [lastCard]
        game.players[1].hand = [
            Card(kind: .standard, color: .blue, number: 7, symbol: .triangle)
        ]
        game.currentPlayer = 0
        game.scores = [0, 0]
        game.phase = .play
        game.play(card: lastCard)
        // Player 0 emptied hand -> should trigger scoring, not team-based result
        let isRoundEnd = game.phase == .campaignScore || game.phase == .campaignResult(winnerIndex: 0)
        #expect(isRoundEnd, "Emptying hand should end the round via endRound()")
    }

    // MARK: - Reset

    @Test func resetClearsCampaignState() {
        let game = CampaignGameManager(config: .campaign(playerCount: 2))
        game.start()
        game.beginMatch()
        game.scores = [10, 5]
        game.currentRound = 3
        game.reset()
        #expect(game.scores == [])
        #expect(game.currentRound == 1)
        #expect(game.currentMutation == nil)
        #expect(game.phase == .title)
    }
}
