import SwiftUI

struct FilterView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var selectedNPAClasses: Set<NPAClass>
    @Binding var selectedNPATypes: Set<NPAType>
    @Binding var selectedSchemeDescs: Set<SchemeDesc>
    @Binding var sortByNPAClass: Bool

    @State private var schemeSearchText = ""

    var onClear: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("NPA Class") {
                    ForEach(NPAClass.allCases, id: \.self) { value in
                        selectionRow(
                            value.rawValue,
                            isSelected: selectedNPAClasses.contains(value)
                        ) {
                            toggle(value, in: &selectedNPAClasses)
                        }
                    }
                }

                Section("NPA Type") {
                    ForEach(NPAType.allCases, id: \.self) { value in
                        selectionRow(
                            value.rawValue,
                            isSelected: selectedNPATypes.contains(value)
                        ) {
                            toggle(value, in: &selectedNPATypes)
                        }
                    }
                }

                Section("Scheme") {
                    TextField("Search schemes", text: $schemeSearchText)
                        .textInputAutocapitalization(.characters)

                    ForEach(filteredSchemeDescs, id: \.self) { value in
                        selectionRow(
                            value.rawValue,
                            isSelected: selectedSchemeDescs.contains(value)
                        ) {
                            toggle(value, in: &selectedSchemeDescs)
                        }
                    }
                }

                Section("Sort") {
                    Toggle("Sort NPA in ascending order", isOn: $sortByNPAClass)
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear") {
                        onClear()
                        schemeSearchText = ""
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var filteredSchemeDescs: [SchemeDesc] {
        let query = schemeSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return SchemeDesc.allCases }

        return SchemeDesc.allCases.filter {
            $0.rawValue.localizedCaseInsensitiveContains(query)
        }
    }

    private func selectionRow(
        _ title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func toggle<Value: Hashable>(
        _ value: Value,
        in selection: inout Set<Value>
    ) {
        if selection.contains(value) {
            selection.remove(value)
        } else {
            selection.insert(value)
        }
    }
}

#Preview {
    FilterView(
        selectedNPAClasses: .constant([]),
        selectedNPATypes: .constant([]),
        selectedSchemeDescs: .constant([]),
        sortByNPAClass: .constant(true),
        onClear: {}
    )
}
