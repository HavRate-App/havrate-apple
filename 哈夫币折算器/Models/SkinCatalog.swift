import Foundation

struct SkinCatalogItem: Identifiable, Hashable, Sendable {
    let name: String
    let subtitle: String
    let group: String?

    var id: String { name }

    init(_ name: String, _ subtitle: String, group: String? = nil) {
        self.name = name
        self.subtitle = subtitle
        self.group = group
    }
}

enum SkinCategory: String, Hashable, Identifiable, Sendable {
    case red
    case specialGold
    case gold
    case knife

    var id: String { rawValue }

    var selectTitle: String {
        switch self {
        case .red: "选择红皮"
        case .specialGold: "选择特殊金皮"
        case .gold: "选择金皮"
        case .knife: "选择刀皮"
        }
    }

    var label: String {
        switch self {
        case .red: "红皮"
        case .specialGold: "特殊金皮"
        case .gold: "金皮"
        case .knife: "刀皮"
        }
    }

    var emptyEntryTitle: String {
        switch self {
        case .red: "选择拥有的红皮"
        case .specialGold: "选择拥有的特殊金皮"
        case .gold: "选择拥有的金皮"
        case .knife: "选择拥有的刀皮"
        }
    }

    var catalog: [SkinCatalogItem] {
        switch self {
        case .red: SkinCatalog.redSkins
        case .specialGold: SkinCatalog.specialGoldSkins
        case .gold: SkinCatalog.goldSkins
        case .knife: SkinCatalog.knifeSkins
        }
    }
}

enum SkinCatalog {
    static let redSkins: [SkinCatalogItem] = [
        SkinCatalogItem("蚀金玫瑰", "红狼"),
        SkinCatalogItem("水墨云图", "骇爪"),
        SkinCatalogItem("维什戴尔", "骇爪 · 明日方舟联动"),
        SkinCatalogItem("凌霄戍卫", "威龙"),
        SkinCatalogItem("黑·天际线", "露娜 · 明日方舟联动"),
        SkinCatalogItem("午夜邮差", "蛊 · 明日方舟联动"),
        SkinCatalogItem("安魂", "牧羊人"),
        SkinCatalogItem("狂怒", "乌鲁鲁"),
        SkinCatalogItem("雷霆之息", "银翼")
    ]

    static let specialGoldSkins: [SkinCatalogItem] = [
        SkinCatalogItem("飞虎", "威龙"),
        SkinCatalogItem("铁面判官", "威龙"),
        SkinCatalogItem("蛟龙突击队", "威龙"),
        SkinCatalogItem("电锯惊魂", "红狼 · 联动"),
        SkinCatalogItem("送葬人·无题密令", "蜂医 · S5通行证/明日方舟联动")
    ]

    static let goldSkins: [SkinCatalogItem] = [
        SkinCatalogItem("壮志凌云", "威龙 · S3通行证"),
        SkinCatalogItem("街头之王", "牧羊人 · S2通行证"),
        SkinCatalogItem("守夜人", "无名 · 彩六联动"),
        SkinCatalogItem("裸蛇", "无名 · 潜龙谍影联动"),
        SkinCatalogItem("医生", "蜂医 · 彩六联动"),
        SkinCatalogItem("不破誓约", "深蓝 · S6通行证"),
        SkinCatalogItem("盾峰", "深蓝 · 彩六联动"),
        SkinCatalogItem("金牌射手", "露娜 · S7通行证"),
        SkinCatalogItem("荒原猎手", "乌鲁鲁 · S8通行证"),
        SkinCatalogItem("未结卷宗", "银翼 · S9通行证"),
        SkinCatalogItem("西部往事", "疾风 · S10通行证"),
        SkinCatalogItem("骇客少女", "骇爪 · S11通行证"),
        SkinCatalogItem("沙漠孤星", "比特 · S12通行证"),
        SkinCatalogItem("不羁人生", "蛊")
    ]

    static let knifeSkins: [SkinCatalogItem] = [
        SkinCatalogItem("赤枭", "S1"),
        SkinCatalogItem("怜悯", "S2"),
        SkinCatalogItem("影锋", "S3"),
        SkinCatalogItem("黑海", "S4"),
        SkinCatalogItem("北极星", "S5"),
        SkinCatalogItem("电锯", "S6 · 电锯惊魂联动"),
        SkinCatalogItem("信条", "S7"),
        SkinCatalogItem("暗星", "S8"),
        SkinCatalogItem("坠星者", "S9"),
        SkinCatalogItem("挽歌", "S10"),
        SkinCatalogItem("重塑", "S11"),
        SkinCatalogItem("黑伤", "S12 · 影之刃零联动")
    ]

    static func toggleSelection(
        current: [String],
        skinName: String,
        catalog: [SkinCatalogItem]
    ) -> [String] {
        var selected = Set(current)
        if selected.contains(skinName) {
            selected.remove(skinName)
        } else {
            selected.insert(skinName)
        }
        return catalog.map(\.name).filter { selected.contains($0) }
    }
}
