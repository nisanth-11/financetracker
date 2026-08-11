import Foundation

enum UPILink {
    static func paymentRequestURL(amount: Double, note: String) -> URL? {
        let vpa = AppSettings.upiVPA.trimmingCharacters(in: .whitespaces)
        guard !vpa.isEmpty else { return nil }

        var components = URLComponents()
        components.scheme = "upi"
        components.host = "pay"
        components.queryItems = [
            URLQueryItem(name: "pa", value: vpa),
            URLQueryItem(name: "pn", value: "FinanceTracker"),
            URLQueryItem(name: "am", value: String(format: "%.2f", amount)),
            URLQueryItem(name: "cu", value: "INR"),
            URLQueryItem(name: "tn", value: note)
        ]
        return components.url
    }
}
