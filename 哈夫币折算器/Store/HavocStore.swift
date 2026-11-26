import Foundation
import Observation

@Observable
final class HavocStore {
    static let defaultHistoryLimit = 50
    static let defaultABigAmmoUnitPrice = "0.5"
    static let defaultTier6ArmorUnitPrice = "2"
    static let historyLimitOptions = [20, 50, 100]

    private enum Keys {
        static let autoDetectUnit = "auto_detect_coin_unit"
        static let showSpecialGoldSkin = "show_special_gold_skin"
        static let showGoldSkin = "show_gold_skin"
        static let historyJson = "calc_history_json"
        static let startPage = "default_start_page"
        static let defaultRate = "default_rate"
        static let defaultCoinUnit = "default_coin_unit"
        static let amountPrecision = "amount_precision"
        static let amountRounding = "amount_rounding"
        static let remarkSeparator = "remark_separator"
        static let themeMode = "theme_mode"
        static let defaultShowSkinsLayer = "default_show_skins_layer"
        static let defaultShowSafeBoxLayer = "default_show_safebox_layer"
        static let defaultShowBaseLayer = "default_show_base_layer"
        static let defaultShowSpecialItemsLayer = "default_show_special_items_layer"
        static let defaultABigAmmoPrice = "default_a_big_ammo_price"
        static let defaultTier6ArmorPrice = "default_tier6_armor_price"
        static let defaultRedAmmoPrice = "default_red_ammo_price"
        static let includeSpecialItemPriceInRemark = "include_special_item_price_in_remark"
        static let autoSaveHistory = "auto_save_history"
        static let historyLimit = "history_limit"
    }

    private let defaults: UserDefaults

    // MARK: - Navigation
    var selectedTab: AppTab
    #if os(macOS)
    var macDestination: MacSidebarDestination
    #endif

    // MARK: - Settings (Persisted)
    private(set) var themeMode: ThemeMode
    private(set) var startPage: StartPageOption
    private(set) var defaultRateText: String
    private(set) var defaultCoinUnit: CoinUnit
    private(set) var amountPrecision: AmountPrecision
    private(set) var amountRounding: AmountRounding
    private(set) var remarkSeparator: RemarkSeparator
    private(set) var defaultShowSkinsLayer: Bool
    private(set) var defaultShowSafeBoxLayer: Bool
    private(set) var defaultShowBaseLayer: Bool
    private(set) var defaultShowSpecialItemsLayer: Bool
    private(set) var defaultABigAmmoPriceText: String
    private(set) var defaultTier6ArmorPriceText: String
    private(set) var defaultRedAmmoPriceText: String
    private(set) var includeSpecialItemPriceInRemark: Bool
    private(set) var autoSaveHistory: Bool
    private(set) var historyLimit: Int

    // MARK: - Lab (Persisted, not reset by default settings reset)
    private(set) var autoDetectCoinUnit: Bool
    private(set) var showSpecialGoldSkin: Bool
    private(set) var showGoldSkin: Bool

    // MARK: - History (Persisted)
    private(set) var historyEntries: [HistoryEntry]

    // MARK: - Pure Convert State
    var pureCoinText: String = ""
    var pureCoinUnit: CoinUnit
    private var isPureUnitManuallySelected: Bool = true
    private(set) var pureUnitFlashTrigger: Int = 0
    var pureRateText: String

    // MARK: - Advanced Convert State
    var coinText: String = ""
    var coinUnit: CoinUnit
    private var isUnitManuallySelected: Bool = true
    private(set) var unitFlashTrigger: Int = 0
    var rateText: String

    var hasRedSkin: Bool = false
    var selectedRedSkins: [String] = []
    var hasSpecialGoldSkin: Bool = false
    var selectedSpecialGoldSkins: [String] = []
    var hasGoldSkin: Bool = false
    var selectedGoldSkins: [String] = []
    var hasKnifeSkin: Bool = false
    var selectedKnifeSkins: [String] = []

    var safeSlots: Int = 6
    var hasNineSlotTrialCard: Bool = false
    var nineSlotTrialCardCountText: String = ""

    var staminaLevel: Int = 5
    var weightLevel: Int = 5
    var divingCenterLevel: Int? = nil
    var decontaminationLevel: Int? = nil

    var hasABigAmmo: Bool = false
    var aBigAmmoCountText: String = ""
    var aBigAmmoUnitPriceText: String

    var hasTier6Armor: Bool = false
    var tier6ArmorCountText: String = ""
    var tier6ArmorUnitPriceText: String

    var hasRedAmmo: Bool = false
    var redAmmoCountText: String = ""
    var redAmmoUnitPriceText: String

    var showSkinsLayer: Bool
    var showSafeBoxLayer: Bool
    var showBaseLayer: Bool
    var showSpecialItemsLayer: Bool

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let loadedThemeMode = Self.loadEnum(defaults, key: Keys.themeMode, fallback: ThemeMode.system)
        let loadedStartPage = Self.loadEnum(defaults, key: Keys.startPage, fallback: StartPageOption.pure)
        let loadedDefaultRate = defaults.string(forKey: Keys.defaultRate) ?? ""
        let loadedDefaultCoinUnit = Self.loadEnum(defaults, key: Keys.defaultCoinUnit, fallback: CoinUnit.m)
        let loadedPrecision = Self.loadEnum(defaults, key: Keys.amountPrecision, fallback: AmountPrecision.twoDecimals)
        let loadedRounding = Self.loadEnum(defaults, key: Keys.amountRounding, fallback: AmountRounding.halfUp)
        let loadedSeparator = Self.loadEnum(defaults, key: Keys.remarkSeparator, fallback: RemarkSeparator.pipe)
        let loadedShowSkins = Self.loadBool(defaults, key: Keys.defaultShowSkinsLayer, fallback: true)
        let loadedShowSafeBox = Self.loadBool(defaults, key: Keys.defaultShowSafeBoxLayer, fallback: true)
        let loadedShowBase = Self.loadBool(defaults, key: Keys.defaultShowBaseLayer, fallback: true)
        let loadedShowSpecial = Self.loadBool(defaults, key: Keys.defaultShowSpecialItemsLayer, fallback: true)
        let loadedABigAmmoPrice = defaults.string(forKey: Keys.defaultABigAmmoPrice) ?? Self.defaultABigAmmoUnitPrice
        let loadedTier6Price = defaults.string(forKey: Keys.defaultTier6ArmorPrice) ?? Self.defaultTier6ArmorUnitPrice
        let loadedRedAmmoPrice = defaults.string(forKey: Keys.defaultRedAmmoPrice) ?? ""
        let loadedIncludePrice = Self.loadBool(defaults, key: Keys.includeSpecialItemPriceInRemark, fallback: true)
        let loadedAutoSave = Self.loadBool(defaults, key: Keys.autoSaveHistory, fallback: true)
        let savedLimit = defaults.object(forKey: Keys.historyLimit) as? Int
        let loadedHistoryLimit = (savedLimit.flatMap { Self.historyLimitOptions.contains($0) ? $0 : nil }) ?? Self.defaultHistoryLimit

        let loadedAutoDetect = Self.loadBool(defaults, key: Keys.autoDetectUnit, fallback: false)
        let loadedShowSpecialGold = Self.loadBool(defaults, key: Keys.showSpecialGoldSkin, fallback: false)
        let loadedShowGold = Self.loadBool(defaults, key: Keys.showGoldSkin, fallback: false)
        let loadedHistory = Array(Self.loadHistory(defaults).prefix(loadedHistoryLimit))

        self.themeMode = loadedThemeMode
        self.startPage = loadedStartPage
        self.selectedTab = loadedStartPage.appTab
        #if os(macOS)
        self.macDestination = loadedStartPage == .advanced ? .advanced : .pure
        #endif
        self.defaultRateText = loadedDefaultRate
        self.defaultCoinUnit = loadedDefaultCoinUnit
        self.amountPrecision = loadedPrecision
        self.amountRounding = loadedRounding
        self.remarkSeparator = loadedSeparator
        self.defaultShowSkinsLayer = loadedShowSkins
        self.defaultShowSafeBoxLayer = loadedShowSafeBox
        self.defaultShowBaseLayer = loadedShowBase
        self.defaultShowSpecialItemsLayer = loadedShowSpecial
        self.defaultABigAmmoPriceText = loadedABigAmmoPrice
        self.defaultTier6ArmorPriceText = loadedTier6Price
        self.defaultRedAmmoPriceText = loadedRedAmmoPrice
        self.includeSpecialItemPriceInRemark = loadedIncludePrice
        self.autoSaveHistory = loadedAutoSave
        self.historyLimit = loadedHistoryLimit

        self.autoDetectCoinUnit = loadedAutoDetect
        self.showSpecialGoldSkin = loadedShowSpecialGold
        self.showGoldSkin = loadedShowGold
        self.historyEntries = loadedHistory

        self.pureCoinUnit = loadedDefaultCoinUnit
        self.pureRateText = loadedDefaultRate
        self.coinUnit = loadedDefaultCoinUnit
        self.rateText = loadedDefaultRate

        self.aBigAmmoUnitPriceText = loadedABigAmmoPrice
        self.tier6ArmorUnitPriceText = loadedTier6Price
        self.redAmmoUnitPriceText = loadedRedAmmoPrice

        self.showSkinsLayer = loadedShowSkins
        self.showSafeBoxLayer = loadedShowSafeBox
        self.showBaseLayer = loadedShowBase
        self.showSpecialItemsLayer = loadedShowSpecial
    }

    // MARK: - Computed Calculations

    var attributesSummary: String {
        HavocCalculator.formatAttributesSummary(
            hasRedSkin: hasRedSkin,
            selectedRedSkins: selectedRedSkins,
            showSpecialGoldSkin: showSpecialGoldSkin,
            hasSpecialGoldSkin: hasSpecialGoldSkin,
            selectedSpecialGoldSkins: selectedSpecialGoldSkins,
            showGoldSkin: showGoldSkin,
            hasGoldSkin: hasGoldSkin,
            selectedGoldSkins: selectedGoldSkins,
            hasKnifeSkin: hasKnifeSkin,
            selectedKnifeSkins: selectedKnifeSkins,
            safeSlots: safeSlots,
            hasNineSlotTrialCard: hasNineSlotTrialCard,
            nineSlotTrialCardCountText: nineSlotTrialCardCountText,
            staminaLevel: staminaLevel,
            weightLevel: weightLevel,
            divingCenterLevel: divingCenterLevel,
            decontaminationLevel: decontaminationLevel,
            hasABigAmmo: hasABigAmmo,
            aBigAmmoCountText: aBigAmmoCountText,
            aBigAmmoUnitPriceText: aBigAmmoUnitPriceText,
            hasTier6Armor: hasTier6Armor,
            tier6ArmorCountText: tier6ArmorCountText,
            tier6ArmorUnitPriceText: tier6ArmorUnitPriceText,
            hasRedAmmo: hasRedAmmo,
            redAmmoCountText: redAmmoCountText,
            redAmmoUnitPriceText: redAmmoUnitPriceText,
            includeSpecialItemPriceInRemark: includeSpecialItemPriceInRemark
        )
    }

    var specialItemsRmb: Decimal {
        HavocCalculator.calcSpecialItemSubtotal(
            enabled: hasABigAmmo,
            countText: aBigAmmoCountText,
            unitPriceText: aBigAmmoUnitPriceText
        )
        + HavocCalculator.calcSpecialItemSubtotal(
            enabled: hasTier6Armor,
            countText: tier6ArmorCountText,
            unitPriceText: tier6ArmorUnitPriceText
        )
        + HavocCalculator.calcSpecialItemSubtotal(
            enabled: hasRedAmmo,
            countText: redAmmoCountText,
            unitPriceText: redAmmoUnitPriceText
        )
    }

    var pureCalcState: CalcState {
        HavocCalculator.calculateResult(
            coinText: pureCoinText,
            coinUnit: pureCoinUnit,
            rateText: pureRateText,
            precision: amountPrecision,
            rounding: amountRounding,
            remarkSeparator: remarkSeparator
        )
    }

    var advancedCalcState: CalcState {
        HavocCalculator.calculateResult(
            coinText: coinText,
            coinUnit: coinUnit,
            rateText: rateText,
            attributesSummary: attributesSummary,
            extraRmb: specialItemsRmb,
            precision: amountPrecision,
            rounding: amountRounding,
            remarkSeparator: remarkSeparator
        )
    }

    var settingsSampleCalcState: CalcState {
        HavocCalculator.calculateResult(
            coinText: "53.05",
            coinUnit: .m,
            rateText: "53",
            precision: amountPrecision,
            rounding: amountRounding,
            remarkSeparator: remarkSeparator
        )
    }

    var isPureRateInvalid: Bool {
        Self.isRateZeroOrInvalid(pureRateText)
    }

    var isAdvancedRateInvalid: Bool {
        Self.isRateZeroOrInvalid(rateText)
    }

    var isDefaultRateInvalid: Bool {
        Self.isRateZeroOrInvalid(defaultRateText)
    }

    private static func isRateZeroOrInvalid(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        guard let value = HavocCalculator.parseDecimal(trimmed) else { return true }
        return value <= 0
    }

    // MARK: - Pure Convert Actions

    func updatePureCoinInput(_ rawInput: String) {
        if autoDetectCoinUnit {
            let (numericOnly, detectedUnit) = HavocCalculator.parseCoinInput(rawInput)
            pureCoinText = numericOnly
            if let detectedUnit {
                pureCoinUnit = detectedUnit
                isPureUnitManuallySelected = false
                pureUnitFlashTrigger += 1
            } else if numericOnly.isEmpty && !isPureUnitManuallySelected {
                pureCoinUnit = .none
            }
        } else {
            pureCoinText = HavocCalculator.sanitizeDecimalInput(rawInput)
        }
    }

    func selectPureCoinUnit(_ newUnit: CoinUnit) {
        pureCoinUnit = newUnit
        isPureUnitManuallySelected = true
        if newUnit != .none {
            pureUnitFlashTrigger += 1
        }
    }

    func updatePureRate(_ rawInput: String) {
        pureRateText = HavocCalculator.sanitizeDecimalInput(rawInput)
    }

    func resetPure() {
        pureCoinText = ""
        pureCoinUnit = autoDetectCoinUnit ? .none : defaultCoinUnit
        isPureUnitManuallySelected = !autoDetectCoinUnit
        pureRateText = defaultRateText
    }

    // MARK: - Advanced Convert Actions

    func updateAdvancedCoinInput(_ rawInput: String) {
        if autoDetectCoinUnit {
            let (numericOnly, detectedUnit) = HavocCalculator.parseCoinInput(rawInput)
            coinText = numericOnly
            if let detectedUnit {
                coinUnit = detectedUnit
                isUnitManuallySelected = false
                unitFlashTrigger += 1
            } else if numericOnly.isEmpty && !isUnitManuallySelected {
                coinUnit = .none
            }
        } else {
            coinText = HavocCalculator.sanitizeDecimalInput(rawInput)
        }
    }

    func selectAdvancedCoinUnit(_ newUnit: CoinUnit) {
        coinUnit = newUnit
        isUnitManuallySelected = true
        if newUnit != .none {
            unitFlashTrigger += 1
        }
    }

    func updateAdvancedRate(_ rawInput: String) {
        rateText = HavocCalculator.sanitizeDecimalInput(rawInput)
    }

    func updateNineSlotTrialCardCount(_ rawInput: String) {
        nineSlotTrialCardCountText = HavocCalculator.sanitizeIntegerInput(rawInput, maxDigits: 4)
    }

    func updateABigAmmoCount(_ rawInput: String) {
        aBigAmmoCountText = HavocCalculator.sanitizeIntegerInput(rawInput, maxDigits: 6)
    }

    func updateABigAmmoUnitPrice(_ rawInput: String) {
        aBigAmmoUnitPriceText = HavocCalculator.sanitizeDecimalInput(rawInput)
    }

    func updateTier6ArmorCount(_ rawInput: String) {
        tier6ArmorCountText = HavocCalculator.sanitizeIntegerInput(rawInput, maxDigits: 6)
    }

    func updateTier6ArmorUnitPrice(_ rawInput: String) {
        tier6ArmorUnitPriceText = HavocCalculator.sanitizeDecimalInput(rawInput)
    }

    func updateRedAmmoCount(_ rawInput: String) {
        redAmmoCountText = HavocCalculator.sanitizeIntegerInput(rawInput, maxDigits: 6)
    }

    func updateRedAmmoUnitPrice(_ rawInput: String) {
        redAmmoUnitPriceText = HavocCalculator.sanitizeDecimalInput(rawInput)
    }

    var activeLabFeatureCount: Int {
        [autoDetectCoinUnit, showSpecialGoldSkin, showGoldSkin].filter { $0 }.count
    }

    func hasSkin(for category: SkinCategory) -> Bool {
        switch category {
        case .red: hasRedSkin
        case .specialGold: hasSpecialGoldSkin
        case .gold: hasGoldSkin
        case .knife: hasKnifeSkin
        }
    }

    func setHasSkin(_ enabled: Bool, for category: SkinCategory) {
        switch category {
        case .red: hasRedSkin = enabled
        case .specialGold: hasSpecialGoldSkin = enabled
        case .gold: hasGoldSkin = enabled
        case .knife: hasKnifeSkin = enabled
        }
    }

    func selectedSkins(for category: SkinCategory) -> [String] {
        switch category {
        case .red: selectedRedSkins
        case .specialGold: selectedSpecialGoldSkins
        case .gold: selectedGoldSkins
        case .knife: selectedKnifeSkins
        }
    }

    func toggleSkin(_ skinName: String, in category: SkinCategory) {
        let updated = SkinCatalog.toggleSelection(
            current: selectedSkins(for: category),
            skinName: skinName,
            catalog: category.catalog
        )
        switch category {
        case .red: selectedRedSkins = updated
        case .specialGold: selectedSpecialGoldSkins = updated
        case .gold: selectedGoldSkins = updated
        case .knife: selectedKnifeSkins = updated
        }
        if !updated.isEmpty && !hasSkin(for: category) {
            setHasSkin(true, for: category)
        }
    }

    func clearSkins(in category: SkinCategory) {
        switch category {
        case .red: selectedRedSkins = []
        case .specialGold: selectedSpecialGoldSkins = []
        case .gold: selectedGoldSkins = []
        case .knife: selectedKnifeSkins = []
        }
    }

    func resetAdvanced() {
        coinText = ""
        coinUnit = autoDetectCoinUnit ? .none : defaultCoinUnit
        isUnitManuallySelected = !autoDetectCoinUnit
        rateText = defaultRateText
        hasRedSkin = false
        selectedRedSkins = []
        hasSpecialGoldSkin = false
        selectedSpecialGoldSkins = []
        hasGoldSkin = false
        selectedGoldSkins = []
        hasKnifeSkin = false
        selectedKnifeSkins = []
        safeSlots = 6
        hasNineSlotTrialCard = false
        nineSlotTrialCardCountText = ""
        staminaLevel = 5
        weightLevel = 5
        divingCenterLevel = nil
        decontaminationLevel = nil
        hasABigAmmo = false
        aBigAmmoCountText = ""
        aBigAmmoUnitPriceText = defaultABigAmmoPriceText
        hasTier6Armor = false
        tier6ArmorCountText = ""
        tier6ArmorUnitPriceText = defaultTier6ArmorPriceText
        hasRedAmmo = false
        redAmmoCountText = ""
        redAmmoUnitPriceText = defaultRedAmmoPriceText
        showSkinsLayer = defaultShowSkinsLayer
        showSafeBoxLayer = defaultShowSafeBoxLayer
        showBaseLayer = defaultShowBaseLayer
        showSpecialItemsLayer = defaultShowSpecialItemsLayer
    }

    // MARK: - History Actions

    func recordHistory(rmbFormatted: String, remark: String) {
        guard autoSaveHistory else { return }
        let now = Date()
        let nowMillis = Int64(now.timeIntervalSince1970 * 1000)
        let maxExistingId = historyEntries.map(\.id).max() ?? 0
        let uniqueId = max(nowMillis, maxExistingId + 1)

        let entry = HistoryEntry(
            id: uniqueId,
            timestampText: HavocCalculator.formatTimestamp(now),
            rmbFormatted: rmbFormatted,
            remark: remark
        )
        let updated = Array(([entry] + historyEntries.filter { $0.remark != remark }).prefix(historyLimit))
        historyEntries = updated
        saveHistory()
    }

    func deleteHistoryEntry(id: Int64) {
        historyEntries.removeAll { $0.id == id }
        saveHistory()
    }

    func clearHistory() {
        historyEntries = []
        saveHistory()
    }

    // MARK: - Lab Actions

    func setAutoDetectCoinUnit(_ enabled: Bool) {
        autoDetectCoinUnit = enabled
        defaults.set(enabled, forKey: Keys.autoDetectUnit)
        if !enabled {
            isUnitManuallySelected = true
            isPureUnitManuallySelected = true
        }
    }

    func setShowSpecialGoldSkin(_ enabled: Bool) {
        showSpecialGoldSkin = enabled
        defaults.set(enabled, forKey: Keys.showSpecialGoldSkin)
    }

    func setShowGoldSkin(_ enabled: Bool) {
        showGoldSkin = enabled
        defaults.set(enabled, forKey: Keys.showGoldSkin)
    }

    // MARK: - Settings Actions

    func setStartPage(_ option: StartPageOption) {
        startPage = option
        defaults.set(option.rawValue, forKey: Keys.startPage)
    }

    func setDefaultRate(_ raw: String) {
        let cleaned = HavocCalculator.sanitizeDecimalInput(raw)
        let oldDefault = defaultRateText
        defaultRateText = cleaned
        defaults.set(cleaned, forKey: Keys.defaultRate)
        if pureRateText.isEmpty || pureRateText == oldDefault {
            pureRateText = cleaned
        }
        if rateText.isEmpty || rateText == oldDefault {
            rateText = cleaned
        }
    }

    func setDefaultCoinUnit(_ unit: CoinUnit) {
        defaultCoinUnit = unit
        defaults.set(unit.rawValue, forKey: Keys.defaultCoinUnit)
        if pureCoinText.isEmpty {
            pureCoinUnit = unit
        }
        if coinText.isEmpty {
            coinUnit = unit
        }
    }

    func setDefaultABigAmmoPrice(_ raw: String) {
        let cleaned = HavocCalculator.sanitizeDecimalInput(raw)
        let oldDefault = defaultABigAmmoPriceText
        defaultABigAmmoPriceText = cleaned
        defaults.set(cleaned, forKey: Keys.defaultABigAmmoPrice)
        if aBigAmmoUnitPriceText.isEmpty || aBigAmmoUnitPriceText == oldDefault {
            aBigAmmoUnitPriceText = cleaned
        }
    }

    func setDefaultTier6ArmorPrice(_ raw: String) {
        let cleaned = HavocCalculator.sanitizeDecimalInput(raw)
        let oldDefault = defaultTier6ArmorPriceText
        defaultTier6ArmorPriceText = cleaned
        defaults.set(cleaned, forKey: Keys.defaultTier6ArmorPrice)
        if tier6ArmorUnitPriceText.isEmpty || tier6ArmorUnitPriceText == oldDefault {
            tier6ArmorUnitPriceText = cleaned
        }
    }

    func setDefaultRedAmmoPrice(_ raw: String) {
        let cleaned = HavocCalculator.sanitizeDecimalInput(raw)
        let oldDefault = defaultRedAmmoPriceText
        defaultRedAmmoPriceText = cleaned
        defaults.set(cleaned, forKey: Keys.defaultRedAmmoPrice)
        if redAmmoUnitPriceText.isEmpty || redAmmoUnitPriceText == oldDefault {
            redAmmoUnitPriceText = cleaned
        }
    }

    func setAmountPrecision(_ precision: AmountPrecision) {
        amountPrecision = precision
        defaults.set(precision.rawValue, forKey: Keys.amountPrecision)
    }

    func setAmountRounding(_ rounding: AmountRounding) {
        amountRounding = rounding
        defaults.set(rounding.rawValue, forKey: Keys.amountRounding)
    }

    func setRemarkSeparator(_ separator: RemarkSeparator) {
        remarkSeparator = separator
        defaults.set(separator.rawValue, forKey: Keys.remarkSeparator)
    }

    func setIncludeSpecialItemPriceInRemark(_ enabled: Bool) {
        includeSpecialItemPriceInRemark = enabled
        defaults.set(enabled, forKey: Keys.includeSpecialItemPriceInRemark)
    }

    func setThemeMode(_ mode: ThemeMode) {
        themeMode = mode
        defaults.set(mode.rawValue, forKey: Keys.themeMode)
    }

    func setDefaultShowSkinsLayer(_ visible: Bool) {
        defaultShowSkinsLayer = visible
        showSkinsLayer = visible
        defaults.set(visible, forKey: Keys.defaultShowSkinsLayer)
    }

    func setDefaultShowSafeBoxLayer(_ visible: Bool) {
        defaultShowSafeBoxLayer = visible
        showSafeBoxLayer = visible
        defaults.set(visible, forKey: Keys.defaultShowSafeBoxLayer)
    }

    func setDefaultShowBaseLayer(_ visible: Bool) {
        defaultShowBaseLayer = visible
        showBaseLayer = visible
        defaults.set(visible, forKey: Keys.defaultShowBaseLayer)
    }

    func setDefaultShowSpecialItemsLayer(_ visible: Bool) {
        defaultShowSpecialItemsLayer = visible
        showSpecialItemsLayer = visible
        defaults.set(visible, forKey: Keys.defaultShowSpecialItemsLayer)
    }

    func setAutoSaveHistory(_ enabled: Bool) {
        autoSaveHistory = enabled
        defaults.set(enabled, forKey: Keys.autoSaveHistory)
    }

    func setHistoryLimit(_ limit: Int) {
        historyLimit = limit
        defaults.set(limit, forKey: Keys.historyLimit)
        if historyEntries.count > limit {
            historyEntries = Array(historyEntries.prefix(limit))
            saveHistory()
        }
    }

    func resetDefaultSettings() {
        let oldDefaultRate = defaultRateText
        let oldDefaultABigAmmoPrice = defaultABigAmmoPriceText
        let oldDefaultTier6ArmorPrice = defaultTier6ArmorPriceText
        let oldDefaultRedAmmoPrice = defaultRedAmmoPriceText

        startPage = .pure
        defaultRateText = ""
        if pureRateText == oldDefaultRate { pureRateText = "" }
        if rateText == oldDefaultRate { rateText = "" }

        defaultCoinUnit = .m
        if pureCoinText.isEmpty { pureCoinUnit = .m }
        if coinText.isEmpty { coinUnit = .m }

        defaultABigAmmoPriceText = Self.defaultABigAmmoUnitPrice
        if aBigAmmoUnitPriceText == oldDefaultABigAmmoPrice {
            aBigAmmoUnitPriceText = Self.defaultABigAmmoUnitPrice
        }

        defaultTier6ArmorPriceText = Self.defaultTier6ArmorUnitPrice
        if tier6ArmorUnitPriceText == oldDefaultTier6ArmorPrice {
            tier6ArmorUnitPriceText = Self.defaultTier6ArmorUnitPrice
        }

        defaultRedAmmoPriceText = ""
        if redAmmoUnitPriceText == oldDefaultRedAmmoPrice {
            redAmmoUnitPriceText = ""
        }

        amountPrecision = .twoDecimals
        amountRounding = .halfUp
        remarkSeparator = .pipe
        includeSpecialItemPriceInRemark = true
        themeMode = .system

        defaultShowSkinsLayer = true
        showSkinsLayer = true
        defaultShowSafeBoxLayer = true
        showSafeBoxLayer = true
        defaultShowBaseLayer = true
        showBaseLayer = true
        defaultShowSpecialItemsLayer = true
        showSpecialItemsLayer = true

        autoSaveHistory = true
        historyLimit = Self.defaultHistoryLimit

        defaults.set(StartPageOption.pure.rawValue, forKey: Keys.startPage)
        defaults.set("", forKey: Keys.defaultRate)
        defaults.set(CoinUnit.m.rawValue, forKey: Keys.defaultCoinUnit)
        defaults.set(Self.defaultABigAmmoUnitPrice, forKey: Keys.defaultABigAmmoPrice)
        defaults.set(Self.defaultTier6ArmorUnitPrice, forKey: Keys.defaultTier6ArmorPrice)
        defaults.set("", forKey: Keys.defaultRedAmmoPrice)
        defaults.set(AmountPrecision.twoDecimals.rawValue, forKey: Keys.amountPrecision)
        defaults.set(AmountRounding.halfUp.rawValue, forKey: Keys.amountRounding)
        defaults.set(RemarkSeparator.pipe.rawValue, forKey: Keys.remarkSeparator)
        defaults.set(true, forKey: Keys.includeSpecialItemPriceInRemark)
        defaults.set(ThemeMode.system.rawValue, forKey: Keys.themeMode)
        defaults.set(true, forKey: Keys.defaultShowSkinsLayer)
        defaults.set(true, forKey: Keys.defaultShowSafeBoxLayer)
        defaults.set(true, forKey: Keys.defaultShowBaseLayer)
        defaults.set(true, forKey: Keys.defaultShowSpecialItemsLayer)
        defaults.set(true, forKey: Keys.autoSaveHistory)
        defaults.set(Self.defaultHistoryLimit, forKey: Keys.historyLimit)
    }

    // MARK: - Persistence Helpers

    private static func loadEnum<T: RawRepresentable>(
        _ defaults: UserDefaults,
        key: String,
        fallback: T
    ) -> T where T.RawValue == String {
        guard let raw = defaults.string(forKey: key), let value = T(rawValue: raw) else {
            return fallback
        }
        return value
    }

    private static func loadBool(_ defaults: UserDefaults, key: String, fallback: Bool) -> Bool {
        if defaults.object(forKey: key) == nil {
            return fallback
        }
        return defaults.bool(forKey: key)
    }

    private static func loadHistory(_ defaults: UserDefaults) -> [HistoryEntry] {
        guard let data = defaults.data(forKey: Keys.historyJson) else {
            return []
        }
        guard let decoded = try? JSONDecoder().decode([HistoryEntry].self, from: data) else {
            return []
        }
        return decoded.filter { !$0.remark.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private func saveHistory() {
        let trimmed = Array(historyEntries.prefix(historyLimit))
        if let encoded = try? JSONEncoder().encode(trimmed) {
            defaults.set(encoded, forKey: Keys.historyJson)
        }
    }
}
