import SwiftUI
import SwiftData

struct SubscriptionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Subscription.nextBillingDate) private var subscriptions: [Subscription]

    @State private var showingAdd = false
    @State private var editingSubscription: Subscription?

    private var activeSubscriptions: [Subscription] { subscriptions.filter { $0.isActive } }

    private var monthlyTotal: Double {
        activeSubscriptions.reduce(0) { $0 + $1.amount * $1.cycle.monthlyEquivalent }
    }

    var body: some View {
        Group {
            if subscriptions.isEmpty {
                ContentUnavailableView(
                    "No Subscriptions",
                    systemImage: "repeat.circle",
                    description: Text("Add recurring subscriptions to track their cost automatically.")
                )
            } else {
                List {
                    Section {
                        VStack(spacing: 4) {
                            Text(monthlyTotal.asCurrency)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                            Text("Estimated Monthly Cost")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }

                    Section("Subscriptions") {
                        ForEach(subscriptions) { subscription in
                            Button {
                                editingSubscription = subscription
                            } label: {
                                subscriptionRow(subscription)
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
        }
        .navigationTitle("Subscriptions")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            AddEditSubscriptionView(subscription: nil)
        }
        .sheet(item: $editingSubscription) { subscription in
            AddEditSubscriptionView(subscription: subscription)
        }
    }

    private func subscriptionRow(_ subscription: Subscription) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: subscription.colorHex).opacity(0.2))
                    .frame(width: 36, height: 36)
                Image(systemName: subscription.symbolName)
                    .foregroundStyle(Color(hex: subscription.colorHex))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(subscription.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(subscription.isActive ? Color.primary : Color.secondary)
                Text("Renews \(subscription.nextBillingDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(subscription.amount.asCurrency)
                    .font(.subheadline.monospacedDigit().weight(.semibold))
                Text(subscription.cycle.label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(subscriptions[index])
        }
        try? modelContext.save()
    }
}

#Preview {
    NavigationStack {
        SubscriptionsView()
    }
    .modelContainer(for: [Subscription.self, TransactionCategory.self, Transaction.self], inMemory: true)
}
