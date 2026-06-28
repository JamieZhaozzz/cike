import Foundation
import SwiftUI

struct Moment: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var imageNames: [String]
    var createdAt: Date
}

struct Profile: Codable, Equatable {
    var name: String = "Lexie"
    var avatarName: String?
}

enum AppTab {
    case home
    case profile
}

extension Date {
    var homeLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "MM月dd日 EEEE"
        return formatter.string(from: self)
    }

    var postLabel: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: self)
    }
}

extension Color {
    static let cikePink = Color(red: 1.0, green: 0.25, blue: 0.52)
    static let cikeInk = Color(red: 0.09, green: 0.09, blue: 0.11)
    static let cikeMuted = Color(red: 0.62, green: 0.63, blue: 0.68)
    static let cikePage = Color(red: 0.965, green: 0.965, blue: 0.975)
}
