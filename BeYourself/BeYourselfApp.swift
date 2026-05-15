//
//  BeYourselfApp.swift
//  BeYourself
//
//  Created by Aymeric on 14/05/2026.
//

import SwiftUI

@main
struct BeYourselfApp: App {
    @StateObject private var coordinator = AppCoordinator(services: .live)

    var body: some Scene {
        WindowGroup {
            self.coordinator.makeRoot()
                .environmentObject(self.coordinator)
        }
    }
}
