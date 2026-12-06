//
//  Bank_RecoveryApp.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 05/12/26.
//


import SwiftUI
import SwiftData

@main
struct Bank_RecoveryApp: App {

    @StateObject private var authManager = AuthenticationManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                Group {
                    if authManager.isAuthenticated {
                        HomeView(authManager: authManager)
                    } else {
                        LockView(authManager: authManager)
                    }
                }
                .navigationBarBackButtonHidden()
            }
            .onChange(of: scenePhase) { _, newPhase in
                switch newPhase {
                case .background:
                    authManager.lock()

                default:
                    break
                }
            }
            .modelContainer(for: [PersistedAccount.self, Item.self])
        }
    }
}

