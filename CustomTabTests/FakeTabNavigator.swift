//
//  FakeTabNavigator.swift
//  CustomTabTests
//

@testable import CustomTab

/// Records every command `TabRouter` sends to the UIKit layer.
@MainActor
final class FakeTabNavigator: TabNavigator {
    enum Call: Equatable {
        case selectTab(TabIdentifier, animated: Bool)
        case setStack([ScreenRoute], tab: TabIdentifier, animated: Bool)
        case push(ScreenRoute, tab: TabIdentifier, animated: Bool)
        case pop(tab: TabIdentifier, animated: Bool)
    }

    private(set) var calls: [Call] = []

    func selectTab(_ tab: TabIdentifier, animated: Bool) {
        calls.append(.selectTab(tab, animated: animated))
    }

    func setStack(_ stack: [ScreenRoute], for tab: TabIdentifier, animated: Bool) {
        calls.append(.setStack(stack, tab: tab, animated: animated))
    }

    func push(_ route: ScreenRoute, on tab: TabIdentifier, animated: Bool) {
        calls.append(.push(route, tab: tab, animated: animated))
    }

    func pop(on tab: TabIdentifier, animated: Bool) {
        calls.append(.pop(tab: tab, animated: animated))
    }
}
