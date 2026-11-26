import Foundation
import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable, Sendable {
    case pure
    case advanced
    case history
    case settings

    var id: String { rawValue }
}

#if os(macOS)
enum MacSidebarDestination: String, CaseIterable, Identifiable, Hashable, Sendable {
    case pure
    case advanced
    case history
    case lab
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pure: "纯币折算"
        case .advanced: "进阶折算"
        case .history: "折算历史"
        case .lab: "实验室"
        case .settings: "设置"
        }
    }

    var systemImage: String {
        switch self {
        case .pure: "yensign.circle"
        case .advanced: "arrow.left.arrow.right"
        case .history: "clock.arrow.circlepath"
        case .lab: "flask"
        case .settings: "gearshape"
        }
    }
}
#endif

enum ThemeMode: String, CaseIterable, Identifiable, Hashable, Sendable {
    case system = "SYSTEM"
    case light = "LIGHT"
    case dark = "DARK"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色"
        case .dark: "深色"
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum StartPageOption: String, CaseIterable, Identifiable, Hashable, Sendable {
    case pure = "PURE"
    case advanced = "ADVANCED"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .pure: "纯币折算"
        case .advanced: "进阶折算"
        }
    }

    var appTab: AppTab {
        switch self {
        case .pure: .pure
        case .advanced: .advanced
        }
    }
}

enum AmountPrecision: String, CaseIterable, Identifiable, Hashable, Sendable {
    case twoDecimals = "TWO_DECIMALS"
    case oneDecimal = "ONE_DECIMAL"
    case integer = "INTEGER"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .twoDecimals: "2位小数"
        case .oneDecimal: "1位小数"
        case .integer: "取整"
        }
    }

    var scale: Int {
        switch self {
        case .twoDecimals: 2
        case .oneDecimal: 1
        case .integer: 0
        }
    }
}

enum AmountRounding: String, CaseIterable, Identifiable, Hashable, Sendable {
    case halfUp = "HALF_UP"
    case floor = "FLOOR"
    case ceiling = "CEILING"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .halfUp: "四舍五入"
        case .floor: "向下取整"
        case .ceiling: "向上取整"
        }
    }

    var nsRoundingMode: NSDecimalNumber.RoundingMode {
        switch self {
        case .halfUp: .plain
        case .floor: .down
        case .ceiling: .up
        }
    }
}

enum RemarkSeparator: String, CaseIterable, Identifiable, Hashable, Sendable {
    case pipe = "PIPE"
    case slash = "SLASH"
    case space = "SPACE"
    case newline = "NEWLINE"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .pipe: "竖线 |"
        case .slash: "斜杠 /"
        case .space: "空格"
        case .newline: "换行"
        }
    }

    var separator: String {
        switch self {
        case .pipe: " | "
        case .slash: " / "
        case .space: " "
        case .newline: "\n"
        }
    }
}

enum CoinUnit: String, CaseIterable, Identifiable, Hashable, Sendable {
    case none = "NONE"
    case k = "K"
    case m = "M"
    case b = "B"

    var id: String { rawValue }

    var buttonLabel: String {
        switch self {
        case .none: "无"
        case .k: "K(千)"
        case .m: "M(百万)"
        case .b: "B(十亿)"
        }
    }

    var suffix: String {
        switch self {
        case .none: ""
        case .k: "K"
        case .m: "M"
        case .b: "B"
        }
    }

    var placeholder: String {
        switch self {
        case .none: "例如 530000"
        case .k: "例如 530"
        case .m: "例如 53"
        case .b: "例如 1.2"
        }
    }

    var toWanMultiplier: Decimal {
        switch self {
        case .none: Decimal(sign: .plus, exponent: -4, significand: 1) // 0.0001
        case .k: Decimal(sign: .plus, exponent: -1, significand: 1)    // 0.1
        case .m: Decimal(100)
        case .b: Decimal(100_000)
        }
    }
}
