//
//  TabIdentifier.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import Foundation

nonisolated enum TabIdentifier: CaseIterable, Hashable, Sendable {
    case main
    case lobby
    case menu
    case bonuses
    case profile
}

