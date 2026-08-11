import Foundation
import SwiftData

enum SubscriptionBilling {
    static func postDueCharges(context: ModelContext) {
        let descriptor = FetchDescriptor<Subscription>(predicate: #Predicate { $0.isActive })
        guard let subscriptions = try? context.fetch(descriptor) else { return }

        let now = Date()
        for subscription in subscriptions {
            var iterations = 0
            while subscription.nextBillingDate <= now, iterations < 24 {
                let transaction = Transaction(
                    amount: subscription.amount,
                    note: subscription.name,
                    date: subscription.nextBillingDate,
                    kind: .expense,
                    category: subscription.category
                )
                context.insert(transaction)
                subscription.nextBillingDate = subscription.cycle.advance(from: subscription.nextBillingDate)
                iterations += 1
            }
        }
        try? context.save()
    }
}
