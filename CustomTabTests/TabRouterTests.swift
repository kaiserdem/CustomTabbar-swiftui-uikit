//
//  TabRouterTests.swift
//  CustomTabTests
//

import Testing
@testable import CustomTab

@MainActor
@Suite("TabRouter")
struct TabRouterTests {
    let router: TabRouter
    let navigator: FakeTabNavigator

    init() {
        router = TabRouter(initialTab: .main)
        navigator = FakeTabNavigator()
        router.navigator = navigator
    }

    // MARK: - Initial state

    @Test("Every tab starts with only its root route")
    func initialStacks() {
        for tab in TabIdentifier.allCases {
            #expect(router.stack(for: tab) == [tab.rootRoute])
            #expect(router.top(for: tab) == tab.rootRoute)
        }
        #expect(router.selectedTab == .main)
        #expect(navigator.calls.isEmpty)
    }

    // MARK: - Push

    @Test("Push on the selected tab appends the route and forwards it to UIKit")
    func pushOnSelectedTab() {
        let details = ScreenRoute.main(.details(itemID: 7))

        router.push(details)

        #expect(router.stack(for: .main) == [.main(.root), details])
        #expect(router.top(for: .main) == details)
        #expect(navigator.calls == [.push(details, tab: .main, animated: true)])
    }

    @Test("Routes with different associated values are different screens")
    func associatedValuesAreDistinct() {
        router.push(.main(.details(itemID: 1)))
        router.push(.main(.details(itemID: 2)))

        #expect(router.stack(for: .main) == [
            .main(.root),
            .main(.details(itemID: 1)),
            .main(.details(itemID: 2)),
        ])
    }

    @Test("Push of another tab's route switches tab and rebuilds its stack as [root, route]")
    func crossTabPush() {
        let details = ScreenRoute.profile(.details)

        router.push(details, animated: false)

        #expect(router.selectedTab == .profile)
        #expect(router.stack(for: .profile) == [.profile(.root), details])
        #expect(router.stack(for: .main) == [.main(.root)], "the previous tab is untouched")
        #expect(navigator.calls == [
            .setStack([.profile(.root), details], tab: .profile, animated: false),
            .selectTab(.profile, animated: false),
        ])
    }

    @Test("Cross-tab push of a root route does not duplicate the root")
    func crossTabPushOfRoot() {
        router.push(.lobby(.root))

        #expect(router.selectedTab == .lobby)
        #expect(router.stack(for: .lobby) == [.lobby(.root)])
    }

    // MARK: - Pop

    @Test("Pop removes the top route and forwards it to UIKit")
    func popRemovesTop() {
        router.push(.main(.details(itemID: 1)))

        router.pop()

        #expect(router.stack(for: .main) == [.main(.root)])
        #expect(navigator.calls.last == .pop(tab: .main, animated: true))
    }

    @Test("Pop on a root screen is a no-op")
    func popOnRootIsNoOp() {
        router.pop()

        #expect(router.stack(for: .main) == [.main(.root)])
        #expect(navigator.calls.isEmpty)
    }

    @Test("Pop only affects the selected tab")
    func popAffectsSelectedTabOnly() {
        router.setStack([.lobby(.root), .lobby(.details)], for: .lobby)
        router.push(.main(.details(itemID: 1)))

        router.pop()

        #expect(router.stack(for: .main) == [.main(.root)])
        #expect(router.stack(for: .lobby) == [.lobby(.root), .lobby(.details)])
    }

    // MARK: - setStack normalisation

    @Test("An empty stack becomes the root route")
    func setStackEmpty() {
        router.setStack([], for: .bonuses)

        #expect(router.stack(for: .bonuses) == [.bonuses(.root)])
        #expect(navigator.calls == [.setStack([.bonuses(.root)], tab: .bonuses, animated: true)])
    }

    @Test("A stack without a root gets the root prepended")
    func setStackPrependsRoot() {
        router.setStack([.profile(.details)], for: .profile)

        #expect(router.stack(for: .profile) == [.profile(.root), .profile(.details)])
    }

    @Test("Routes of other tabs are dropped and UIKit receives the normalised stack")
    func setStackDropsForeignRoutes() {
        router.setStack(
            [.main(.root), .lobby(.details), .main(.details(itemID: 3))],
            for: .main,
            animated: false
        )

        let expected: [ScreenRoute] = [.main(.root), .main(.details(itemID: 3))]
        #expect(router.stack(for: .main) == expected)
        #expect(navigator.calls == [.setStack(expected, tab: .main, animated: false)])
    }

    @Test("selectTab(_:setStack:) sets the stack without animation, then selects the tab")
    func deepLinkIntoTab() {
        router.selectTab(.bonuses, setStack: [.bonuses(.root), .bonuses(.details(bonusID: "vip"))])

        #expect(router.selectedTab == .bonuses)
        #expect(router.top(for: .bonuses) == .bonuses(.details(bonusID: "vip")))
        #expect(navigator.calls == [
            .setStack([.bonuses(.root), .bonuses(.details(bonusID: "vip"))], tab: .bonuses, animated: false),
            .selectTab(.bonuses, animated: true),
        ])
    }

    // MARK: - replaceTop

    @Test("replaceTop swaps the top route")
    func replaceTopSwapsTop() {
        router.push(.main(.details(itemID: 1)))

        router.replaceTop(with: .main(.details(itemID: 2)), animated: false)

        #expect(router.stack(for: .main) == [.main(.root), .main(.details(itemID: 2))])
        #expect(navigator.calls.last == .setStack(
            [.main(.root), .main(.details(itemID: 2))],
            tab: .main,
            animated: false
        ))
    }

    @Test("replaceTop on a root screen keeps the root underneath")
    func replaceTopOnRoot() {
        router.replaceTop(with: .profile(.details))

        #expect(router.stack(for: .profile) == [.profile(.root), .profile(.details)])
        #expect(router.selectedTab == .main, "replaceTop does not switch tabs")
    }

    // MARK: - UIKit → router sync

    @Test("Syncing from UIKit (back swipe) updates the stack without calling back into UIKit")
    func syncFromNavigator() {
        router.push(.main(.details(itemID: 1)))
        let callsBeforeSync = navigator.calls

        router.syncStackFromNavigator([.main(.root)], for: .main)

        #expect(router.stack(for: .main) == [.main(.root)])
        #expect(navigator.calls == callsBeforeSync)
    }

    @Test("Syncing an empty stack falls back to the root route")
    func syncEmptyStack() {
        router.syncStackFromNavigator([], for: .lobby)

        #expect(router.stack(for: .lobby) == [.lobby(.root)])
    }

    // MARK: - reservesTabBarSpace

    @Test("Tab bar space is reserved only while the selected tab shows its root")
    func reservesTabBarSpace() {
        #expect(router.reservesTabBarSpace)

        router.push(.main(.details(itemID: 1)))
        #expect(!router.reservesTabBarSpace)

        router.selectTab(.lobby)
        #expect(router.reservesTabBarSpace, "depends on the selected tab only")

        router.selectTab(.main)
        router.pop()
        #expect(router.reservesTabBarSpace)
    }

    // MARK: - Navigator lifetime

    @Test("The router does not retain its navigator")
    func navigatorIsWeak() {
        let router = TabRouter()
        do {
            let navigator = FakeTabNavigator()
            router.navigator = navigator
            #expect(router.navigator != nil)
        }
        #expect(router.navigator == nil)
    }
}

@MainActor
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
        #expect(!route.isRoot || route == tab.rootRoute)
    }

    @Test("Each tab's root route belongs to that tab", arguments: TabIdentifier.allCases)
    func rootRouteBelongsToTab(tab: TabIdentifier) {
        #expect(tab.rootRoute.tab == tab)
        #expect(tab.rootRoute.isRoot)
    }
}
