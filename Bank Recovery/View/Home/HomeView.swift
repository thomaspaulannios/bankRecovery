import SwiftUI
import UniformTypeIdentifiers
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext

    @ObservedObject var authManager: AuthenticationManager

    @StateObject private var viewModel = HomeViewModel()

    @State private var showFilePicker = false
    @State private var showFilters = false
    @State private var selectedNPAClass: NPAClass? = nil
    @State private var selectedNPAType: NPAType? = nil

    private var filteredAccounts: [BankRecoveryModel] {
        viewModel.accounts.filter { account in
            let classMatch = selectedNPAClass == nil || account.npaClass == selectedNPAClass
            let typeMatch = selectedNPAType == nil || account.npaType == selectedNPAType
            return classMatch && typeMatch
        }
    }

    var body: some View {

        VStack(spacing: 0) {

            // Account List
            if filteredAccounts.isEmpty {

                Spacer()

                ContentUnavailableView(
                    "No Accounts",
                    systemImage: "person.crop.rectangle.stack",
                    description: Text("Import an Excel file to view accounts")
                )

                Spacer()

            } else {

                List {
                    ForEach(filteredAccounts) { account in

                        NavigationLink {
                            AccountDetailView(account: account)
                        } label: {

                            AccountRowView(account: account)
                        }
                    }
                }
                .listStyle(.plain)
            }

            // Bottom Import Button
            Button {
                showFilePicker = true
            } label: {

                Label(
                    "Import Excel",
                    systemImage: "filemenu.and.selection"
                )
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(.blue)
                .clipShape(RoundedRectangle(cornerRadius: 15))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .navigationTitle("Bank Recovery")
        .toolbar {

            ToolbarItem(placement: .topBarLeading) {
                Button {
                    showFilters = true
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {

                Button {
                    authManager.lock()
                } label: {
                    Label("Lock", systemImage: "lock.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [
                UTType(filenameExtension: "xlsx")!
            ],
            allowsMultipleSelection: false
        ) { result in

            switch result {

            case .success(let urls):
                guard let url = urls.first else { return }
                viewModel.importExcel(from: url)

            case .failure(let error):
                viewModel.errorMessage = error.localizedDescription
            }
        }
        .alert(
            "Excel Import",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: {
                    if !$0 {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .sheet(isPresented: $showFilters) {
            FilterView(
                selectedNPAClass: $selectedNPAClass,
                selectedNPAType: $selectedNPAType,
                onClear: {
                    selectedNPAClass = nil
                    selectedNPAType = nil
                }
            )
            .presentationDetents([.medium, .large])
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
    }
}

