//
//  LockView.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//


import SwiftUI

struct LockView: View {

    @ObservedObject var authManager: AuthenticationManager

    var body: some View {
        VStack(spacing: 20) {

            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 65))
                .foregroundStyle(.blue)

            Text("Authenticate to access your account")
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                Task {
                    await authManager.authenticate()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "faceid")
                        .font(.system(size: 25))

                    Text("Unlock with Face ID")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(.blue)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.bottom, 20)
        }
        .padding(.horizontal, 24)
        .padding(.top, 30)
        .alert(
            "Authentication Failed",
            isPresented: Binding(
                get: { authManager.errorMessage != nil },
                set: { if !$0 { authManager.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authManager.errorMessage ?? "")
        }
    }
}
