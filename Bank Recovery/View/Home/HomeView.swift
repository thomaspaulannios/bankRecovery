import SwiftUI
import UniformTypeIdentifiers
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext

    @ObservedObject var authManager: AuthenticationManager

    @StateObject private var viewModel = HomeViewModel()

    @State private var showFilePicker = false
    @State private var showFilters = false
    @State private var selectedNPAClasses: Set<NPAClass> = []
    @State private var selectedNPATypes: Set<NPAType> = []
    @State private var selectedSchemeDescs: Set<SchemeDesc> = []
    @State private var sortByNPAClass = true
    @State private var searchText: String = ""
    @State private var effectiveSearchText: String = ""

    private var filteredAccounts: [BankRecoveryModel] {
        viewModel.accounts.filter { account in
            let classMatch = selectedNPAClasses.isEmpty || account.npaClass.map(selectedNPAClasses.contains) == true
            let typeMatch = selectedNPATypes.isEmpty || account.npaType.map(selectedNPATypes.contains) == true
            let schemeMatch = selectedSchemeDescs.isEmpty || account.schemeDesc.map(selectedSchemeDescs.contains) == true

            // Search filter: matches name or account number
            let query = effectiveSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
            if query.isEmpty {
                return classMatch && typeMatch && schemeMatch
            }

            let nameMatch = account.name.localizedCaseInsensitiveContains(query)
            let accountMatch: Bool = {
                // Only attempt numeric match if query contains only digits
                let digitsOnly = CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: query)) && !query.isEmpty
                if digitsOnly {
                    let accountString = String(account.accountNumber)
                    return accountString.contains(query)
                } else {
                    return false
                }
            }()

            return classMatch && typeMatch && schemeMatch && (nameMatch || accountMatch)
        }
    }

    private var displayedAccounts: [BankRecoveryModel] {
        let classOrder: [NPAClass] = [.d3, .d2, .d1, .subStd, .sma2, .sma1]
        return filteredAccounts.sorted { first, second in
            guard let firstClass = first.npaClass else {
                return false
            }
            guard let secondClass = second.npaClass else {
                return true
            }

            let firstRank = classOrder.firstIndex(of: firstClass) ?? classOrder.count
            let secondRank = classOrder.firstIndex(of: secondClass) ?? classOrder.count
            return sortByNPAClass
                ? firstRank < secondRank
                : firstRank > secondRank
        }
    }

    private var hasActiveFilter: Bool {
        !selectedNPAClasses.isEmpty ||
        !selectedNPATypes.isEmpty ||
        !selectedSchemeDescs.isEmpty
    }

    private var filteredNPATotal: Double {
        filteredAccounts.reduce(0) { total, account in
            total + (account.npaAmount ?? 0)
        }
    }

    var body: some View {

        VStack(spacing: 0) {

            if hasActiveFilter {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 0) {
                        Text("Number of records: ")
                        Text(String(filteredAccounts.count))
                            .font(.headline)
                            .bold()
                            .foregroundStyle(.red)
                    }
                    HStack(spacing: 0) {
                        Text("Total NPA amount: ")
                        Text("Rs: \(Int(filteredNPATotal))")
                            .font(.headline)
                            .bold()
                            .foregroundStyle(.red)
                    }
                }
                .font(.subheadline.weight(.medium))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            // Account List
            if displayedAccounts.isEmpty {

                Spacer()

                ContentUnavailableView(
                    "No Accounts",
                    systemImage: "person.crop.rectangle.stack",
                    description: Text("Import an Excel file to view accounts")
                )

                Spacer()

            } else {

                List {
                    ForEach(displayedAccounts) { account in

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
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search by name or account number"
        )
        .textInputAutocapitalization(.never)
        .disableAutocorrection(true)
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
                selectedNPAClasses: $selectedNPAClasses,
                selectedNPATypes: $selectedNPATypes,
                selectedSchemeDescs: $selectedSchemeDescs,
                sortByNPAClass: $sortByNPAClass,
                onClear: {
                    selectedNPAClasses.removeAll()
                    selectedNPATypes.removeAll()
                    selectedSchemeDescs.removeAll()
                    sortByNPAClass = true
                }
            )
            .presentationDetents([.medium, .large])
        }
        .onChange(of: searchText) { newValue in
            // Debounce updates slightly to keep UI smooth while typing
            let current = newValue
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                if current == searchText { // still the latest
                    effectiveSearchText = current
                }
            }
        }
        .onAppear {
            effectiveSearchText = searchText
            viewModel.setModelContext(modelContext)
        }
    }
}

