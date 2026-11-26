import Foundation

struct HistoryEntry: Identifiable, Codable, Hashable, Sendable {
    let id: Int64
    let timestampText: String
    let rmbFormatted: String
    let remark: String
}

enum CalcState: Equatable, Sendable {
    case incomplete
    case error(String)
    case valid(rmbFormatted: String, remark: String, breakdownText: String?)

    var isValid: Bool {
        if case .valid = self { return true }
        return false
    }
}

enum AppInfo {
    static var versionName: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0"
    }
}
