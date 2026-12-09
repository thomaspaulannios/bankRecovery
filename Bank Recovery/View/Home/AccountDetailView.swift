//
//  AccountDetailView.swift
//  Bank Recovery
//
//  Created by Thomas Paul on 06/12/26.
//



import SwiftUI

struct AccountDetailView: View {

    let account: BankRecoveryModel

    var body: some View {

        List {

            // MARK: Basic Details

            Section("Account Details") {

                detailRow("SL No", "\(account.slNo)")
                detailRow("Scheme", account.schemeDesc?.rawValue ?? "Unknown")
                detailRow("Account Number", String(account.accountNumber))
                detailRow("Name", account.name)
                detailRow("Phone", "\(account.phoneNum)")
                detailRow("Issue Date", account.issueDate)
            }

            // MARK: Financial Details

            Section("Loan Details") {

                detailRow("Loan Amount", account.loanAmount)
                detailRow("Principal Overdue", account.prncplOvd)
                detailRow("Interest Due", account.interestDue)
                detailRow("NPA Amount", account.npaAmount)
                detailRow("NPA Class", account.npaClass?.rawValue)
                detailRow("NPA Type", account.npaType?.rawValue)
            }

            // MARK: Ordinary Notice

            Section("Ordinary Notice") {

                detailRow(
                    "Ordinary Notice",
                    account.ordinaryNotice
                )
            }

            // MARK: RR

            if let rr = account.rr {

                Section {

                    detailRow("Registration Notice", rr.regNoticeRR)
                    detailRow("RR Number", rr.rrNumber)
                    detailRow("RR Date", rr.rrDate)

                } header: {

                    sectionHeader(
                        "RR - Revenue Recovery",
                        color: .blue,
                        icon: "doc.text"
                    )
                }
            }

            // MARK: ARC

            if let arc = account.arc {

                Section {

                    detailRow("Registration Notice", arc.regNoticeARC)
                    detailRow("ARC Number", arc.arcNumber)
                    detailRow("ARC Date", arc.arcDate)
                    detailRow("ARC Award", arc.arcAward)
                    detailRow("EP Filing", arc.epFiling)
                    detailRow("EP Sale", arc.epSale)

                } header: {

                    sectionHeader(
                        "ARC Details",
                        color: .purple,
                        icon: "building.columns"
                    )
                }
            }

            // MARK: SARFAESI

            if let sarfaesi = account.sarfaesi {

                Section {

                    detailRow("Registration Notice", sarfaesi.regNoticeSARFAESI)
                    detailRow("SARFAESI 13-2", sarfaesi.sarfaesi13_2)
                    detailRow("SARFAESI 13-4", sarfaesi.sarfaesi13_4)
                    detailRow("Publication", sarfaesi.sarfPub)
                    detailRow("CJM", sarfaesi.sarfCJM)
                    detailRow("Eviction", sarfaesi.sarfEviction)
                    detailRow("Valuation", sarfaesi.sarfValuation)
                    detailRow("Price", sarfaesi.sarfPrice)
                    detailRow("Sale 1", sarfaesi.sarfSale1)
                    detailRow("Sale 2", sarfaesi.sarfSale2)
                    detailRow("Sale 3", sarfaesi.sarfSale3)

                } header: {

                    sectionHeader(
                        "SARFAESI Details",
                        color: .orange,
                        icon: "house"
                    )
                }
            }

            // MARK: Other Actions

            if let otherActions = account.otherActions {

                Section("Other Actions") {
                    Text(otherActions)
                }
            }
        }
        .navigationTitle(account.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Reusable Detail Row

    @ViewBuilder
    private func detailRow(
        _ title: String,
        _ value: String?
    ) -> some View {

        HStack(alignment: .top) {

            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value?.isEmpty == false ? value! : "-")
                .multilineTextAlignment(.trailing)
                .foregroundStyle(.primary)
        }
    }

    private func detailRow(
        _ title: String,
        _ value: Double?
    ) -> some View {

        detailRow(
            title,
            value.map { $0.formatted() }
        )
    }

    private func detailRow(
        _ title: String,
        _ value: Int?
    ) -> some View {

        detailRow(
            title,
            value.map { String($0) }
        )
    }

    // MARK: Section Header

    private func sectionHeader(
        _ title: String,
        color: Color,
        icon: String
    ) -> some View {

        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundStyle(color)
    }
}
