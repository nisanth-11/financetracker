import SwiftUI
import SwiftData

struct AddEditTransactionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \TransactionCategory.sortOrder) private var allCategories: [TransactionCategory]
    @Query(sort: \Friend.name) private var allFriends: [Friend]

    let transaction: Transaction?

    @State private var kind: TransactionKind = .expense
    @State private var amountText: String = ""
    @State private var note: String = ""
    @State private var date: Date = .now
    @State private var selectedCategory: TransactionCategory?

    @State private var isSplit = false
    @State private var totalBillText: String = ""
    @State private var selectedFriendIDs: Set<PersistentIdentifier> = []
    @State private var includeMyself = true
    @State private var showingAddFriend = false

    private var categoriesForKind: [TransactionCategory] {
        allCategories.filter { $0.kind == kind }
    }

    private var splitParticipantCount: Int { selectedFriendIDs.count + (includeMyself ? 1 : 0) }

    private var perPersonShare: Double {
        guard let total = Double(totalBillText), total > 0, splitParticipantCount > 0 else { return 0 }
        return total / Double(splitParticipantCount)
    }

    private var yourShare: Double { includeMyself ? perPersonShare : 0 }

    private var isValid: Bool {
        if isSplit {
            guard let total = Double(totalBillText), total > 0 else { return false }
            guard splitParticipantCount > 0 else { return false }
            return selectedCategory != nil
        } else {
            guard let value = Double(amountText), value > 0 else { return false }
            return selectedCategory != nil
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Type", selection: $kind) {
                        ForEach(TransactionKind.allCases) { k in
                            Text(k.label).tag(k)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: kind) {
                        if selectedCategory?.kind != kind {
                            selectedCategory = categoriesForKind.first
                        }
                        if kind == .income {
                            isSplit = false
                        }
                    }

                    if isSplit {
                        HStack {
                            Text(AppSettings.currencyCode)
                                .foregroundStyle(.secondary)
                            TextField("Total bill amount", text: $totalBillText)
                                .keyboardType(.decimalPad)
                                .font(.title2.monospacedDigit())
                        }
                    } else {
                        HStack {
                            Text(AppSettings.currencyCode)
                                .foregroundStyle(.secondary)
                            TextField("0.00", text: $amountText)
                                .keyboardType(.decimalPad)
                                .font(.title2.monospacedDigit())
                        }
                    }

                    DatePicker("Date", selection: $date, displayedComponents: .date)

                    if kind == .expense {
                        Toggle("Split with Friends", isOn: $isSplit.animation())
                    }
                }

                if isSplit {
                    Section("Split With") {
                        Toggle("Include my own share", isOn: $includeMyself)

                        if perPersonShare > 0 {
                            if includeMyself {
                                Text("Your share: \(yourShare.asCurrency) · Each friend: \(perPersonShare.asCurrency)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            } else {
                                Text("Not your expense — fully split among friends, \(perPersonShare.asCurrency) each")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if allFriends.isEmpty {
                            Text("Add a friend to split this expense.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 84))], spacing: 12) {
                                ForEach(allFriends) { friend in
                                    FriendChip(
                                        friend: friend,
                                        isSelected: selectedFriendIDs.contains(friend.persistentModelID)
                                    )
                                    .onTapGesture {
                                        if selectedFriendIDs.contains(friend.persistentModelID) {
                                            selectedFriendIDs.remove(friend.persistentModelID)
                                        } else {
                                            selectedFriendIDs.insert(friend.persistentModelID)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }

                        Button {
                            showingAddFriend = true
                        } label: {
                            Label("Add Friend", systemImage: "person.badge.plus")
                        }
                    }
                }

                Section("Category") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 84))], spacing: 12) {
                        ForEach(categoriesForKind) { category in
                            CategoryChip(
                                category: category,
                                isSelected: selectedCategory?.persistentModelID == category.persistentModelID
                            )
                            .onTapGesture {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Note") {
                    TextField("Optional note", text: $note)
                }

                if transaction != nil {
                    Section {
                        Button("Delete Transaction", role: .destructive) {
                            deleteTransaction()
                        }
                    }
                }
            }
            .navigationTitle(transaction == nil ? "Add Transaction" : "Edit Transaction")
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
            .sheet(isPresented: $showingAddFriend) {
                AddFriendView { friend in
                    selectedFriendIDs.insert(friend.persistentModelID)
                }
            }
        }
    }

    private func loadInitialState() {
        if let transaction {
            kind = transaction.kind
            amountText = String(format: "%.2f", transaction.amount)
            note = transaction.note
            date = transaction.date
            selectedCategory = transaction.category
            isSplit = transaction.isSplit
            if transaction.isSplit {
                totalBillText = String(format: "%.2f", transaction.splitTotalAmount ?? transaction.amount)
                selectedFriendIDs = Set(transaction.splitShares.compactMap { $0.friend?.persistentModelID })
                includeMyself = transaction.splitIncludesMe
            }
        } else {
            selectedCategory = categoriesForKind.first
        }
    }

    private func save() {
        if isSplit {
            guard let total = Double(totalBillText), total > 0, splitParticipantCount > 0 else { return }
            let share = total / Double(splitParticipantCount)
            let friendsToSplitWith = allFriends.filter { selectedFriendIDs.contains($0.persistentModelID) }

            let targetTransaction: Transaction
            if let transaction {
                for oldShare in transaction.splitShares {
                    modelContext.delete(oldShare)
                }
                transaction.amount = total
                transaction.note = note
                transaction.date = date
                transaction.kind = .expense
                transaction.category = selectedCategory
                transaction.isSplit = true
                transaction.splitTotalAmount = total
                transaction.splitIncludesMe = includeMyself
                targetTransaction = transaction
            } else {
                let newTransaction = Transaction(
                    amount: total,
                    note: note,
                    date: date,
                    kind: .expense,
                    category: selectedCategory
                )
                newTransaction.isSplit = true
                newTransaction.splitTotalAmount = total
                newTransaction.splitIncludesMe = includeMyself
                modelContext.insert(newTransaction)
                targetTransaction = newTransaction
            }

            for friend in friendsToSplitWith {
                let newShare = SplitShare(friend: friend, amount: share, transaction: targetTransaction)
                modelContext.insert(newShare)
            }
        } else {
            guard let amount = Double(amountText) else { return }

            if let transaction {
                for oldShare in transaction.splitShares {
                    modelContext.delete(oldShare)
                }
                transaction.amount = amount
                transaction.note = note
                transaction.date = date
                transaction.kind = kind
                transaction.category = selectedCategory
                transaction.isSplit = false
                transaction.splitTotalAmount = nil
            } else {
                let newTransaction = Transaction(
                    amount: amount,
                    note: note,
                    date: date,
                    kind: kind,
                    category: selectedCategory
                )
                modelContext.insert(newTransaction)
            }
        }

        try? modelContext.save()
        dismiss()
    }

    private func deleteTransaction() {
        if let transaction {
            modelContext.delete(transaction)
            try? modelContext.save()
        }
        dismiss()
    }
}

private struct CategoryChip: View {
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

private struct FriendChip: View {
    let friend: Friend
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color(hex: friend.colorHex).opacity(isSelected ? 1 : 0.2))
                    .frame(width: 44, height: 44)
                Text(String(friend.name.prefix(1)))
                    .font(.headline)
                    .foregroundStyle(isSelected ? .white : Color(hex: friend.colorHex))
            }
            Text(friend.name)
                .font(.caption2)
                .lineLimit(1)
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
        }
        .frame(width: 76)
    }
}

#Preview {
    AddEditTransactionView(transaction: nil)
        .modelContainer(for: [Transaction.self, TransactionCategory.self, Friend.self, SplitShare.self], inMemory: true)
}
