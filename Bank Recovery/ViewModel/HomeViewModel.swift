import Combine
import SwiftData
import Foundation
@MainActor
final class HomeViewModel: ObservableObject {

    @Published var accounts: [BankRecoveryModel] = []
    @Published var isImporting = false
    @Published var errorMessage: String?

    // SwiftData context injected from the environment (pass from a caller) or created lazily
    private var modelContext: ModelContext?

    // MARK: - Init
    init(modelContext: ModelContext? = nil) {
        self.modelContext = modelContext
        // Load cached data on startup
        loadFromLocalCache()
    }

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        // Reload after context is set if needed
        if accounts.isEmpty { loadFromLocalCache() }
    }

    // MARK: - Import Excel and persist
    func importExcel(from url: URL) {

        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        isImporting = true
        defer { isImporting = false }

        do {
            let result = try XLSXReader.read(url: url)

            guard let recoveryData = result.sheets.first else {
                errorMessage = "No worksheet found."
                return
            }

            let rows = recoveryData.rows

            guard rows.count > 2 else {
                errorMessage = "No account records found."
                return
            }

            // Skip first two Excel rows
            let parsed = BankRecoveryMapper.map(Array(rows.dropFirst(2)))

            if parsed.isEmpty {
                errorMessage = "No valid account records found."
                accounts = []
            } else {
                errorMessage = nil
                // Update in-memory
                accounts = parsed
                // Persist to SwiftData (selective clear + save)
                persistAccounts(parsed)
            }

        } catch {
            errorMessage = error.localizedDescription
            accounts = []
        }
    }

    // MARK: - Local cache using SwiftData
    private func loadFromLocalCache() {
        guard let context = modelContext else { return }
        do {
            let descriptor = FetchDescriptor<PersistedAccount>(sortBy: [SortDescriptor(\.accountNumber)])
            let persisted = try context.fetch(descriptor)
            self.accounts = persisted.map { $0.toDomain() }
        } catch {
            // Non-fatal: keep going without local cache
            self.errorMessage = error.localizedDescription
        }
    }

    private func persistAccounts(_ newAccounts: [BankRecoveryModel]) {
        guard let context = modelContext else { return }

        do {
            // 1) Fetch existing accounts keyed by accountNumber
            let existing = try context.fetch(FetchDescriptor<PersistedAccount>())
            var existingById: [Int: PersistedAccount] = Dictionary(uniqueKeysWithValues: existing.map { ($0.accountNumber, $0) })

            // 2) Upsert new/updated records
            var seenIds = Set<Int>()
            for model in newAccounts {
                seenIds.insert(model.accountNumber)
                if let entity = existingById[model.accountNumber] {
                    // Update existing
                    entity.update(from: model)
                } else {
                    // Insert new
                    let entity = PersistedAccount(from: model)
                    context.insert(entity)
                }
            }

            // 3) Delete records that are no longer present in the new Excel
            for (id, entity) in existingById where !seenIds.contains(id) {
                context.delete(entity)
            }

            try context.save()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}
