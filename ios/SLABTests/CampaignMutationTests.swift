import Testing
@testable import SLAB

struct CampaignMutationTests {

    // MARK: - Scoring

    @Test func scoreRoundCountsOpponentCards() {
        // Winner (index 0) has empty hand, opponents have known cards
        let players = [
            Player(id: 0, name: "A", hand: [], team: 0),
            Player(id: 1, name: "B", hand: [
                Card(kind: .standard, color: .red, number: 7, symbol: .circle),
                Card(kind: .standard, color: .blue, number: 3, symbol: .square)
            ], team: 1),
            Player(id: 2, name: "C", hand: [
                Card(kind: .skip, color: .red, number: nil, symbol: .cross)
            ], team: 2)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        // B: 7 + 3 = 10, C: skip = 10, total = 20
        #expect(score == 20)
    }

    @Test func scoreRoundWildCards() {
        let players = [
            Player(id: 0, name: "A", hand: [], team: 0),
            Player(id: 1, name: "B", hand: [
                Card(kind: .wild, color: .black, number: nil, symbol: .star)
            ], team: 1)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        #expect(score == 25)
    }

    @Test func scoreRoundZeroForOnlyWinner() {
        let players = [
            Player(id: 0, name: "A", hand: [], team: 0),
            Player(id: 1, name: "B", hand: [], team: 1)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        #expect(score == 0)
    }

    @Test func scoreRoundIgnoresWinnerCards() {
        // Winner has cards in hand -- they should NOT be counted
        let players = [
            Player(id: 0, name: "A", hand: [
                Card(kind: .standard, color: .red, number: 9, symbol: .circle)
            ], team: 0),
            Player(id: 1, name: "B", hand: [
                Card(kind: .standard, color: .blue, number: 5, symbol: .square)
            ], team: 1)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        #expect(score == 5) // Only B's cards count
    }

    // MARK: - Mutations

    @Test func heavySpecialsAddsFourCards() {
        var deck = GameMechanics.makeCampaignDeck()
        let originalCount = deck.count
        CampaignMutation.heavySpecials.apply(to: &deck)
        #expect(deck.count == originalCount + 4)
    }

    @Test func colorDroughtRemovesOneColor() {
        var deck = GameMechanics.makeCampaignDeck()
        let originalCount = deck.count
        CampaignMutation.colorDrought.apply(to: &deck)
        #expect(deck.count < originalCount, "Deck should shrink after removing a color")
        // At least one color should be missing
        let colorsPresent = Set(deck.map(\.color)).subtracting([.black])
        #expect(colorsPresent.count <= 3, "At most 3 non-black colors should remain")
    }

    @Test func wildSurgeAddsThreeWilds() {
        var deck = GameMechanics.makeCampaignDeck()
        let originalWilds = deck.filter { $0.kind == .wild }.count
        CampaignMutation.wildSurge.apply(to: &deck)
        let newWilds = deck.filter { $0.kind == .wild }.count
        #expect(newWilds == originalWilds + 3)
    }

    @Test func boltStormAddsFourBolts() {
        var deck = GameMechanics.makeCampaignDeck()
        let originalBolts = deck.filter { $0.kind == .bolt }.count
        CampaignMutation.boltStorm.apply(to: &deck)
        let newBolts = deck.filter { $0.kind == .bolt }.count
        #expect(newBolts == originalBolts + 4)
    }

    // MARK: - Selection

    @Test func selectReturnsNilForRound1() {
        #expect(CampaignMutation.select(for: 1) == nil)
    }

    @Test func selectReturnsMutationForRound2Plus() {
        #expect(CampaignMutation.select(for: 2) != nil)
        #expect(CampaignMutation.select(for: 3) != nil)
        #expect(CampaignMutation.select(for: 5) != nil)
    }

    @Test func selectCyclesThroughMutations() {
        let r2 = CampaignMutation.select(for: 2)
        let r3 = CampaignMutation.select(for: 3)
        #expect(r2 != r3, "Consecutive rounds should have different mutations")
    }

    // MARK: - Campaign Deck

    @Test func makeCampaignDeckReturnsNonEmptyDeck() {
        let deck = GameMechanics.makeCampaignDeck()
        #expect(!deck.isEmpty)
        #expect(deck.count > 50, "Campaign deck should have 50+ cards")
    }
}
