import Foundation

enum HavocCalculator {
    private static let posixLocale = Locale(identifier: "en_US_POSIX")

    static func parseDecimal(_ raw: String) -> Decimal? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var hasDigit = false
        var hasDot = false
        for scalar in trimmed.unicodeScalars {
            if scalar.value >= 48 && scalar.value <= 57 {
                hasDigit = true
            } else if scalar == "." && !hasDot {
                hasDot = true
            } else {
                return nil
            }
        }
        guard hasDigit else { return nil }

        let number = NSDecimalNumber(string: trimmed, locale: posixLocale)
        if number == NSDecimalNumber.notANumber {
            return nil
        }
        return number.decimalValue
    }

    static func cleanString(_ value: Decimal) -> String {
        if value == 0 {
            return "0"
        }
        let formatter = NumberFormatter()
        formatter.locale = posixLocale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 38
        let number = NSDecimalNumber(decimal: value)
        if let formatted = formatter.string(from: number) {
            return formatted == "-0" ? "0" : formatted
        }
        return number.stringValue
    }

    static func formatFixed(_ number: NSDecimalNumber, scale: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = posixLocale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = scale
        formatter.maximumFractionDigits = scale
        if let formatted = formatter.string(from: number) {
            return formatted == "-0" ? "0" : formatted
        }
        return number.stringValue
    }

    static func parseCoinInput(_ rawInput: String) -> (numericOnly: String, detectedUnit: CoinUnit?) {
        var numberPart = ""
        var hasDot = false
        var detectedUnit: CoinUnit? = nil

        for ch in rawInput {
            if ch.isASCII && ch.isNumber {
                numberPart.append(ch)
            } else if ch == "." && !hasDot {
                hasDot = true
                numberPart.append(ch)
            } else if ch == "k" || ch == "K" {
                detectedUnit = .k
            } else if ch == "m" || ch == "M" {
                detectedUnit = .m
            } else if ch == "b" || ch == "B" {
                detectedUnit = .b
            }
        }

        return (numberPart, detectedUnit)
    }

    static func sanitizeDecimalInput(_ input: String) -> String {
        var result = ""
        var hasDot = false
        for ch in input {
            if ch.isASCII && ch.isNumber {
                result.append(ch)
            } else if ch == "." && !hasDot {
                hasDot = true
                result.append(ch)
            }
        }
        return result
    }

    static func sanitizeIntegerInput(_ input: String, maxDigits: Int = 4) -> String {
        var result = ""
        for ch in input {
            if ch.isASCII && ch.isNumber {
                result.append(ch)
                if result.count >= maxDigits {
                    break
                }
            }
        }
        return result
    }

    static func calcSpecialItemSubtotal(
        enabled: Bool,
        countText: String,
        unitPriceText: String
    ) -> Decimal {
        guard enabled else { return 0 }
        guard let count = Int(countText), count > 0 else { return 0 }
        guard let unitPrice = parseDecimal(unitPriceText), unitPrice > 0 else { return 0 }
        return unitPrice * Decimal(count)
    }

    static func formatQuantityAttribute(
        label: String,
        enabled: Bool,
        countText: String,
        unitSuffix: String,
        unitPriceText: String = "",
        includeUnitPrice: Bool = true
    ) -> String? {
        guard enabled else { return nil }
        let count: Int? = {
            if let value = Int(countText), value > 0 { return value }
            return nil
        }()
        let unitPrice: Decimal? = {
            guard includeUnitPrice else { return nil }
            if let value = parseDecimal(unitPriceText), value > 0 { return value }
            return nil
        }()
        let quantityPart = count.map { "\($0)\(unitSuffix)" } ?? "有"
        let pricePart = unitPrice.map { "(\(cleanString($0))元/\(unitSuffix))" } ?? ""
        return "\(label):\(quantityPart)\(pricePart)"
    }

    static func formatAttributesSummary(
        hasRedSkin: Bool,
        selectedRedSkins: [String],
        showSpecialGoldSkin: Bool,
        hasSpecialGoldSkin: Bool,
        selectedSpecialGoldSkins: [String],
        showGoldSkin: Bool,
        hasGoldSkin: Bool,
        selectedGoldSkins: [String],
        hasKnifeSkin: Bool,
        selectedKnifeSkins: [String],
        safeSlots: Int,
        hasNineSlotTrialCard: Bool,
        nineSlotTrialCardCountText: String,
        staminaLevel: Int,
        weightLevel: Int,
        divingCenterLevel: Int?,
        decontaminationLevel: Int?,
        hasABigAmmo: Bool,
        aBigAmmoCountText: String,
        aBigAmmoUnitPriceText: String,
        hasTier6Armor: Bool,
        tier6ArmorCountText: String,
        tier6ArmorUnitPriceText: String,
        hasRedAmmo: Bool,
        redAmmoCountText: String,
        redAmmoUnitPriceText: String,
        includeSpecialItemPriceInRemark: Bool = true
    ) -> String {
        var parts: [String] = []

        let redText: String
        if !hasRedSkin {
            redText = "无"
        } else if !selectedRedSkins.isEmpty {
            redText = selectedRedSkins.joined(separator: "/")
        } else {
            redText = "有"
        }
        parts.append("红皮:\(redText)")

        if showSpecialGoldSkin && hasSpecialGoldSkin {
            let specialGoldText = selectedSpecialGoldSkins.isEmpty
                ? "有"
                : selectedSpecialGoldSkins.joined(separator: "/")
            parts.append("特殊金皮:\(specialGoldText)")
        }

        if showGoldSkin && hasGoldSkin {
            let goldText = selectedGoldSkins.isEmpty
                ? "有"
                : selectedGoldSkins.joined(separator: "/")
            parts.append("金皮:\(goldText)")
        }

        let knifeText: String
        if !hasKnifeSkin {
            knifeText = "无"
        } else if !selectedKnifeSkins.isEmpty {
            knifeText = selectedKnifeSkins.joined(separator: "/")
        } else {
            knifeText = "有"
        }
        parts.append("刀皮:\(knifeText)")

        parts.append("保险:\(safeSlots)格")

        if let trialCard = formatQuantityAttribute(
            label: "9格体验卡",
            enabled: hasNineSlotTrialCard,
            countText: nineSlotTrialCardCountText,
            unitSuffix: "张"
        ) {
            parts.append(trialCard)
        }

        parts.append("体力:\(staminaLevel)级")
        parts.append("负重:\(weightLevel)级")

        if let divingCenterLevel {
            parts.append("潜水中心:\(divingCenterLevel)级")
        }
        if let decontaminationLevel {
            parts.append("洗消舱:\(decontaminationLevel)级")
        }

        if let aBigAmmo = formatQuantityAttribute(
            label: "A大子弹",
            enabled: hasABigAmmo,
            countText: aBigAmmoCountText,
            unitSuffix: "发",
            unitPriceText: aBigAmmoUnitPriceText,
            includeUnitPrice: includeSpecialItemPriceInRemark
        ) {
            parts.append(aBigAmmo)
        }

        if let tier6Armor = formatQuantityAttribute(
            label: "六套",
            enabled: hasTier6Armor,
            countText: tier6ArmorCountText,
            unitSuffix: "套",
            unitPriceText: tier6ArmorUnitPriceText,
            includeUnitPrice: includeSpecialItemPriceInRemark
        ) {
            parts.append(tier6Armor)
        }

        if let redAmmo = formatQuantityAttribute(
            label: "红弹",
            enabled: hasRedAmmo,
            countText: redAmmoCountText,
            unitSuffix: "组",
            unitPriceText: redAmmoUnitPriceText,
            includeUnitPrice: includeSpecialItemPriceInRemark
        ) {
            parts.append(redAmmo)
        }

        return parts.joined(separator: " ")
    }

    static func calculateResult(
        coinText: String,
        coinUnit: CoinUnit,
        rateText: String,
        attributesSummary: String? = nil,
        extraRmb: Decimal = 0,
        precision: AmountPrecision = .twoDecimals,
        rounding: AmountRounding = .halfUp,
        remarkSeparator: RemarkSeparator = .pipe
    ) -> CalcState {
        let trimmedCoin = coinText.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedRate = rateText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedCoin.isEmpty || trimmedRate.isEmpty {
            return .incomplete
        }

        guard let coinsInput = parseDecimal(trimmedCoin) else {
            return .error("请输入有效的哈夫币数量")
        }
        guard let rate = parseDecimal(trimmedRate) else {
            return .error("请输入有效的比例")
        }
        if rate <= 0 {
            return .error("比例必须大于 0")
        }

        let coinsInWan = coinsInput * coinUnit.toWanMultiplier
        let hasExtra = extraRmb > 0
        let totalNumerator = hasExtra ? (coinsInWan + rate * extraRmb) : coinsInWan

        let behavior = NSDecimalNumberHandler(
            roundingMode: rounding.nsRoundingMode,
            scale: Int16(precision.scale),
            raiseOnExactness: false,
            raiseOnOverflow: false,
            raiseOnUnderflow: false,
            raiseOnDivideByZero: false
        )

        let rateNum = NSDecimalNumber(decimal: rate)
        let totalNum = NSDecimalNumber(decimal: totalNumerator)
        let totalRmb = totalNum.dividing(by: rateNum, withBehavior: behavior)
        if totalRmb == NSDecimalNumber.notANumber {
            return .error("数值超出计算范围")
        }

        let rmbFormatted = formatFixed(totalRmb, scale: precision.scale)

        let breakdownText: String?
        if hasExtra {
            let coinOnlyNum = NSDecimalNumber(decimal: coinsInWan)
                .dividing(by: rateNum, withBehavior: behavior)
            let coinOnlyFormatted = formatFixed(coinOnlyNum, scale: precision.scale)
            breakdownText = "纯币 ¥\(coinOnlyFormatted) + 特殊物品 ¥\(cleanString(extraRmb))"
        } else {
            breakdownText = nil
        }

        var remarkParts: [String] = [
            "\(cleanString(coinsInput))\(coinUnit.suffix)",
            "1:\(cleanString(rate))",
            "\(rmbFormatted)元"
        ]
        if let summary = attributesSummary, !summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            remarkParts.append(summary)
        }

        return .valid(
            rmbFormatted: rmbFormatted,
            remark: remarkParts.joined(separator: remarkSeparator.separator),
            breakdownText: breakdownText
        )
    }

    static func formatTimestamp(_ date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        formatter.locale = Locale.current
        return formatter.string(from: date)
    }
}
