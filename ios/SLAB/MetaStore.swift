import Foundation
import Observation

@Observable
@MainActor
final class MetaStore {
    var unlockedCardIDs: [String] = []
    var unlockedCosmeticIDs: [String] = []
    var selectedCardBack: String? = nil
    var campaignWins: Int = 0

    private struct MetaData: Codable {
        var unlockedCardIDs: [String]
        var unlockedCosmeticIDs: [String]
        var selectedCardBack: String?
        var campaignWins: Int
    }

    private let storageKey = "slab_meta_data"
    private let sentinelKey = "slab_meta_sentinel"
    private let sentinelValue = "SLAB_META_OK"

    // Unlock sequence: predefined order, not random
    static let cardUnlockSequence: [String] = ["extraBolt", "extraCurse", "extraEcho", "extraWild"]
    static let cosmeticUnlockSequence: [String] = ["cardback_ink", "cardback_flame", "cardback_ice"]

    init() {
        load()
    }

    func save() {
        let data = MetaData(
            unlockedCardIDs: unlockedCardIDs,
            unlockedCosmeticIDs: unlockedCosmeticIDs,
            selectedCardBack: selectedCardBack,
            campaignWins: campaignWins
        )
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
            UserDefaults.standard.set(sentinelValue, forKey: sentinelKey)
            UserDefaults.standard.synchronize()
        }
    }

    func load() {
        guard validateDefaults() else { return }
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(MetaData.self, from: data) else { return }
        unlockedCardIDs = decoded.unlockedCardIDs
        unlockedCosmeticIDs = decoded.unlockedCosmeticIDs
        selectedCardBack = decoded.selectedCardBack
        campaignWins = decoded.campaignWins
    }

    func nextCardUnlock() -> String? {
        Self.cardUnlockSequence.first { !unlockedCardIDs.contains($0) }
    }

    func nextCosmeticUnlock() -> String? {
        Self.cosmeticUnlockSequence.first { !unlockedCosmeticIDs.contains($0) }
    }

    func recordWin() {
        campaignWins += 1
        if let cardID = nextCardUnlock() { unlockedCardIDs.append(cardID) }
        if let cosmeticID = nextCosmeticUnlock() { unlockedCosmeticIDs.append(cosmeticID) }
        save()
    }

    var allUnlocksComplete: Bool {
        unlockedCardIDs.count >= Self.cardUnlockSequence.count &&
        unlockedCosmeticIDs.count >= Self.cosmeticUnlockSequence.count
    }

    private func validateDefaults() -> Bool {
        UserDefaults.standard.set(sentinelValue, forKey: sentinelKey)
        UserDefaults.standard.synchronize()
        return UserDefaults.standard.string(forKey: sentinelKey) == sentinelValue
    }
}
