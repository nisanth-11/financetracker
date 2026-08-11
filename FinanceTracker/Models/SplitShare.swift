import Foundation
import SwiftData

@Model
final class SplitShare {
    var friend: Friend?
    var amount: Double
    var isSettled: Bool
    var transaction: Transaction?
    var settlementTransaction: Transaction?

    init(friend: Friend?, amount: Double, isSettled: Bool = false, transaction: Transaction? = nil) {
        self.friend = friend
        self.amount = amount
        self.isSettled = isSettled
        self.transaction = transaction
    }
}
