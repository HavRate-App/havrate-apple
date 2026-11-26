import SwiftUI

struct QuickLevelMenuSelector: View {
    let title: String
    let subtitle: String?
    let primaryOptions: [Int]
    let secondaryOptions: [Int]
    let secondaryLabel: String
    let unitSuffix: String
    let selected: Int
    let onSelect: (Int) -> Void

    @Environment(\.colorScheme) private var colorScheme

    private var isSecondarySelected: Bool {
        secondaryOptions.contains(selected)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(title)
                    .font(.body)
                    .foregroundStyle(.primary)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Text("\(selected)\(unitSuffix)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(.tint)
            }

            HStack(spacing: 6) {
                HStack(spacing: 3) {
                    ForEach(primaryOptions, id: \.self) { value in
                        let isSelected = selected == value
                        Button {
                            withAnimation(.snappy(duration: 0.2)) {
                                onSelect(value)
                            }
                        } label: {
                            Text("\(value)\(unitSuffix)")
                                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                                .foregroundStyle(isSelected ? Color.white : Color.primary)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, minHeight: 34)
                                .background {
                                    if isSelected {
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .fill(Color.accentColor)
                                            .shadow(
                                                color: Color.black.opacity(colorScheme == .dark ? 0.24 : 0.10),
                                                radius: 2,
                                                x: 0,
                                                y: 1
                                            )
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(3)
                .background(
                    trackFillColor,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

                Menu {
                    ForEach(secondaryOptions, id: \.self) { value in
                        Button {
                            withAnimation(.snappy(duration: 0.2)) {
                                onSelect(value)
                            }
                        } label: {
                            if selected == value {
                                Label("\(value)\(unitSuffix)", systemImage: "checkmark")
                            } else {
                                Text("\(value)\(unitSuffix)")
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(isSecondarySelected ? "\(selected)\(unitSuffix)" : secondaryLabel)
                            .font(.subheadline.weight(isSecondarySelected ? .semibold : .medium))
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundStyle(isSecondarySelected ? Color.white : Color.accentColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        isSecondarySelected ? Color.accentColor : Color.accentColor.opacity(colorScheme == .dark ? 0.18 : 0.11),
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                }
                #if os(macOS)
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                #endif
                .accessibilityLabel("选择\(secondaryLabel)")
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var trackFillColor: Color {
        Color.primary.opacity(colorScheme == .dark ? 0.10 : 0.06)
    }
}
