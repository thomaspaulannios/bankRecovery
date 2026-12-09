//
//  AccountRowView.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//



import SwiftUI

struct AccountRowView: View {

    let account: BankRecoveryModel

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(account.name)
                .font(.headline)
                .foregroundStyle(.primary)

            Text("A/c No: " + String(account.accountNumber))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Scheme: " + (account.schemeDesc?.rawValue ?? "-"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack {

                Text(account.npaClass?.rawValue ?? "-")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.orange.opacity(0.15))
                    .clipShape(Capsule())

                Text(account.npaType?.rawValue ?? "-")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.blue.opacity(0.15))
                    .clipShape(Capsule())

                Spacer()
            }
        }
        .padding(.vertical, 6)
    }
}
