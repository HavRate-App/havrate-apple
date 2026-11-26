import SwiftUI

struct PureConvertView: View {
    @Bindable var store: HavocStore
    let toastManager: ToastManager

    private enum Field: Hashable {
        case coin
        case rate
    }

    @FocusState private var focusedField: Field?
    @State private var copyFeedbackTrigger = 0
    @State private var resetFeedbackTrigger = 0
    @ScaledMetric(relativeTo: .largeTitle) private var compactAmountSize: CGFloat = 48
    @ScaledMetric(relativeTo: .largeTitle) private var editingAmountSize: CGFloat = 40
    @ScaledMetric(relativeTo: .largeTitle) private var wideAmountSize: CGFloat = 54
    @Environment(\.colorScheme) private var colorScheme
    #if os(iOS) || os(visionOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    private var isEditing: Bool {
        focusedField != nil
    }

    private var validPayload: (rmbFormatted: String, remark: String)? {
        if case .valid(let rmbFormatted, let remark, _) = store.pureCalcState {
            return (rmbFormatted, remark)
        }
        return nil
    }

    private var amountText: String {
        if let validPayload {
            "¥\(validPayload.rmbFormatted)"
        } else {
            "¥--"
        }
    }

    private var coinPlaceholder: String {
        if store.autoDetectCoinUnit && store.pureCoinUnit == .none {
            "输入哈夫币数量（如 53M）"
        } else {
            "输入哈夫币数量（\(store.pureCoinUnit.placeholder)）"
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
                ScrollView {
                    Group {
                        if isWide {
                            wideTwoColumnLayout
                                .frame(minHeight: max(proxy.size.height - 40, 0))
                        } else {
                            compactPortraitLayout
                        }
                    }
                    .background {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                focusedField = nil
                            }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .background(groupedBackgroundColor.ignoresSafeArea())
            #if os(macOS)
            .navigationTitle("纯币折算")
            #endif
            #if os(iOS)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if focusedField == .coin {
                        Button("下一项") {
                            focusedField = .rate
                        }
                    } else if focusedField == .rate {
                        Button("上一项") {
                            focusedField = .coin
                        }
                    }
                    Spacer()
                    Button("完成") {
                        focusedField = nil
                    }
                    .fontWeight(.semibold)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
    }

    // MARK: - Compact (iPhone / Narrow Split View)

    private var compactPortraitLayout: some View {
        VStack(spacing: 0) {
            Spacer(minLength: isEditing ? 16 : 52)

            HavocBrandLogo()
                .frame(
                    width: isEditing ? 40 : 56,
                    height: isEditing ? 44 : 62
                )

            Text("欢迎")
                .font((isEditing ? Font.title3 : Font.title).weight(.semibold))
                .foregroundStyle(.primary)
                .padding(.top, isEditing ? 8 : 12)

            if !isEditing {
                Text("现金不够使？在这算算吧！")
                    .font(.subheadline)
                    .italic()
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
                    .transition(.opacity)
            }

            inputControlsGroup
                .padding(.top, isEditing ? 20 : 32)

            amountReadoutSection(fontSize: isEditing ? editingAmountSize : compactAmountSize)
                .padding(.top, isEditing ? 20 : 32)

            actionButtonsRow
                .padding(.top, isEditing ? 20 : 28)
                .padding(.bottom, 28)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.88), value: isEditing)
        .animation(.snappy(duration: 0.22), value: validPayload != nil)
        .padding(.horizontal, 20)
        .frame(maxWidth: 520)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Wide (iPad / Mac Two-Column)

    private var wideTwoColumnLayout: some View {
        HStack(alignment: .center, spacing: 32) {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 14) {
                    HavocBrandLogo()
                        .frame(width: 44, height: 48)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("纯币折算")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.primary)
                        Text("现金不够使？在这算算吧！")
                            .font(.subheadline)
                            .italic()
                            .foregroundStyle(.secondary)
                    }
                }

                inputControlsGroup
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 20) {
                Text("折算金额")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                amountReadoutSection(fontSize: wideAmountSize)

                if let payload = validPayload {
                    Text(payload.remark)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .textSelection(.enabled)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Color.primary.opacity(colorScheme == .dark ? 0.08 : 0.05),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                        .transition(.opacity)
                }

                actionButtonsRow
            }
            .padding(28)
            .frame(maxWidth: .infinity)
            .background(inputSurfaceColor, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(
                        Color.accentColor.opacity(colorScheme == .dark ? 0.24 : 0.14),
                        lineWidth: 1
                    )
            }
        }
        .animation(.snappy(duration: 0.22), value: validPayload != nil)
        .padding(.horizontal, 32)
        .padding(.vertical, 20)
        .frame(maxWidth: 940)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Shared Subviews

    private var inputControlsGroup: some View {
        VStack(spacing: 14) {
            coinInputField

            Picker("哈夫币单位", selection: Binding(
                get: { store.pureCoinUnit },
                set: { store.selectPureCoinUnit($0) }
            )) {
                ForEach(CoinUnit.allCases) { unit in
                    Text(unit.buttonLabel).tag(unit)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .sensoryFeedback(.selection, trigger: store.pureCoinUnit)

            rateInputField
        }
    }

    private func amountReadoutSection(fontSize: CGFloat) -> some View {
        VStack(spacing: 6) {
            Text(amountText)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(
                    store.pureCalcState.isValid
                        ? Color.accentColor
                        : Color.secondary.opacity(0.45)
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
                .animation(.snappy(duration: 0.2), value: amountText)
                .contextMenu {
                    if let payload = validPayload {
                        Button {
                            copyAmount(payload)
                        } label: {
                            Label("复制金额", systemImage: "yensign")
                        }
                        Button {
                            copyRemark(payload)
                        } label: {
                            Label("复制完整备注", systemImage: "doc.on.doc")
                        }
                        ShareLink(item: payload.remark) {
                            Label("分享备注", systemImage: "square.and.arrow.up")
                        }
                    }
                }

            if case .error(let message) = store.pureCalcState {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    private var actionButtonsRow: some View {
        HStack(spacing: 12) {
            Button {
                if let payload = validPayload {
                    copyAmount(payload)
                }
            } label: {
                Label("复制金额", systemImage: "doc.on.doc")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .disabled(validPayload == nil)
            .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
            .contextMenu {
                if let payload = validPayload {
                    Button {
                        copyRemark(payload)
                    } label: {
                        Label("复制完整备注", systemImage: "text.quote")
                    }
                    ShareLink(item: payload.remark) {
                        Label("分享备注", systemImage: "square.and.arrow.up")
                    }
                }
            }

            Button {
                focusedField = nil
                resetFeedbackTrigger += 1
                withAnimation(.snappy(duration: 0.24)) {
                    store.resetPure()
                }
            } label: {
                Text("重置")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .sensoryFeedback(.selection, trigger: resetFeedbackTrigger)

            if let payload = validPayload {
                ShareLink(item: payload.remark) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(Color.accentColor.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("分享备注")
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private func copyAmount(_ payload: (rmbFormatted: String, remark: String)) {
        focusedField = nil
        ClipboardHelper.copy(payload.rmbFormatted)
        store.recordHistory(rmbFormatted: payload.rmbFormatted, remark: payload.remark)
        copyFeedbackTrigger += 1
        toastManager.show(
            store.autoSaveHistory
                ? "已复制金额并保存到折算历史"
                : "已复制金额到剪贴板"
        )
    }

    private func copyRemark(_ payload: (rmbFormatted: String, remark: String)) {
        focusedField = nil
        ClipboardHelper.copy(payload.remark)
        store.recordHistory(rmbFormatted: payload.rmbFormatted, remark: payload.remark)
        copyFeedbackTrigger += 1
        toastManager.show(
            store.autoSaveHistory
                ? "已复制备注并保存到折算历史"
                : "已复制备注到剪贴板"
        )
    }

    private var coinInputField: some View {
        let isFocused = focusedField == .coin
        return HStack(spacing: 10) {
            SanitizedTextField(
                coinPlaceholder,
                value: store.pureCoinText
            ) { raw in
                store.updatePureCoinInput(raw)
                return store.pureCoinText
            }
            .font(.body)
            .focused($focusedField, equals: .coin)
            .submitLabel(.next)
            .onSubmit {
                focusedField = .rate
            }
            #if os(iOS)
            .keyboardType(store.autoDetectCoinUnit ? .asciiCapable : .decimalPad)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            #endif

            if !store.pureCoinText.isEmpty {
                Button {
                    store.updatePureCoinInput("")
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                        .padding(6)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清空哈夫币数量")
            }

            if !store.pureCoinUnit.suffix.isEmpty {
                FlashingUnitSuffix(
                    text: store.pureCoinUnit.suffix,
                    flashTrigger: store.pureUnitFlashTrigger
                )
                .font(.body)
            }
        }
        .padding(.horizontal, 20)
        .frame(minHeight: 54)
        .background(inputSurfaceColor, in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(
                    isFocused ? Color.accentColor : Color.primary.opacity(colorScheme == .dark ? 0.16 : 0.10),
                    lineWidth: isFocused ? 1.5 : 1
                )
        }
        .animation(.easeInOut(duration: 0.15), value: isFocused)
    }

    private var rateInputField: some View {
        let isFocused = focusedField == .rate
        let isError = store.isPureRateInvalid
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("1 :")
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)

                SanitizedTextField(
                    "比例（如 53）",
                    value: store.pureRateText
                ) { raw in
                    store.updatePureRate(raw)
                    return store.pureRateText
                }
                .font(.body)
                .focused($focusedField, equals: .rate)
                .submitLabel(.done)
                .onSubmit {
                    focusedField = nil
                }
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif

                if !store.pureRateText.isEmpty {
                    Button {
                        store.updatePureRate("")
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
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 54)
            .background(inputSurfaceColor, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(
                        isError
                            ? Color.red
                            : (isFocused ? Color.accentColor : Color.primary.opacity(colorScheme == .dark ? 0.16 : 0.10)),
                        lineWidth: (isFocused || isError) ? 1.5 : 1
                    )
            }
            .animation(.easeInOut(duration: 0.15), value: isFocused)

            if isError {
                Text("比例必须大于 0")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 16)
            }
        }
    }

    private var groupedBackgroundColor: Color {
        #if canImport(UIKit)
        Color(uiColor: .systemGroupedBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    private var inputSurfaceColor: Color {
        #if canImport(UIKit)
        Color(uiColor: .secondarySystemGroupedBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }
}
