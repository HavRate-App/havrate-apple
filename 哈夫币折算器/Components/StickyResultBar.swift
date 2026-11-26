import SwiftUI

struct StickyResultBar: View {
    let calcState: CalcState
    let isKeyboardActive: Bool
    let onCopyRemark: (_ rmbFormatted: String, _ remark: String) -> Void
    let onCopyAmount: (_ rmbFormatted: String, _ remark: String) -> Void

    @State private var isRemarkExpanded = false
    @State private var copyFeedbackTrigger = 0

    private var amountText: String {
        switch calcState {
        case .valid(let rmbFormatted, _, _):
            "¥\(rmbFormatted)"
        case .incomplete, .error:
            "¥--"
        }
    }

    private var validPayload: (rmbFormatted: String, remark: String, breakdownText: String?)? {
        if case .valid(let rmb, let remark, let breakdown) = calcState {
            return (rmb, remark, breakdown)
        }
        return nil
    }

    private var subtitleText: String {
        switch calcState {
        case .valid(_, let remark, let breakdownText):
            if let breakdownText, !breakdownText.isEmpty {
                return breakdownText
            }
            return remark.replacingOccurrences(of: "\n", with: " · ")
        case .incomplete:
            return "请输入哈夫币数量与比例后生成备注"
        case .error(let message):
            return message
        }
    }

    private var isError: Bool {
        if case .error = calcState { return true }
        return false
    }

    var body: some View {
        VStack(spacing: 0) {
            SmoothAccordion(isExpanded: isRemarkExpanded && !isKeyboardActive) {
                if let payload = validPayload {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("备注预览")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Button {
                                copyFeedbackTrigger += 1
                                onCopyAmount(payload.rmbFormatted, payload.remark)
                            } label: {
                                Text("仅复制金额")
                                    .font(.caption.weight(.medium))
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.tint)
                        }

                        let isMultiLine = payload.remark.contains("\n")
                        Group {
                            if isMultiLine {
                                ScrollView {
                                    Text(payload.remark)
                                        .font(.footnote)
                                        .foregroundStyle(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .textSelection(.enabled)
                                }
                                .frame(maxHeight: 100)
                            } else {
                                Text(payload.remark)
                                    .font(.footnote)
                                    .foregroundStyle(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .textSelection(.enabled)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(remarkBoxColor, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 6)
                }
            }

            HStack(spacing: 12) {
                Button {
                    guard validPayload != nil else { return }
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
                        isRemarkExpanded.toggle()
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text(amountText)
                                .font(.system(.title2, design: .rounded).weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(calcState.isValid ? Color.accentColor : Color.secondary.opacity(0.55))
                                .contentTransition(.numericText())
                                .animation(.snappy(duration: 0.2), value: amountText)

                            if validPayload != nil && !isKeyboardActive {
                                Image(systemName: "chevron.up")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .rotationEffect(.degrees(isRemarkExpanded ? 180 : 0))
                            }
                        }

                        Text(subtitleText)
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(isError ? Color.red : Color.secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if let payload = validPayload {
                    ShareLink(item: payload.remark) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.body.weight(.medium))
                            .frame(width: 36, height: 36)
                            .background(Color.accentColor.opacity(0.12), in: Circle())
                    }
                    .accessibilityLabel("分享备注")
                }

                Button {
                    if let payload = validPayload {
                        copyFeedbackTrigger += 1
                        onCopyRemark(payload.rmbFormatted, payload.remark)
                    }
                } label: {
                    Label("复制备注", systemImage: "doc.on.doc")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 4)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.regular)
                .disabled(!calcState.isValid)
                .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Divider()
        }
        .onChange(of: calcState.isValid) { _, isValid in
            if !isValid && isRemarkExpanded {
                isRemarkExpanded = false
            }
        }
        .onChange(of: isKeyboardActive) { _, active in
            if active && isRemarkExpanded {
                isRemarkExpanded = false
            }
        }
    }

    private var remarkBoxColor: Color {
        #if canImport(UIKit)
        Color(uiColor: .secondarySystemGroupedBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }
}

struct WideResultPanel: View {
    let calcState: CalcState
    let onCopyRemark: (_ rmbFormatted: String, _ remark: String) -> Void
    let onCopyAmount: (_ rmbFormatted: String, _ remark: String) -> Void

    @State private var copyFeedbackTrigger = 0
    @ScaledMetric(relativeTo: .largeTitle) private var heroAmountSize: CGFloat = 44
    @Environment(\.colorScheme) private var colorScheme

    private var validPayload: (rmbFormatted: String, remark: String, breakdownText: String?)? {
        if case .valid(let rmb, let remark, let breakdown) = calcState {
            return (rmb, remark, breakdown)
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

    private var remarkDisplay: String {
        switch calcState {
        case .valid(_, let remark, _):
            remark
        case .incomplete:
            "请输入哈夫币数量与比例后生成备注"
        case .error(let message):
            message
        }
    }

    private var isError: Bool {
        if case .error = calcState { return true }
        return false
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("实时折算结果")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(amountText)
                        .font(.system(size: heroAmountSize, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(calcState.isValid ? Color.accentColor : Color.secondary.opacity(0.45))
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                        .contentTransition(.numericText())
                        .animation(.snappy(duration: 0.2), value: amountText)

                    if let breakdown = validPayload?.breakdownText, !breakdown.isEmpty {
                        Text(breakdown)
                            .font(.footnote.weight(.medium))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("结构化备注")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(remarkDisplay)
                        .font(.footnote)
                        .foregroundStyle(isError ? Color.red : (validPayload == nil ? Color.secondary : Color.primary))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            remarkSurfaceColor,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                }

                VStack(spacing: 10) {
                    Button {
                        if let payload = validPayload {
                            copyFeedbackTrigger += 1
                            onCopyRemark(payload.rmbFormatted, payload.remark)
                        }
                    } label: {
                        Label("复制备注", systemImage: "doc.on.doc")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .disabled(validPayload == nil)
                    .sensoryFeedback(.success, trigger: copyFeedbackTrigger)

                    if let payload = validPayload {
                        HStack(spacing: 10) {
                            Button {
                                copyFeedbackTrigger += 1
                                onCopyAmount(payload.rmbFormatted, payload.remark)
                            } label: {
                                Label("仅复制金额", systemImage: "yensign")
                                    .font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .buttonBorderShape(.capsule)
                            .controlSize(.regular)

                            ShareLink(item: payload.remark) {
                                Label("分享", systemImage: "square.and.arrow.up")
                                    .font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .buttonBorderShape(.capsule)
                            .controlSize(.regular)
                        }
                        .transition(.opacity)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                cardBackgroundColor,
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(
                        Color.accentColor.opacity(colorScheme == .dark ? 0.24 : 0.14),
                        lineWidth: 1
                    )
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .animation(.snappy(duration: 0.22), value: validPayload != nil)
    }

    private var cardBackgroundColor: Color {
        #if canImport(UIKit)
        Color(uiColor: .secondarySystemGroupedBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }

    private var remarkSurfaceColor: Color {
        #if canImport(UIKit)
        Color(uiColor: .tertiarySystemFill)
        #else
        Color.primary.opacity(0.06)
        #endif
    }
}
