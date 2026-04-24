import Testing
import Foundation
@testable import SLAB

@MainActor
struct MetaStoreTests {

    private func cleanUp() {
        UserDefaults.standard.removeObject(forKey: "slab_meta_data")
        UserDefaults.standard.removeObject(forKey: "slab_meta_sentinel")
    }

    @Test func saveLoadRoundtrip() {
        cleanUp()
        let store = MetaStore()
        store.unlockedCardIDs = ["extraBolt"]
        store.unlockedCosmeticIDs = ["cardback_ink"]
        store.selectedCardBack = "cardback_ink"
        store.campaignWins = 3
        store.save()

        let store2 = MetaStore()
        #expect(store2.unlockedCardIDs == ["extraBolt"])
        #expect(store2.unlockedCosmeticIDs == ["cardback_ink"])
        #expect(store2.selectedCardBack == "cardback_ink")
        #expect(store2.campaignWins == 3)

        cleanUp()
    }

    @Test func recordWinIncrementsAndUnlocks() {
        cleanUp()
        let store = MetaStore()
        store.unlockedCardIDs = []
        store.unlockedCosmeticIDs = []
        store.campaignWins = 0
        store.recordWin()
        #expect(store.campaignWins == 1)
        #expect(store.unlockedCardIDs.count == 1)
        #expect(store.unlockedCosmeticIDs.count == 1)

        cleanUp()
    }

    @Test func recordWinWhenAllUnlockedDoesNotCrash() {
        cleanUp()
        let store = MetaStore()
        store.unlockedCardIDs = MetaStore.cardUnlockSequence
        store.unlockedCosmeticIDs = MetaStore.cosmeticUnlockSequence
        store.campaignWins = 10
        store.recordWin()
        #expect(store.campaignWins == 11)
        #expect(store.allUnlocksComplete)

        cleanUp()
    }

    @Test func freshLoadWithNoDataReturnsDefaults() {
        cleanUp()
        let store = MetaStore()
        #expect(store.unlockedCardIDs.isEmpty)
        #expect(store.campaignWins == 0)
        #expect(store.selectedCardBack == nil)

        cleanUp()
    }
}
