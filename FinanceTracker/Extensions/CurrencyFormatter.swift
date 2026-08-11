import Foundation

enum AppSettings {
    static let currencyCodeKey = "currencyCode"

    static var currencyCode: String {
        get {
            UserDefaults.standard.string(forKey: currencyCodeKey) ?? Locale.current.currency?.identifier ?? "USD"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: currencyCodeKey)
        }
    }

    static let availableCurrencyCodes: [String] = [
        "USD", "EUR", "GBP", "INR", "JPY", "CAD", "AUD", "CNY", "CHF", "SGD"
    ]

    static let upiVPAKey = "upiVPA"

    static var upiVPA: String {
        get { UserDefaults.standard.string(forKey: upiVPAKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: upiVPAKey) }
    }
}

extension Double {
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = AppSettings.currencyCode
        return formatter.string(from: NSNumber(value: self)) ?? String(format: "%.2f", self)
    }
}
