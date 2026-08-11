import SwiftUI
import SwiftData

struct TransactionsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]

    @State private var searchText = ""
    @State private var filterKind: TransactionKind?
    @State private var showingAddTransaction = false
    @State private var editingTransaction: Transaction?

    private var filteredTransactions: [Transaction] {
        transactions.filter { transaction in
            let matchesKind = filterKind == nil || transaction.kind == filterKind
            let matchesSearch = searchText.isEmpty
                || transaction.note.localizedCaseInsensitiveContains(searchText)
                || (transaction.category?.name.localizedCaseInsensitiveContains(searchText) ?? false)
            return matchesKind && matchesSearch
        }
    }

    private var groupedByDay: [(day: Date, items: [Transaction])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredTransactions) { transaction in
            calendar.startOfDay(for: transaction.date)
        }
        return grouped
            .map { (day: $0.key, items: $0.value) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        Group {
            if transactions.isEmpty {
                ContentUnavailableView(
                    "No Transactions",
                    systemImage: "tray",
                    description: Text("Tap the + button to add your first transaction.")
                )
            } else {
                List {
                    ForEach(groupedByDay, id: \.day) { group in
                        Section(header: Text(group.day.formatted(date: .abbreviated, time: .omitted))) {
                            ForEach(group.items) { transaction in
                                TransactionRow(transaction: transaction)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        editingTransaction = transaction
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            delete(transaction)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .searchable(text: $searchText, prompt: "Search notes or categories")
            }
        }
        .navigationTitle("Transactions")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Picker("Filter", selection: $filterKind) {
                        Text("All").tag(TransactionKind?.none)
                        Text("Income").tag(TransactionKind?.some(.income))
                        Text("Expense").tag(TransactionKind?.some(.expense))
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddTransaction = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTransaction) {
            AddEditTransactionView(transaction: nil)
        }
        .sheet(item: $editingTransaction) { transaction in
            AddEditTransactionView(transaction: transaction)
        }
    }

    private func delete(_ transaction: Transaction) {
        modelContext.delete(transaction)
        try? modelContext.save()
    }
}

#Preview {
    NavigationStack {
        TransactionsListView()
    }
    .modelContainer(for: [Transaction.self, TransactionCategory.self], inMemory: true)
}
