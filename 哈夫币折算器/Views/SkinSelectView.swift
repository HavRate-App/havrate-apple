import SwiftUI

struct SkinSelectSheet: View {
    @Bindable var store: HavocStore
    let category: SkinCategory

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var hasSkin: Bool {
        store.hasSkin(for: category)
    }

    private var selectedNames: [String] {
        store.selectedSkins(for: category)
    }

    private var selectedSet: Set<String> {
        Set(selectedNames)
    }

    private var filteredCatalog: [SkinCatalogItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return category.catalog }
        return category.catalog.filter { item in
            item.name.localizedCaseInsensitiveContains(query)
                || item.subtitle.localizedCaseInsensitiveContains(query)
                || (item.group?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    private var groupedOptions: [(group: String?, items: [SkinCatalogItem])] {
        var order: [String?] = []
        var map: [String?: [SkinCatalogItem]] = [:]
        for item in filteredCatalog {
            if map[item.group] == nil {
                order.append(item.group)
                map[item.group] = []
            }
            map[item.group]?.append(item)
        }
        return order.map { ($0, map[$0] ?? []) }
    }

    private var navigationTitleText: String {
        if selectedNames.isEmpty {
            category.selectTitle
        } else {
            "\(category.selectTitle)（\(selectedNames.count)）"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Section {
                        Toggle(
                            "拥有\(category.label)",
                            isOn: Binding(
                                get: { hasSkin },
                                set: { enabled in
                                    withAnimation(.snappy(duration: 0.2)) {
                                        store.setHasSkin(enabled, for: category)
                                    }
                                }
                            )
                        )
                        .toggleStyle(.switch)
                        .fontWeight(.medium)
                    } footer: {
                        Text(
                            hasSkin
                                ? (selectedNames.isEmpty
                                    ? "未勾选具体款式时，备注将显示为「\(category.label):有」。"
                                    : "已选：\(selectedNames.joined(separator: "、"))")
                                : "关闭状态备注将记为无；直接勾选下方皮肤也会自动开启。"
                        )
                    }
                }

                if filteredCatalog.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(Array(groupedOptions.enumerated()), id: \.offset) { _, section in
                        Section {
                            ForEach(section.items) { item in
                                let isSelected = hasSkin && selectedSet.contains(item.name)
                                Button {
                                    store.toggleSkin(item.name, in: category)
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                            .font(.title3)
                                            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary.opacity(0.45))

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.name)
                                                .font(.body.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            Text(item.subtitle)
                                                .font(.footnote)
                                                .foregroundStyle(.secondary)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.vertical, 2)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .listRowBackground(isSelected ? Color.accentColor.opacity(0.09) : nil)
                                .accessibilityAddTraits(isSelected ? .isSelected : [])
                            }
                        } header: {
                            if let groupTitle = section.group {
                                Text(groupTitle)
                            } else {
                                Text("内置皮肤列表")
                            }
                        }
                    }
                }
            }
            #if os(iOS)
            .listStyle(.insetGrouped)
            .navigationBarTitleDisplayMode(.inline)
            #elseif os(macOS)
            .listStyle(.inset)
            #endif
            .navigationTitle(navigationTitleText)
            .searchable(text: $searchText, prompt: "搜索皮肤或干员")
            .sensoryFeedback(.selection, trigger: selectedNames)
            .toolbar {
                if !selectedNames.isEmpty {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("清空") {
                            withAnimation(.snappy(duration: 0.2)) {
                                store.clearSkins(in: category)
                            }
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 460, idealWidth: 500, minHeight: 520, idealHeight: 580)
        #else
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        #endif
    }
}
