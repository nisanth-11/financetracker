import SwiftUI
import SwiftData

struct AddEditSubscriptionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \TransactionCategory.sortOrder) private var allCategories: [TransactionCategory]

    let subscription: Subscription?

    @State private var name = ""
    @State private var amountText = ""
    @State private var cycle: BillingCycle = .monthly
    @State private var nextBillingDate: Date = .now
    @State private var selectedCategory: TransactionCategory?
    @State private var isActive = true

    private var expenseCategories: [TransactionCategory] {
        allCategories.filter { $0.kind == .expense }
    }

    private var isValid: Bool {
        guard let value = Double(amountText), value > 0 else { return false }
        return !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name (e.g. Netflix)", text: $name)
                    HStack {
                        Text(AppSettings.currencyCode)
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                    }
                    Picker("Billing Cycle", selection: $cycle) {
                        ForEach(BillingCycle.allCases) { c in
                            Text(c.label).tag(c)
                        }
                    }
                    DatePicker("Next Renewal", selection: $nextBillingDate, displayedComponents: .date)
                    Toggle("Active", isOn: $isActive)
                }

                Section("Category") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 84))], spacing: 12) {
                        ForEach(expenseCategories) { category in
                            SubscriptionCategoryChip(
                                category: category,
                                isSelected: selectedCategory?.persistentModelID == category.persistentModelID
                            )
                            .onTapGesture { selectedCategory = category }
                        }
                    }
                    .padding(.vertical, 4)
                }

                if subscription != nil {
                    Section {
                        Button("Delete Subscription", role: .destructive) {
                            deleteSubscription()
                        }
                    }
                }
            }
            .navigationTitle(subscription == nil ? "Add Subscription" : "Edit Subscription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!isValid)
                }
            }
            .onAppear(perform: loadInitialState)
        }
    }

    private func loadInitialState() {
        if let subscription {
            name = subscription.name
            amountText = String(format: "%.2f", subscription.amount)
            cycle = subscription.cycle
            nextBillingDate = subscription.nextBillingDate
            selectedCategory = subscription.category
            isActive = subscription.isActive
        } else {
            selectedCategory = expenseCategories.first
        }
    }

    private func save() {
        guard let amount = Double(amountText) else { return }
        let trimmedName = name.trimmingCharacters(in: .whitespaces)

        if let subscription {
            subscription.name = trimmedName
            subscription.amount = amount
            subscription.cycle = cycle
            subscription.nextBillingDate = nextBillingDate
            subscription.category = selectedCategory
            subscription.isActive = isActive
        } else {
            let newSubscription = Subscription(
                name: trimmedName,
                amount: amount,
                cycle: cycle,
                nextBillingDate: nextBillingDate,
                category: selectedCategory
            )
            modelContext.insert(newSubscription)
        }

        try? modelContext.save()
        dismiss()
    }

    private func deleteSubscription() {
        if let subscription {
            modelContext.delete(subscription)
            try? modelContext.save()
        }
        dismiss()
    }
}

private struct SubscriptionCategoryChip: View {
    let category: TransactionCategory
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color(hex: category.colorHex).opacity(isSelected ? 1 : 0.2))
                    .frame(width: 44, height: 44)
                Image(systemName: category.symbolName)
                    .foregroundStyle(isSelected ? .white : Color(hex: category.colorHex))
            }
            Text(category.name)
                .font(.caption2)
                .lineLimit(1)
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
        }
        .frame(width: 76)
    }
}

#Preview {
    AddEditSubscriptionView(subscription: nil)
        .modelContainer(for: [Subscription.self, TransactionCategory.self], inMemory: true)
}
