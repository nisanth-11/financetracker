import SwiftUI

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: transaction.category?.colorHex ?? "#8E8E93").opacity(0.2))
                    .frame(width: 36, height: 36)
                Image(systemName: transaction.category?.symbolName ?? "questionmark.circle")
                    .foregroundStyle(Color(hex: transaction.category?.colorHex ?? "#8E8E93"))
                    .font(.system(size: 15))
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(transaction.category?.name ?? "Uncategorized")
                        .font(.subheadline.weight(.medium))
                    if transaction.isSplit {
                        Image(systemName: "person.2.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                if !transaction.note.isEmpty {
                    Text(transaction.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(transaction.signedAmount.asCurrency)
                    .font(.subheadline.monospacedDigit().weight(.semibold))
                    .foregroundStyle(transaction.kind == .expense ? Color.primary : Color.green)
                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
    }
}
