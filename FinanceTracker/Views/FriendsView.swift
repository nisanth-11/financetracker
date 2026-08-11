import SwiftUI
import SwiftData

struct FriendsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Friend.name) private var friends: [Friend]
    @Query private var allShares: [SplitShare]

    @State private var showingAddFriend = false

    private func balance(for friend: Friend) -> Double {
        allShares
            .filter { $0.friend?.persistentModelID == friend.persistentModelID && !$0.isSettled }
            .reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        Group {
            if friends.isEmpty {
                ContentUnavailableView(
                    "No Friends Yet",
                    systemImage: "person.2",
                    description: Text("Add friends to split expenses and track who owes what.")
                )
            } else {
                List {
                    ForEach(friends) { friend in
                        NavigationLink {
                            FriendDetailView(friend: friend)
                        } label: {
                            HStack {
                                Circle()
                                    .fill(Color(hex: friend.colorHex))
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Text(String(friend.name.prefix(1)))
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                    )
                                Text(friend.name)
                                Spacer()
                                let owed = balance(for: friend)
                                if owed > 0 {
                                    Text("Owes you \(owed.asCurrency)")
                                        .font(.subheadline)
                                        .foregroundStyle(.green)
                                } else {
                                    Text("Settled")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
        }
        .navigationTitle("Friends")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddFriend = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddFriend) {
            AddFriendView()
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(friends[index])
        }
        try? modelContext.save()
    }
}

#Preview {
    NavigationStack {
        FriendsView()
    }
    .modelContainer(for: [Friend.self, SplitShare.self, Transaction.self, TransactionCategory.self], inMemory: true)
}
