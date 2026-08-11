import Foundation
import SwiftData

enum BillingCycle: String, Codable, CaseIterable, Identifiable {
    case weekly
    case monthly
    case yearly

    var id: String { rawValue }

    var label: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        }
    }

    var monthlyEquivalent: Double {
        switch self {
        case .weekly: return 52.0 / 12.0
        case .monthly: return 1
        case .yearly: return 1.0 / 12.0
        }
    }

    func advance(from date: Date) -> Date {
        let calendar = Calendar.current
        switch self {
        case .weekly: return calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
        case .monthly: return calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .yearly: return calendar.date(byAdding: .year, value: 1, to: date) ?? date
        }
    }
}

@Model
final class Subscription {
    var name: String
    var amount: Double
    var cycle: BillingCycle
    var nextBillingDate: Date
    var category: TransactionCategory?
    var symbolName: String
    var colorHex: String
    var isActive: Bool

    init(
        name: String,
        amount: Double,
        cycle: BillingCycle,
        nextBillingDate: Date,
        category: TransactionCategory?,
        symbolName: String = "repeat.circle.fill",
        colorHex: String = "#5856D6",
        isActive: Bool = true
    ) {
        self.name = name
        self.amount = amount
        self.cycle = cycle
        self.nextBillingDate = nextBillingDate
        self.category = category
        self.symbolName = symbolName
        self.colorHex = colorHex
        self.isActive = isActive
    }
}
