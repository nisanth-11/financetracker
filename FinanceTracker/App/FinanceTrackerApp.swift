import SwiftUI
import SwiftData

@main
struct FinanceTrackerApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(
                for: Transaction.self, TransactionCategory.self, Friend.self, SplitShare.self, Subscription.self
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }

        let context = modelContainer.mainContext
        TransactionCategory.seedDefaults(into: context)
        TransactionCategory.ensureSettlementCategory(in: context)
        try? context.save()
        SubscriptionBilling.postDueCharges(context: context)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(modelContainer)
    }
}
