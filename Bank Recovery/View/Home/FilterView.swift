import SwiftUI

struct FilterView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var selectedNPAClass: NPAClass?
    @Binding var selectedNPAType: NPAType?

    var onClear: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("NPA Class") {
                    Picker("Class", selection: Binding(
                        get: { selectedNPAClass },
                        set: { newValue in selectedNPAClass = newValue }
                    )) {
                        Text("All").tag(NPAClass?.none)
                        ForEach(NPAClass.allCases, id: \.self) { value in
                            Text(value.rawValue).tag(Optional(value))
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                Section("NPA Type") {
                    Picker("Type", selection: Binding(
                        get: { selectedNPAType },
                        set: { newValue in selectedNPAType = newValue }
                    )) {
                        Text("All").tag(NPAType?.none)
                        ForEach(NPAType.allCases, id: \.self) { value in
                            Text(value.rawValue).tag(Optional(value))
                        }
                    }
                    .pickerStyle(.navigationLink)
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
}

#Preview {
    FilterView(
        selectedNPAClass: .constant(nil),
        selectedNPAType: .constant(nil),
        onClear: {}
    )
}
