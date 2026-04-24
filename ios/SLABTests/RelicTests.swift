import Testing
@testable import SLAB

struct RelicTests {

    @Test func allSixRelicsExist() {
        #expect(Relic.allCases.count == 6)
    }

    @Test func eachRelicHasNonEmptyProperties() {
        for relic in Relic.allCases {
            #expect(!relic.name.isEmpty, "\(relic) name should not be empty")
            #expect(!relic.icon.isEmpty, "\(relic) icon should not be empty")
            #expect(!relic.description.isEmpty, "\(relic) description should not be empty")
        }
    }

    @Test func allRelicNamesUnique() {
        let names = Relic.allCases.map(\.name)
        #expect(Set(names).count == 6, "All relic names should be unique")
    }
}
