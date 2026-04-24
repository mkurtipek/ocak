import Testing
@testable import SLAB

@MainActor
struct AppRouteTests {

    @Test func defaultRouteIsHub() {
        let store = AppStore()
        #expect(store.route == .hub)
    }

    @Test func setClassicRoute() {
        let store = AppStore()
        store.route = .classic(.classic2v2())
        #expect(store.route == .classic(.classic2v2()))
    }

    @Test func setCampaignRoute() {
        let store = AppStore()
        store.route = .campaign(.campaign(playerCount: 3))
        if case .campaign(let config) = store.route {
            #expect(config.playerCount == 3)
            #expect(config.teamAssignments == nil)
        } else {
            #expect(Bool(false), "Expected campaign route")
        }
    }

    @Test func returnToHub() {
        let store = AppStore()
        store.route = .classic(.classic2v2())
        store.route = .hub
        #expect(store.route == .hub)
    }

    @Test func setClassic1v1Route() {
        let store = AppStore()
        store.route = .classic(.classic1v1())
        #expect(store.route == .classic(.classic1v1()))
    }

    @Test func routeRoundTripClassic1v1() {
        let store = AppStore()
        store.route = .classic(.classic1v1())
        store.route = .hub
        #expect(store.route == .hub)
    }
}
