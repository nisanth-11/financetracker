import Foundation
import SwiftData

enum TransactionKind: String, Codable, CaseIterable, Identifiable {
    case expense
    case income

    var id: String { rawValue }

    var label: String {
        switch self {
        case .expense: return "Expense"
        case .income: return "Income"
        }
    }
}

@Model
final class TransactionCategory {
    var name: String
    var symbolName: String
    var colorHex: String
    var kind: TransactionKind
    var isDefault: Bool
    var sortOrder: Int

    init(
        name: String,
        symbolName: String,
        colorHex: String,
        kind: TransactionKind,
        isDefault: Bool = false,
        sortOrder: Int = 0
    ) {
        self.name = name
        self.symbolName = symbolName
        self.colorHex = colorHex
        self.kind = kind
        self.isDefault = isDefault
        self.sortOrder = sortOrder
    }
}

extension TransactionCategory {
    static let defaultExpenseCategories: [(String, String, String)] = [
        ("Groceries", "cart.fill", "#34C759"),
        ("Dining", "fork.knife", "#FF9500"),
        ("Transport", "car.fill", "#007AFF"),
        ("Shopping", "bag.fill", "#AF52DE"),
        ("Bills & Utilities", "bolt.fill", "#FFCC00"),
        ("Rent", "house.fill", "#5856D6"),
        ("Health", "cross.case.fill", "#FF2D55"),
        ("Entertainment", "gamecontroller.fill", "#FF3B30"),
        ("Travel", "airplane", "#00C7BE"),
        ("Other", "ellipsis.circle.fill", "#8E8E93")
    ]

    static let defaultIncomeCategories: [(String, String, String)] = [
        ("Salary", "banknote.fill", "#34C759"),
        ("Freelance", "laptopcomputer", "#007AFF"),
        ("Gift", "gift.fill", "#FF2D55"),
        ("Investment", "chart.line.uptrend.xyaxis", "#5856D6"),
        ("Other", "ellipsis.circle.fill", "#8E8E93")
    ]

    static func seedDefaults(into context: ModelContext) {
        let descriptor = FetchDescriptor<TransactionCategory>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        for (index, item) in defaultExpenseCategories.enumerated() {
            context.insert(TransactionCategory(
                name: item.0, symbolName: item.1, colorHex: item.2,
                kind: .expense, isDefault: true, sortOrder: index
            ))
        }
        for (index, item) in defaultIncomeCategories.enumerated() {
            context.insert(TransactionCategory(
                name: item.0, symbolName: item.1, colorHex: item.2,
                kind: .income, isDefault: true, sortOrder: index
            ))
        }
    }

    static func ensureSettlementCategory(in context: ModelContext) {
        let descriptor = FetchDescriptor<TransactionCategory>()
        guard let categories = try? context.fetch(descriptor) else { return }
        guard !categories.contains(where: { $0.name == "Settlement" && $0.kind == .income }) else { return }

        let maxOrder = categories.filter { $0.kind == .income }.map(\.sortOrder).max() ?? 0
        context.insert(TransactionCategory(
            name: "Settlement",
            symbolName: "arrow.counterclockwise.circle.fill",
            colorHex: "#34C759",
            kind: .income,
            isDefault: true,
            sortOrder: maxOrder + 1
        ))
    }
}
