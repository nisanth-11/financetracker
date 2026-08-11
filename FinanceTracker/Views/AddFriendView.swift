import SwiftUI
import SwiftData

struct AddFriendView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var onCreate: ((Friend) -> Void)?

    @State private var name = ""
    @State private var colorHex = "#007AFF"

    private let colorOptions = [
        "#007AFF", "#34C759", "#FF9500", "#AF52DE", "#FF2D55",
        "#5856D6", "#FFCC00", "#00C7BE", "#FF3B30", "#8E8E93"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Friend's name", text: $name)
                }

                Section("Color") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 36))], spacing: 12) {
                        ForEach(colorOptions, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Circle()
                                        .stroke(.primary, lineWidth: colorHex == hex ? 2 : 0)
                                        .padding(-3)
                                )
                                .onTapGesture { colorHex = hex }
                        }
                    }
                }
            }
            .navigationTitle("New Friend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let friend = Friend(name: name.trimmingCharacters(in: .whitespaces), colorHex: colorHex)
        modelContext.insert(friend)
        try? modelContext.save()
        onCreate?(friend)
        dismiss()
    }
}

#Preview {
    AddFriendView()
        .modelContainer(for: [Friend.self], inMemory: true)
}
