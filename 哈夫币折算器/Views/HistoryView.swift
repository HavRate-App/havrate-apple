import SwiftUI

struct HistoryView: View {
    @Bindable var store: HavocStore
    let toastManager: ToastManager

    @State private var searchText = ""
    @State private var showClearConfirmation = false
    @State private var copyFeedbackTrigger = 0

    private var filteredEntries: [HistoryEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return store.historyEntries }
        return store.historyEntries.filter { entry in
            entry.remark.localizedCaseInsensitiveContains(query)
                || entry.rmbFormatted.localizedCaseInsensitiveContains(query)
                || entry.timestampText.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        AdaptiveNavigationContainer {
            Group {
                if store.historyEntries.isEmpty {
                    ContentUnavailableView {
                        Label("暂无折算历史", systemImage: "clock.arrow.circlepath")
                    } description: {
                        Text(
                            store.autoSaveHistory
                                ? "在「纯币折算」或「进阶折算」点击复制后会自动保存"
                                : "当前已关闭自动保存历史，可在「设置」中重新开启"
                        )
                    }
                } else if filteredEntries.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    List {
                        Section {
                            ForEach(filteredEntries) { entry in
                                Button {
                                    copyRemark(entry)
                                } label: {
                                    HistoryEntryRow(entry: entry)
                                }
                                .buttonStyle(.plain)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button("删除", role: .destructive) {
                                        deleteEntry(entry)
                                    }
                                }
                                .contextMenu {
                                    Button {
                                        copyRemark(entry)
                                    } label: {
                                        Label("复制备注", systemImage: "doc.on.doc")
                                    }
                                    Button {
                                        copyAmount(entry)
                                    } label: {
                                        Label("仅复制金额", systemImage: "yensign")
                                    }
                                    ShareLink(item: entry.remark) {
                                        Label("分享备注", systemImage: "square.and.arrow.up")
                                    }
                                    Divider()
                                    Button(role: .destructive) {
                                        deleteEntry(entry)
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                            }
                        } footer: {
                            Text("轻点记录即可复制备注，左滑删除，长按查看更多操作。")
                        }
                    }
                    #if os(iOS)
                    .listStyle(.insetGrouped)
                    #elseif os(macOS)
                    .listStyle(.inset)
                    #endif
                }
            }
            .navigationTitle("折算历史")
            .searchable(text: $searchText, prompt: "搜索金额、比例或备注")
            .sensoryFeedback(.success, trigger: copyFeedbackTrigger)
            .toolbar {
                if !store.historyEntries.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button("清空", role: .destructive) {
                            showClearConfirmation = true
                        }
                    }
                }
            }
            .confirmationDialog(
                "清空折算历史",
                isPresented: $showClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("清空全部 \(store.historyEntries.count) 条记录", role: .destructive) {
                    withAnimation(.snappy(duration: 0.22)) {
                        store.clearHistory()
                    }
                    toastManager.show("已清空历史记录")
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("确定要清空全部折算历史吗？此操作不可撤销。")
            }
        }
    }

    private func copyRemark(_ entry: HistoryEntry) {
        ClipboardHelper.copy(entry.remark)
        copyFeedbackTrigger += 1
        toastManager.show("已复制备注到剪贴板")
    }

    private func copyAmount(_ entry: HistoryEntry) {
        ClipboardHelper.copy(entry.rmbFormatted)
        copyFeedbackTrigger += 1
        toastManager.show("已复制金额到剪贴板")
    }

    private func deleteEntry(_ entry: HistoryEntry) {
        withAnimation(.snappy(duration: 0.22)) {
            store.deleteHistoryEntry(id: entry.id)
        }
    }
}

private struct HistoryEntryRow: View {
    let entry: HistoryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("¥\(entry.rmbFormatted)")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.tint)

                Spacer(minLength: 8)

                Text(entry.timestampText)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                Image(systemName: "doc.on.doc")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Text(entry.remark)
                .font(.footnote)
                .foregroundStyle(.primary.opacity(0.88))
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
