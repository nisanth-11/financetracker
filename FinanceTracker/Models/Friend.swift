import Foundation
import SwiftData

@Model
final class Friend {
    var name: String
    var colorHex: String

    init(name: String, colorHex: String = "#007AFF") {
        self.name = name
        self.colorHex = colorHex
    }
}
