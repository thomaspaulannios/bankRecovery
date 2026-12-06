//
//  AuthenticationManager.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//



import SwiftUI
import LocalAuthentication
public import Combine

@MainActor
final class AuthenticationManager: ObservableObject {

    @Published var isAuthenticated = false
    @Published var errorMessage: String?

    func authenticate() async {

        let context = LAContext()
        context.localizedCancelTitle = "Cancel"

        var error: NSError?

        guard context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        ) else {
            errorMessage = error?.localizedDescription
            return
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Authenticate to unlock the application"
            )

            isAuthenticated = success

        } catch {
            isAuthenticated = false
            errorMessage = error.localizedDescription
        }
    }

    func lock() {
        isAuthenticated = false
        errorMessage = nil
    }
}
