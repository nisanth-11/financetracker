import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var allTransactions: [Transaction]

    @State private var referenceDate: Date = .now
    @State private var showingAddTransaction = false

    private var calendar: Calendar { .current }

    private var monthTransactions: [Transaction] {
        allTransactions.filter { calendar.isDate($0.date, equalTo: referenceDate, toGranularity: .month) }
    }

    private var totalIncome: Double {
        monthTransactions.filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
    }

    private var totalExpense: Double {
        monthTransactions.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
    }

    private var net: Double { totalIncome - totalExpense }

    private struct CategorySlice: Identifiable {
        let id = UUID()
        let name: String
        let colorHex: String
        let total: Double
    }

    private var expenseByCategory: [CategorySlice] {
        let expenses = monthTransactions.filter { $0.kind == .expense }
        let grouped = Dictionary(grouping: expenses) { $0.category?.name ?? "Other" }
        return grouped.map { key, value in
            CategorySlice(
                name: key,
                colorHex: value.first?.category?.colorHex ?? "#8E8E93",
                total: value.reduce(0) { $0 + $1.amount }
            )
        }
        .sorted { $0.total > $1.total }
    }

    private var recentTransactions: [Transaction] {
        Array(monthTransactions.prefix(5))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                monthPicker

                summaryCard

                if !expenseByCategory.isEmpty {
                    breakdownCard
                } else {
                    ContentUnavailableView(
                        "No Expenses Yet",
                        systemImage: "chart.pie",
                        description: Text("Add a transaction to see your spending breakdown for this month.")
                    )
                    .frame(height: 200)
                }

                if !recentTransactions.isEmpty {
                    recentCard
                }
            }
            .padding()
        }
        .navigationTitle("Dashboard")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddTransaction = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
        }
        .sheet(isPresented: $showingAddTransaction) {
            AddEditTransactionView(transaction: nil)
        }
    }

    private var monthPicker: some View {
        HStack {
            Button {
                referenceDate = calendar.date(byAdding: .month, value: -1, to: referenceDate) ?? referenceDate
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer()

            Text(referenceDate.formatted(.dateTime.month(.wide).year()))
                .font(.headline)

            Spacer()

            Button {
                referenceDate = calendar.date(byAdding: .month, value: 1, to: referenceDate) ?? referenceDate
            } label: {
                Image(systemName: "chevron.right")
            }
        }
        .padding(.horizontal, 4)
    }

    private var summaryCard: some View {
        VStack(spacing: 16) {
            Text(net.asCurrency)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(net >= 0 ? Color.primary : Color.red)

            Text("Net This Month")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 24) {
                statColumn(title: "Income", value: totalIncome, color: .green, icon: "arrow.down.circle.fill")
                statColumn(title: "Expenses", value: totalExpense, color: .red, icon: "arrow.up.circle.fill")
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func statColumn(title: String, value: Double, color: Color, icon: String) -> some View {
        VStack(spacing: 4) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(color)
            Text(value.asCurrency)
                .font(.headline)
        }
        .frame(maxWidth: .infinity)
    }

    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Spending by Category")
                .font(.headline)

            Chart(expenseByCategory) { slice in
                SectorMark(
                    angle: .value("Amount", slice.total),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .foregroundStyle(Color(hex: slice.colorHex))
                .cornerRadius(4)
            }
            .frame(height: 200)

            VStack(spacing: 8) {
                ForEach(expenseByCategory) { slice in
                    HStack {
                        Circle()
                            .fill(Color(hex: slice.colorHex))
                            .frame(width: 10, height: 10)
                        Text(slice.name)
                            .font(.subheadline)
                        Spacer()
                        Text(slice.total.asCurrency)
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var recentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Transactions")
                .font(.headline)

            ForEach(recentTransactions) { transaction in
                TransactionRow(transaction: transaction)
                if transaction.id != recentTransactions.last?.id {
                    Divider()
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    NavigationStack {
        DashboardView()
    }
    .modelContainer(for: [Transaction.self, TransactionCategory.self], inMemory: true)
}
