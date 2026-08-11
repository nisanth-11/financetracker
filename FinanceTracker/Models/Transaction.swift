import Foundation
import SwiftData

@Model
final class Transaction {
    var amount: Double
    var note: String
    var date: Date
    var kind: TransactionKind
    var category: TransactionCategory?
    var isSplit: Bool = false
    var splitTotalAmount: Double?
    var splitIncludesMe: Bool = true

    @Relationship(deleteRule: .cascade, inverse: \SplitShare.transaction)
    var splitShares: [SplitShare] = []

    init(
        amount: Double,
        note: String = "",
        date: Date = .now,
        kind: TransactionKind,
        category: TransactionCategory?
    ) {
        self.amount = amount
        self.note = note
        self.date = date
        self.kind = kind
        self.category = category
    }

    var signedAmount: Double {
        kind == .expense ? -amount : amount
    }
}
