//
//  BonusesDetailsView.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import CustomTabKit
import SwiftUI

struct BonusesDetailsView: View {
    @Environment(AppRouter.self) private var router

    let bonusID: String

    private let screenBackground = Color(red: 0.22, green: 0.12, blue: 0.07)

    var body: some View {
        VStack(spacing: 16) {
            Text("Bonuses details")
                .font(.title2)
                .bold()

            Text("Bonus: \(bonusID)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button("Open lobby") {
                router.selectTab(.lobby, setStack: [.lobby(.root)], animated: true)
            }
        }
        .padding()
        .tabScreenChrome(background: screenBackground)
    }
}
