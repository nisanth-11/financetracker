import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Label("Dashboard", systemImage: "chart.pie.fill")
            }

            NavigationStack {
                TransactionsListView()
            }
            .tabItem {
                Label("Transactions", systemImage: "list.bullet")
            }

            NavigationStack {
                SubscriptionsView()
            }
            .tabItem {
                Label("Subscriptions", systemImage: "repeat.circle.fill")
            }

            NavigationStack {
                FriendsView()
            }
            .tabItem {
                Label("Friends", systemImage: "person.2.fill")
            }

            NavigationStack {
                CategoriesView()
            }
            .tabItem {
                Label("Categories", systemImage: "square.grid.2x2.fill")
            }
        }
    }
}

#Preview {
    RootTabView()
        .modelContainer(
            for: [Transaction.self, TransactionCategory.self, Friend.self, SplitShare.self, Subscription.self],
            inMemory: true
        )
}
