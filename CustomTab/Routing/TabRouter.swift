//
//  TabRouter.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import Foundation
import Observation

/// Single source of truth for tab selection and per-tab navigation stacks.
///
/// The router owns the *intent* (which tab, which screens) and forwards every
/// change to a `TabNavigator`, which applies it to UIKit. When UIKit changes the
/// stack on its own (back button, interactive back swipe), the navigator reports
/// the new stack through `syncStackFromNavigator(_:for:)`.
///
/// Invariant: every stack is non-empty, contains only routes of its own tab and
/// starts with that tab's root route.
@MainActor
@Observable
final class TabRouter {
    private(set) var selectedTab: TabIdentifier

    private var stacksByTab: [TabIdentifier: [ScreenRoute]]

    @ObservationIgnored
    weak var navigator: TabNavigator?

    /// `true` while the selected tab shows its root screen, i.e. while the custom
    /// tab bar is visible and screens must keep space for it.
    var reservesTabBarSpace: Bool {
        stack(for: selectedTab).count <= 1
    }

    init(initialTab: TabIdentifier = .main) {
        selectedTab = initialTab
        stacksByTab = Dictionary(
            uniqueKeysWithValues: TabIdentifier.allCases.map { ($0, [$0.rootRoute]) }
        )
    }

    // MARK: - Reading state

    func stack(for tab: TabIdentifier) -> [ScreenRoute] {
        stacksByTab[tab] ?? [tab.rootRoute]
    }

    func top(for tab: TabIdentifier) -> ScreenRoute {
        stack(for: tab).last ?? tab.rootRoute
    }

    // MARK: - Navigation

    func selectTab(_ tab: TabIdentifier, animated: Bool = true) {
        selectedTab = tab
        navigator?.selectTab(tab, animated: animated)
    }

    /// Replaces the stack of `tab` and then switches to it ("deep link" into a tab).
    func selectTab(_ tab: TabIdentifier, setStack stack: [ScreenRoute], animated: Bool = true) {
        setStack(stack, for: tab, animated: false)
        selectTab(tab, animated: animated)
    }

    /// Pushes `route` onto its own tab.
    ///
    /// If the route belongs to another tab, that tab is selected and its stack is
    /// rebuilt as `[root, route]`.
    func push(_ route: ScreenRoute, animated: Bool = true) {
        guard route.tab == selectedTab else {
            selectTab(route.tab, setStack: [route], animated: animated)
            return
        }

        stacksByTab[selectedTab, default: [selectedTab.rootRoute]].append(route)
        navigator?.push(route, on: selectedTab, animated: animated)
    }

    /// Pops the top screen of the selected tab. The root screen is never popped.
    func pop(animated: Bool = true) {
        var stack = stack(for: selectedTab)
        guard stack.count > 1 else { return }
        stack.removeLast()
        stacksByTab[selectedTab] = stack
        navigator?.pop(on: selectedTab, animated: animated)
    }

    func setStack(_ stack: [ScreenRoute], for tab: TabIdentifier, animated: Bool = true) {
        let normalized = Self.normalize(stack, for: tab)
        stacksByTab[tab] = normalized
        navigator?.setStack(normalized, for: tab, animated: animated)
    }

    /// Replaces the top screen of the route's tab. Replacing the root screen with
    /// a non-root route keeps the root underneath it.
    func replaceTop(with route: ScreenRoute, animated: Bool = true) {
        var stack = stack(for: route.tab)
        stack.removeLast()
        stack.append(route)
        setStack(stack, for: route.tab, animated: animated)
    }

    // MARK: - UIKit → router

    /// Updates the stored stack after UIKit changed it (back button, back swipe).
    /// Does not call back into the navigator.
    func syncStackFromNavigator(_ stack: [ScreenRoute], for tab: TabIdentifier) {
        stacksByTab[tab] = Self.normalize(stack, for: tab)
    }

    // MARK: - Helpers

    /// Drops routes that belong to other tabs and guarantees the stack starts with
    /// the tab's root route.
    static func normalize(_ stack: [ScreenRoute], for tab: TabIdentifier) -> [ScreenRoute] {
        let ownRoutes = stack.filter { $0.tab == tab }
        guard ownRoutes.first == tab.rootRoute else {
            return [tab.rootRoute] + ownRoutes
        }
        return ownRoutes
    }
}

/// The UIKit side of navigation. Implemented by `CustomTabController`; replaced by a
/// fake in unit tests.
@MainActor
protocol TabNavigator: AnyObject {
    func selectTab(_ tab: TabIdentifier, animated: Bool)
    func setStack(_ stack: [ScreenRoute], for tab: TabIdentifier, animated: Bool)
    func push(_ route: ScreenRoute, on tab: TabIdentifier, animated: Bool)
    func pop(on tab: TabIdentifier, animated: Bool)
}
