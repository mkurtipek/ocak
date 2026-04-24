import Testing
@testable import SLAB

struct GameConfigTests {

    @Test func classic2v2HasCorrectValues() {
        let config = GameConfig.classic2v2()
        #expect(config.playerCount == 4)
        #expect(config.teamAssignments == [0, 1, 0, 1])
        #expect(config.draftPoolSize == 10)
        #expect(config.handSize == 5)
        #expect(config.turnTimerDuration == 15)
        #expect(config.draftTimerDuration == 30)
        #expect(config.deckType == .classic)
    }

    @Test func classic1v1HasCorrectValues() {
        let config = GameConfig.classic1v1()
        #expect(config.playerCount == 2)
        #expect(config.teamAssignments == [0, 1])
        #expect(config.draftPoolSize == 10)
        #expect(config.handSize == 5)
        #expect(config.turnTimerDuration == 15)
        #expect(config.draftTimerDuration == 30)
        #expect(config.deckType == .classic)
    }

    @Test func campaignHasCorrectValues() {
        let config = GameConfig.campaign(playerCount: 3)
        #expect(config.playerCount == 3)
        #expect(config.teamAssignments == nil)
        #expect(config.draftPoolSize == 10)
        #expect(config.handSize == 5)
        #expect(config.turnTimerDuration == 15)
        #expect(config.draftTimerDuration == 30)
        #expect(config.deckType == .campaign)
    }

    @Test func configEquality() {
        let a = GameConfig.classic2v2()
        let b = GameConfig.classic2v2()
        #expect(a == b)
    }
}
