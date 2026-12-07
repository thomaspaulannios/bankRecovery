import SwiftUI

struct FilterView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var selectedNPAClasses: Set<NPAClass>
    @Binding var selectedNPATypes: Set<NPAType>
    @Binding var sortByNPAClass: Bool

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

                Section("Sort") {
                    Toggle("Sort NPA in ascending order", isOn: $sortByNPAClass)
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear") {
                        onClear()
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
        sortByNPAClass: .constant(true),
        onClear: {}
    )
}
