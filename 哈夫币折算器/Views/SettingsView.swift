import SwiftUI

struct SettingsView: View {
    @Bindable var store: HavocStore
    let toastManager: ToastManager
    var showLabSection: Bool = true

    private enum Field: Hashable {
        case defaultRate
        case aBigPrice
        case tier6Price
        case redAmmoPrice
    }

    @FocusState private var focusedField: Field?
    @State private var showClearHistoryAlert = false
    @State private var showResetDefaultsAlert = false

    var body: some View {
        NavigationStack {
            Form {
                startupAndDefaultsSection
                conversionAndRemarkSection
                appearanceSection
                dataSection
                if showLabSection {
                    labSection
                }
                aboutSection
            }
            .formStyle(.grouped)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("设置")
            #if os(iOS)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        focusedField = nil
                    }
                    .fontWeight(.semibold)
                }
            }
            #endif
            .alert("清空折算历史", isPresented: $showClearHistoryAlert) {
                Button("取消", role: .cancel) {}
                Button("清空", role: .destructive) {
                    store.clearHistory()
                    toastManager.show("已清空折算历史")
                }
            } message: {
                Text("确定要清空全部 \(store.historyEntries.count) 条折算历史吗？此操作不可撤销。")
            }
            .alert("恢复默认设置", isPresented: $showResetDefaultsAlert) {
                Button("取消", role: .cancel) {}
                Button("确定") {
                    focusedField = nil
                    store.resetDefaultSettings()
                    toastManager.show("已恢复默认设置")
                }
            } message: {
                Text("将「设置」中的所有偏好恢复为默认值，不影响已保存的折算历史和实验室开关。")
            }
        }
    }

    // MARK: - 启动与默认

    private var startupAndDefaultsSection: some View {
        Section("启动与默认") {
            VStack(alignment: .leading, spacing: 8) {
                Text("默认启动页")
                    .font(.body.weight(.medium))
                Text("选择打开应用时默认进入的折算页面。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("默认启动页", selection: Binding(
                    get: { store.startPage },
                    set: { store.setStartPage($0) }
                )) {
                    ForEach(StartPageOption.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.startPage)
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("默认折算比例")
                        .font(.body.weight(.medium))
                    Spacer()
                    if !store.defaultRateText.isEmpty {
                        Button("清除") {
                            focusedField = nil
                            store.setDefaultRate("")
                        }
                        .font(.footnote)
                        .buttonStyle(.borderless)
                    }
                }
                Text("启动应用或点击「重置」时自动填入，留空则不预设。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 6) {
                    Text("1 :")
                        .foregroundStyle(.secondary)
                    SanitizedTextField(
                        "例如 53",
                        value: store.defaultRateText
                    ) { raw in
                        store.setDefaultRate(raw)
                        return store.defaultRateText
                    }
                    .focused($focusedField, equals: .defaultRate)
                    .submitLabel(.done)
                    .onSubmit { focusedField = nil }
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                    Text("万")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(fieldInsetFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay {
                    if store.isDefaultRateInvalid {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.red, lineWidth: 1)
                    }
                }

                if store.isDefaultRateInvalid {
                    Text("比例必须大于 0")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 8) {
                Text("默认哈夫币单位")
                    .font(.body.weight(.medium))
                Text("启动应用或点击「重置」时默认选中的单位。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("默认哈夫币单位", selection: Binding(
                    get: { store.defaultCoinUnit },
                    set: { store.setDefaultCoinUnit($0) }
                )) {
                    ForEach(CoinUnit.allCases) { unit in
                        Text(unit.buttonLabel).tag(unit)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.defaultCoinUnit)
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 10) {
                Text("特殊物品默认单价")
                    .font(.body.weight(.medium))
                Text("开启「进阶折算」中的特殊物品或点击「重置」时自动填入，留空则不预设。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                defaultPriceInputRow(
                    title: "A大子弹",
                    placeholder: "例如 0.5",
                    suffix: "元/发",
                    value: store.defaultABigAmmoPriceText,
                    onCommit: { raw in
                        store.setDefaultABigAmmoPrice(raw)
                        return store.defaultABigAmmoPriceText
                    },
                    field: .aBigPrice,
                    nextField: .tier6Price
                )

                defaultPriceInputRow(
                    title: "六套",
                    placeholder: "例如 2",
                    suffix: "元/套",
                    value: store.defaultTier6ArmorPriceText,
                    onCommit: { raw in
                        store.setDefaultTier6ArmorPrice(raw)
                        return store.defaultTier6ArmorPriceText
                    },
                    field: .tier6Price,
                    nextField: .redAmmoPrice
                )

                defaultPriceInputRow(
                    title: "红弹",
                    placeholder: "留空不预设",
                    suffix: "元/组",
                    value: store.defaultRedAmmoPriceText,
                    onCommit: { raw in
                        store.setDefaultRedAmmoPrice(raw)
                        return store.defaultRedAmmoPriceText
                    },
                    field: .redAmmoPrice,
                    nextField: nil
                )
            }
            .padding(.vertical, 4)
        }
    }

    private func defaultPriceInputRow(
        title: String,
        placeholder: String,
        suffix: String,
        value: String,
        onCommit: @escaping (String) -> String,
        field: Field,
        nextField: Field?
    ) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.subheadline)
                .frame(width: 64, alignment: .leading)
            SanitizedTextField(placeholder, value: value, onCommitInput: onCommit)
                .multilineTextAlignment(.trailing)
                .focused($focusedField, equals: field)
                .submitLabel(nextField == nil ? .done : .next)
                .onSubmit { focusedField = nextField }
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
            Text(suffix)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(fieldInsetFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: - 折算与备注

    private var conversionAndRemarkSection: some View {
        Section("折算与备注") {
            VStack(alignment: .leading, spacing: 10) {
                Text("金额精度与取整")
                    .font(.body.weight(.medium))

                Text("小数位数")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("小数位数", selection: Binding(
                    get: { store.amountPrecision },
                    set: { store.setAmountPrecision($0) }
                )) {
                    ForEach(AmountPrecision.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.amountPrecision)

                Text("取整方式")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Picker("取整方式", selection: Binding(
                    get: { store.amountRounding },
                    set: { store.setAmountRounding($0) }
                )) {
                    ForEach(AmountRounding.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.amountRounding)

                if case .valid(let rmbFormatted, _, _) = store.settingsSampleCalcState {
                    Text("示例（53.05M 按 1:53）：¥\(rmbFormatted)")
                        .font(.caption.weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(.tint)
                }
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 10) {
                Text("备注分隔符")
                    .font(.body.weight(.medium))
                Text("调整复制备注时各段信息之间的连接方式。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Picker("备注分隔符", selection: Binding(
                    get: { store.remarkSeparator },
                    set: { store.setRemarkSeparator($0) }
                )) {
                    ForEach(RemarkSeparator.allCases) { option in
                        Text(option.label).tag(option)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.remarkSeparator)

                if case .valid(_, let remark, _) = store.settingsSampleCalcState {
                    Text(remark)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(fieldInsetFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 4) {
                Toggle(
                    "备注附带特殊物品单价",
                    isOn: Binding(
                        get: { store.includeSpecialItemPriceInRemark },
                        set: { store.setIncludeSpecialItemPriceInRemark($0) }
                    )
                )
                Text("开启后备注显示单价（如 A大子弹:10发(0.5元/发)）；关闭后仅显示数量。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 2)
        }
    }

    // MARK: - 外观与显示

    private var appearanceSection: some View {
        Section("外观与显示") {
            VStack(alignment: .leading, spacing: 8) {
                Text("主题模式")
                    .font(.body.weight(.medium))
                Picker("主题模式", selection: Binding(
                    get: { store.themeMode },
                    set: { store.setThemeMode($0) }
                )) {
                    ForEach(ThemeMode.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.themeMode)
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 10) {
                Text("进阶折算默认展开层")
                    .font(.body.weight(.medium))
                Text("控制启动或重置「进阶折算」时各层级的默认显示状态。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)],
                    spacing: 8
                ) {
                    layerChip(
                        title: "红皮&刀皮",
                        selected: store.defaultShowSkinsLayer
                    ) {
                        store.setDefaultShowSkinsLayer(!store.defaultShowSkinsLayer)
                    }
                    layerChip(
                        title: "保险",
                        selected: store.defaultShowSafeBoxLayer
                    ) {
                        store.setDefaultShowSafeBoxLayer(!store.defaultShowSafeBoxLayer)
                    }
                    layerChip(
                        title: "特勤处",
                        selected: store.defaultShowBaseLayer
                    ) {
                        store.setDefaultShowBaseLayer(!store.defaultShowBaseLayer)
                    }
                    layerChip(
                        title: "特殊物品",
                        selected: store.defaultShowSpecialItemsLayer
                    ) {
                        store.setDefaultShowSpecialItemsLayer(!store.defaultShowSpecialItemsLayer)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func layerChip(
        title: String,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.2)) {
                action()
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.subheadline)
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
            }
            .foregroundStyle(selected ? Color.accentColor : Color.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .padding(.horizontal, 10)
            .background(
                selected ? Color.accentColor.opacity(0.14) : fieldInsetFill,
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(
                        selected ? Color.accentColor.opacity(0.55) : Color.clear,
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - 数据

    private var dataSection: some View {
        Section("数据") {
            VStack(alignment: .leading, spacing: 4) {
                Toggle(
                    "复制时自动保存历史",
                    isOn: Binding(
                        get: { store.autoSaveHistory },
                        set: { store.setAutoSaveHistory($0) }
                    )
                )
                Text("关闭后点击复制仅写入剪贴板，不会记录到「折算历史」。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 2)

            VStack(alignment: .leading, spacing: 8) {
                Text("历史保留上限")
                    .font(.body.weight(.medium))
                Picker("历史保留上限", selection: Binding(
                    get: { store.historyLimit },
                    set: { store.setHistoryLimit($0) }
                )) {
                    ForEach(HavocStore.historyLimitOptions, id: \.self) { limit in
                        Text("\(limit)条").tag(limit)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: store.historyLimit)
            }
            .padding(.vertical, 4)

            Button(role: .destructive) {
                showClearHistoryAlert = true
            } label: {
                HStack {
                    Text(
                        store.historyEntries.isEmpty
                            ? "清空历史"
                            : "清空历史 (\(store.historyEntries.count))"
                    )
                    Spacer()
                }
            }
            .disabled(store.historyEntries.isEmpty)

            Button {
                showResetDefaultsAlert = true
            } label: {
                HStack {
                    Text("恢复默认设置")
                    Spacer()
                }
            }
        }
    }

    // MARK: - 实验室

    private var labSection: some View {
        Section("实验性功能") {
            NavigationLink {
                LabView(store: store)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "flask.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("实验室")
                            .font(.body.weight(.medium))
                            .foregroundStyle(.primary)
                        Text("自动识别单位与实验性皮肤分类")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if store.activeLabFeatureCount > 0 {
                        Text("已开 \(store.activeLabFeatureCount) 项")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.tint)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - 关于

    private var aboutSection: some View {
        Section("关于") {
            NavigationLink {
                AboutView()
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 12) {
                        HavocBrandLogo()
                            .frame(width: 30, height: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("哈夫币折算器")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text("版本 V\(AppInfo.versionName) · 本地版")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Text("点击查看更新说明与离线隐私说明")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
    }

    private var fieldInsetFill: Color {
        #if canImport(UIKit)
        Color(uiColor: .tertiarySystemFill)
        #else
        Color.primary.opacity(0.06)
        #endif
    }
}
