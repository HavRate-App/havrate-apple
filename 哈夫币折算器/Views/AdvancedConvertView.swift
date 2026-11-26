import SwiftUI

struct AdvancedConvertView: View {
    @Bindable var store: HavocStore
    let toastManager: ToastManager

    private enum Field: Hashable {
        case coin
        case rate
        case trialCardCount
        case aBigCount
        case aBigPrice
        case tier6Count
        case tier6Price
        case redAmmoCount
        case redAmmoPrice
    }

    @FocusState private var focusedField: Field?
    @State private var activeSkinCategory: SkinCategory?
    @State private var resetFeedbackTrigger = 0
    #if os(iOS) || os(visionOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    private var coinPlaceholder: String {
        if store.autoDetectCoinUnit && store.coinUnit == .none {
            "例如 530000 或 53M"
        } else {
            store.coinUnit.placeholder
        }
    }

    private func shouldUseWideLayout(width: CGFloat) -> Bool {
        #if os(iOS) || os(visionOS)
        horizontalSizeClass == .regular && width >= 700
        #else
        width >= 700
        #endif
    }

    var body: some View {
        AdaptiveNavigationContainer {
            GeometryReader { proxy in
                let isWide = shouldUseWideLayout(width: proxy.size.width)
                Group {
                    if isWide {
                        HStack(alignment: .top, spacing: 20) {
                            ScrollView {
                                configurationSectionsStack
                                    .padding(.top, 8)
                                    .padding(.bottom, 24)
                            }
                            .scrollDismissesKeyboard(.interactively)
                            .frame(maxWidth: .infinity)

                            WideResultPanel(
                                calcState: store.advancedCalcState,
                                onCopyRemark: handleCopyRemark,
                                onCopyAmount: handleCopyAmount
                            )
                            .frame(width: min(max(proxy.size.width * 0.36, 300), 380))
                            .padding(.top, 8)
                            .padding(.bottom, 16)
                        }
                        .padding(.horizontal, 24)
                        .frame(maxWidth: 1120)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            configurationSectionsStack
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                                .padding(.bottom, 20)
                                .frame(maxWidth: 680)
                                .frame(maxWidth: .infinity)
                        }
                        .scrollDismissesKeyboard(.interactively)
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            StickyResultBar(
                                calcState: store.advancedCalcState,
                                isKeyboardActive: focusedField != nil,
                                onCopyRemark: handleCopyRemark,
                                onCopyAmount: handleCopyAmount
                            )
                        }
                    }
                }
            }
            .background(groupedBackgroundColor.ignoresSafeArea())
            .navigationTitle("进阶折算")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("重置") {
                        focusedField = nil
                        resetFeedbackTrigger += 1
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                            store.resetAdvanced()
                        }
                    }
                    .sensoryFeedback(.selection, trigger: resetFeedbackTrigger)
                }
                #if os(iOS)
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        focusedField = nil
                    }
                    .fontWeight(.semibold)
                }
                #endif
            }
            .sheet(item: $activeSkinCategory) { category in
                SkinSelectSheet(store: store, category: category)
            }
        }
    }

    private var configurationSectionsStack: some View {
        VStack(spacing: 20) {
            inputSection
            skinsSection
            safeBoxSection
            baseSection
            specialItemsSection
        }
    }

    private func handleCopyRemark(_ rmbFormatted: String, _ remark: String) {
        focusedField = nil
        ClipboardHelper.copy(remark)
        store.recordHistory(rmbFormatted: rmbFormatted, remark: remark)
        toastManager.show(
            store.autoSaveHistory
                ? "已复制备注并保存到折算历史"
                : "已复制备注到剪贴板"
        )
    }

    private func handleCopyAmount(_ rmbFormatted: String, _ remark: String) {
        focusedField = nil
        ClipboardHelper.copy(rmbFormatted)
        store.recordHistory(rmbFormatted: rmbFormatted, remark: remark)
        toastManager.show(
            store.autoSaveHistory
                ? "已复制金额并保存到折算历史"
                : "已复制金额到剪贴板"
        )
    }

    // MARK: - Section 1: Input Parameters

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("折算参数")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)

            InsetGroupedCard {
                VStack(alignment: .leading, spacing: 6) {
                    Text("哈夫币数量")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        SanitizedTextField(
                            coinPlaceholder,
                            value: store.coinText
                        ) { raw in
                            store.updateAdvancedCoinInput(raw)
                            return store.coinText
                        }
                        .font(.body)
                        .focused($focusedField, equals: .coin)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .rate }
                        #if os(iOS)
                        .keyboardType(store.autoDetectCoinUnit ? .asciiCapable : .decimalPad)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        #endif

                        if !store.coinText.isEmpty {
                            Button {
                                store.updateAdvancedCoinInput("")
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.tertiary)
                                    .padding(6)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("清空哈夫币数量")
                        }

                        if !store.coinUnit.suffix.isEmpty {
                            FlashingUnitSuffix(
                                text: store.coinUnit.suffix,
                                flashTrigger: store.unitFlashTrigger
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                CardInsetDivider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("哈夫币单位")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker("哈夫币单位", selection: Binding(
                        get: { store.coinUnit },
                        set: { store.selectAdvancedCoinUnit($0) }
                    )) {
                        ForEach(CoinUnit.allCases) { unit in
                            Text(unit.buttonLabel).tag(unit)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    .sensoryFeedback(.selection, trigger: store.coinUnit)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                CardInsetDivider()

                VStack(alignment: .leading, spacing: 6) {
                    Text("比例（1元 = ? 万）")
                        .font(.caption)
                        .foregroundStyle(store.isAdvancedRateInvalid ? .red : .secondary)
                    HStack(spacing: 6) {
                        Text("1 :")
                            .foregroundStyle(.secondary)
                        SanitizedTextField(
                            "例如 53",
                            value: store.rateText
                        ) { raw in
                            store.updateAdvancedRate(raw)
                            return store.rateText
                        }
                        .font(.body)
                        .focused($focusedField, equals: .rate)
                        .submitLabel(.done)
                        .onSubmit { focusedField = nil }
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif

                        if !store.rateText.isEmpty {
                            Button {
                                store.updateAdvancedRate("")
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.tertiary)
                                    .padding(6)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("清空比例")
                        }

                        Text("万")
                            .foregroundStyle(.secondary)
                    }
                    if store.isAdvancedRateInvalid {
                        Text("比例必须大于 0")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }

    // MARK: - Section 2: Skins

    private var visibleSkinCategories: [SkinCategory] {
        var list: [SkinCategory] = [.red]
        if store.showSpecialGoldSkin { list.append(.specialGold) }
        if store.showGoldSkin { list.append(.gold) }
        list.append(.knife)
        return list
    }

    private var skinsCollapsedSummary: String {
        let owned = visibleSkinCategories.compactMap { category -> String? in
            guard store.hasSkin(for: category) else { return nil }
            let count = store.selectedSkins(for: category).count
            return count > 0 ? "\(category.label)\(count)款" : "\(category.label)有"
        }
        return owned.isEmpty ? "无" : owned.joined(separator: " · ")
    }

    private var skinsSection: some View {
        SmoothCollapsibleSection(
            title: "红皮&刀皮",
            isExpanded: store.showSkinsLayer,
            collapsedSummary: skinsCollapsedSummary,
            onToggle: { store.showSkinsLayer.toggle() }
        ) {
            let categories = visibleSkinCategories
            ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                if index > 0 {
                    CardInsetDivider()
                }
                skinCategoryRow(category)
            }
        }
    }

    private func skinCategoryRow(_ category: SkinCategory) -> some View {
        let isOwned = store.hasSkin(for: category)
        let selected = store.selectedSkins(for: category)

        let badgeText: String
        if !isOwned {
            badgeText = "无"
        } else if selected.isEmpty {
            badgeText = "有"
        } else {
            badgeText = "已选 \(selected.count) 款"
        }

        return Button {
            focusedField = nil
            activeSkinCategory = category
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(category.label)
                        .font(.body)
                        .foregroundStyle(.primary)

                    Spacer(minLength: 8)

                    Text(badgeText)
                        .font(.subheadline.weight(isOwned ? .medium : .regular))
                        .foregroundStyle(isOwned ? Color.accentColor : Color.secondary)

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }

                if isOwned && !selected.isEmpty {
                    Text(selected.joined(separator: "、"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Section 3: Safe Box

    private var safeBoxCollapsedSummary: String {
        var parts = ["\(store.safeSlots)格"]
        if store.hasNineSlotTrialCard {
            if let count = Int(store.nineSlotTrialCardCountText), count > 0 {
                parts.append("体验卡\(count)张")
            } else {
                parts.append("9格体验卡")
            }
        }
        return parts.joined(separator: " · ")
    }

    private var safeBoxSection: some View {
        SmoothCollapsibleSection(
            title: "保险",
            isExpanded: store.showSafeBoxLayer,
            collapsedSummary: safeBoxCollapsedSummary,
            onToggle: { store.showSafeBoxLayer.toggle() }
        ) {
            QuickLevelMenuSelector(
                title: "保险格数",
                subtitle: nil,
                primaryOptions: [6, 9],
                secondaryOptions: [2, 4],
                secondaryLabel: "2/4格",
                unitSuffix: "格",
                selected: store.safeSlots,
                onSelect: { store.safeSlots = $0 }
            )

            CardInsetDivider()

            VStack(alignment: .leading, spacing: 0) {
                Toggle("9格体验卡", isOn: $store.hasNineSlotTrialCard)
                    .toggleStyle(.switch)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                SmoothAccordion(isExpanded: store.hasNineSlotTrialCard) {
                    HStack(spacing: 8) {
                        Text("拥有数量")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        SanitizedTextField(
                            "可选",
                            value: store.nineSlotTrialCardCountText
                        ) { raw in
                            store.updateNineSlotTrialCardCount(raw)
                            return store.nineSlotTrialCardCountText
                        }
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 120)
                        .focused($focusedField, equals: .trialCardCount)
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                        Text("张")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(fieldInsetFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
                }
            }
        }
    }

    // MARK: - Section 4: Special Operations Base

    private var baseCollapsedSummary: String {
        var parts = ["体力\(store.staminaLevel)级", "负重\(store.weightLevel)级"]
        if let level = store.divingCenterLevel { parts.append("潜水\(level)级") }
        if let level = store.decontaminationLevel { parts.append("洗消\(level)级") }
        return parts.joined(separator: " · ")
    }

    private var baseSection: some View {
        SmoothCollapsibleSection(
            title: "特勤处",
            isExpanded: store.showBaseLayer,
            collapsedSummary: baseCollapsedSummary,
            onToggle: { store.showBaseLayer.toggle() }
        ) {
            QuickLevelMenuSelector(
                title: "体力",
                subtitle: "训练中心",
                primaryOptions: [5, 6, 7],
                secondaryOptions: [1, 2, 3, 4],
                secondaryLabel: "1-4级",
                unitSuffix: "级",
                selected: store.staminaLevel,
                onSelect: { store.staminaLevel = $0 }
            )

            CardInsetDivider()

            QuickLevelMenuSelector(
                title: "负重",
                subtitle: "靶场",
                primaryOptions: [5, 6, 7],
                secondaryOptions: [1, 2, 3, 4],
                secondaryLabel: "1-4级",
                unitSuffix: "级",
                selected: store.weightLevel,
                onSelect: { store.weightLevel = $0 }
            )

            CardInsetDivider()

            optionalFacilityMenuRow(title: "潜水中心", selection: $store.divingCenterLevel)

            CardInsetDivider()

            optionalFacilityMenuRow(title: "洗消舱", selection: $store.decontaminationLevel)
        }
    }

    private func optionalFacilityMenuRow(
        title: String,
        selection: Binding<Int?>
    ) -> some View {
        HStack {
            Text(title)
                .font(.body)
                .foregroundStyle(.primary)

            Spacer(minLength: 12)

            Menu {
                Button {
                    selection.wrappedValue = nil
                } label: {
                    if selection.wrappedValue == nil {
                        Label("未记录", systemImage: "checkmark")
                    } else {
                        Text("未记录")
                    }
                }
                Divider()
                ForEach([1, 2, 3], id: \.self) { level in
                    Button {
                        selection.wrappedValue = level
                    } label: {
                        if selection.wrappedValue == level {
                            Label("\(level)级", systemImage: "checkmark")
                        } else {
                            Text("\(level)级")
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selection.wrappedValue.map { "\($0)级" } ?? "未记录")
                        .font(.subheadline.weight(selection.wrappedValue == nil ? .regular : .medium))
                        .foregroundStyle(selection.wrappedValue == nil ? Color.secondary : Color.accentColor)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 4)
            }
            #if os(macOS)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            #endif
            .sensoryFeedback(.selection, trigger: selection.wrappedValue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Section 5: Special Items

    private var specialItemsCollapsedSummary: String? {
        let enabledCount = [store.hasABigAmmo, store.hasTier6Armor, store.hasRedAmmo].filter { $0 }.count
        guard enabledCount > 0 else { return "未添加" }
        if store.specialItemsRmb > 0 {
            return "\(enabledCount)项 · 小计 ¥\(HavocCalculator.cleanString(store.specialItemsRmb))"
        }
        return "已启用 \(enabledCount) 项"
    }

    private var specialItemsSection: some View {
        SmoothCollapsibleSection(
            title: "特殊物品",
            isExpanded: store.showSpecialItemsLayer,
            collapsedSummary: specialItemsCollapsedSummary,
            onToggle: { store.showSpecialItemsLayer.toggle() }
        ) {
            specialItemRow(
                label: "A大子弹",
                unitSuffix: "发",
                enabled: $store.hasABigAmmo,
                countValue: store.aBigAmmoCountText,
                onCountCommit: { raw in
                    store.updateABigAmmoCount(raw)
                    return store.aBigAmmoCountText
                },
                unitPriceValue: store.aBigAmmoUnitPriceText,
                onUnitPriceCommit: { raw in
                    store.updateABigAmmoUnitPrice(raw)
                    return store.aBigAmmoUnitPriceText
                },
                countField: .aBigCount,
                priceField: .aBigPrice
            )

            CardInsetDivider()

            specialItemRow(
                label: "六套",
                unitSuffix: "套",
                enabled: $store.hasTier6Armor,
                countValue: store.tier6ArmorCountText,
                onCountCommit: { raw in
                    store.updateTier6ArmorCount(raw)
                    return store.tier6ArmorCountText
                },
                unitPriceValue: store.tier6ArmorUnitPriceText,
                onUnitPriceCommit: { raw in
                    store.updateTier6ArmorUnitPrice(raw)
                    return store.tier6ArmorUnitPriceText
                },
                countField: .tier6Count,
                priceField: .tier6Price
            )

            CardInsetDivider()

            specialItemRow(
                label: "红弹",
                unitSuffix: "组",
                enabled: $store.hasRedAmmo,
                countValue: store.redAmmoCountText,
                onCountCommit: { raw in
                    store.updateRedAmmoCount(raw)
                    return store.redAmmoCountText
                },
                unitPriceValue: store.redAmmoUnitPriceText,
                onUnitPriceCommit: { raw in
                    store.updateRedAmmoUnitPrice(raw)
                    return store.redAmmoUnitPriceText
                },
                countField: .redAmmoCount,
                priceField: .redAmmoPrice
            )
        }
    }

    private func specialItemRow(
        label: String,
        unitSuffix: String,
        enabled: Binding<Bool>,
        countValue: String,
        onCountCommit: @escaping (String) -> String,
        unitPriceValue: String,
        onUnitPriceCommit: @escaping (String) -> String,
        countField: Field,
        priceField: Field
    ) -> some View {
        let subtotal = HavocCalculator.calcSpecialItemSubtotal(
            enabled: enabled.wrappedValue,
            countText: countValue,
            unitPriceText: unitPriceValue
        )

        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(label)
                    .font(.body)
                    .foregroundStyle(.primary)

                if subtotal > 0 {
                    Text("+¥\(HavocCalculator.cleanString(subtotal))")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(.tint)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.12), in: Capsule())
                }

                Spacer()

                Toggle(label, isOn: enabled)
                    .labelsHidden()
                    .toggleStyle(.switch)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            SmoothAccordion(isExpanded: enabled.wrappedValue) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("数量")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            SanitizedTextField("可选", value: countValue, onCommitInput: onCountCommit)
                                .focused($focusedField, equals: countField)
                                #if os(iOS)
                                .keyboardType(.numberPad)
                                #endif
                            Text(unitSuffix)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(fieldInsetFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("每\(unitSuffix)价钱")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            SanitizedTextField("可选", value: unitPriceValue, onCommitInput: onUnitPriceCommit)
                                .focused($focusedField, equals: priceField)
                                #if os(iOS)
                                .keyboardType(.decimalPad)
                                #endif
                            Text("元")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(fieldInsetFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
    }

    // MARK: - Colors

    private var groupedBackgroundColor: Color {
        #if canImport(UIKit)
        Color(uiColor: .systemGroupedBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    private var fieldInsetFill: Color {
        #if canImport(UIKit)
        Color(uiColor: .tertiarySystemFill)
        #else
        Color.primary.opacity(0.06)
        #endif
    }
}
