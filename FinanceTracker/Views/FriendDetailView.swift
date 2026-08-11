import SwiftUI
import SwiftData

struct FriendDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let friend: Friend

    @Query private var allShares: [SplitShare]
    @Query(sort: \TransactionCategory.sortOrder) private var allCategories: [TransactionCategory]

    private var shares: [SplitShare] {
        allShares
            .filter { $0.friend?.persistentModelID == friend.persistentModelID }
            .sorted { ($0.transaction?.date ?? .distantPast) > ($1.transaction?.date ?? .distantPast) }
    }

    private var totalOwed: Double {
        shares.filter { !$0.isSettled }.reduce(0) { $0 + $1.amount }
    }

    private var requestURL: URL? {
        guard totalOwed > 0 else { return nil }
        return UPILink.paymentRequestURL(amount: totalOwed, note: "Split expenses with \(friend.name)")
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 4) {
                    Text(totalOwed.asCurrency)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text(totalOwed > 0 ? "Owed to you" : "All settled up")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

                if let requestURL {
                    ShareLink(item: requestURL) {
                        Label("Request Payment via UPI", systemImage: "indianrupeesign.circle.fill")
                    }
                } else if totalOwed > 0 {
                    Text("Add your UPI ID in Categories to generate a payment request link.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Split History") {
                ForEach(shares) { share in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title(for: share))
                                .font(.subheadline)
                            if let date = share.transaction?.date {
                                Text(date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Text(share.amount.asCurrency)
                            .font(.subheadline.monospacedDigit())
                        Button {
                            toggleSettled(share)
                        } label: {
                            Image(systemName: share.isSettled ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(share.isSettled ? .green : .secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .navigationTitle(friend.name)
    }

    private func title(for share: SplitShare) -> String {
        guard let transaction = share.transaction else { return "Expense" }
        return transaction.note.isEmpty ? (transaction.category?.name ?? "Expense") : transaction.note
    }

    private func toggleSettled(_ share: SplitShare) {
        if share.isSettled {
            if let settlementTransaction = share.settlementTransaction {
                modelContext.delete(settlementTransaction)
            }
            share.settlementTransaction = nil
            share.isSettled = false
        } else {
            let settlementCategory = allCategories.first { $0.name == "Settlement" && $0.kind == .income }
                ?? allCategories.first { $0.kind == .income }
            let incomeTransaction = Transaction(
                amount: share.amount,
                note: "\(friend.name) paid you back",
                date: .now,
                kind: .income,
                category: settlementCategory
            )
            modelContext.insert(incomeTransaction)
            share.settlementTransaction = incomeTransaction
            share.isSettled = true
        }
        try? modelContext.save()
    }
}
