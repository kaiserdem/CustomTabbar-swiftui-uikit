//
//  ScreenRouteTests.swift
//  CustomTabTests
//
//  TabRouter itself is tested in the CustomTabKit package. These tests cover the
//  app's own route definitions.
//

import CustomTabKit
import Testing
@testable import CustomTab

@Suite("ScreenRoute")
struct ScreenRouteTests {
    @Test("Every route reports the tab that owns it", arguments: [
        (ScreenRoute.main(.details(itemID: 1)), TabIdentifier.main),
        (.lobby(.details), .lobby),
        (.menu(.root), .menu),
        (.bonuses(.details(bonusID: "x")), .bonuses),
        (.profile(.details), .profile),
    ])
    func tabOwnership(route: ScreenRoute, tab: TabIdentifier) {
        #expect(route.tab == tab)
        #expect(route.isRoot == (route == ScreenRoute.root(of: tab)))
    }

    @Test("Each tab's root route belongs to that tab", arguments: TabIdentifier.allCases)
    func rootRouteBelongsToTab(tab: TabIdentifier) {
        let root = ScreenRoute.root(of: tab)
        #expect(root.tab == tab)
        #expect(root.isRoot)
    }

    @Test("A deep link built from app routes ends on the requested screen")
    @MainActor
    func deepLink() {
        let router = AppRouter(initialTab: .main)

        router.selectTab(.bonuses, setStack: [.bonuses(.details(bonusID: "vip"))])

        #expect(router.selectedTab == .bonuses)
        #expect(router.stack(for: .bonuses) == [.bonuses(.root), .bonuses(.details(bonusID: "vip"))])
    }
}
