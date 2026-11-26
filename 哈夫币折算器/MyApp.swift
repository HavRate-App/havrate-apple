import SwiftUI

@main
struct MyApp: App {
    @State private var store = HavocStore()
    @State private var toastManager = ToastManager()

    var body: some Scene {
        WindowGroup("哈夫币折算器") {
            ContentView(store: store, toastManager: toastManager)
        }
        #if os(macOS)
        .defaultSize(width: 1020, height: 700)
        .windowToolbarStyle(.unified)
        .commands {
            CommandMenu("折算") {
                Button("纯币折算") {
                    store.macDestination = .pure
                }
                .keyboardShortcut("1", modifiers: .command)

                Button("进阶折算") {
                    store.macDestination = .advanced
                }
                .keyboardShortcut("2", modifiers: .command)

                Button("折算历史") {
                    store.macDestination = .history
                }
                .keyboardShortcut("3", modifiers: .command)

                Button("实验室") {
                    store.macDestination = .lab
                }
                .keyboardShortcut("4", modifiers: .command)

                Button("设置") {
                    store.macDestination = .settings
                }
                .keyboardShortcut("5", modifiers: .command)

                Divider()

                Button("复制当前结果") {
                    copyPrimaryResultForActivePage()
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(!hasValidActiveResult)

                Button("复制完整备注") {
                    copyFullRemarkForActivePage()
                }
                .keyboardShortcut("c", modifiers: [.command, .option])
                .disabled(!hasValidActiveResult)

                Button("重置当前页") {
                    resetActivePage()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(store.macDestination != .pure && store.macDestination != .advanced)
            }
        }
        #endif

        #if os(macOS)
        Settings {
            SettingsView(store: store, toastManager: toastManager)
                .frame(width: 560, height: 640)
                .preferredColorScheme(store.themeMode.preferredColorScheme)
                .overlay(alignment: .bottom) {
                    if let toast = toastManager.currentToast {
                        ToastBannerView(toast: toast) {
                            toastManager.dismiss()
                        }
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.32, dampingFraction: 0.85), value: toastManager.currentToast)
        }
        #endif
    }

    #if os(macOS)
    private var activeCalcState: CalcState? {
        switch store.macDestination {
        case .pure: store.pureCalcState
        case .advanced: store.advancedCalcState
        case .history, .lab, .settings: nil
        }
    }

    private var hasValidActiveResult: Bool {
        activeCalcState?.isValid ?? false
    }

    private func copyPrimaryResultForActivePage() {
        switch store.macDestination {
        case .pure:
            if case .valid(let rmbFormatted, let remark, _) = store.pureCalcState {
                ClipboardHelper.copy(rmbFormatted)
                store.recordHistory(rmbFormatted: rmbFormatted, remark: remark)
                toastManager.show(
                    store.autoSaveHistory ? "已复制金额并保存到折算历史" : "已复制金额到剪贴板"
                )
            }
        case .advanced:
            if case .valid(let rmbFormatted, let remark, _) = store.advancedCalcState {
                ClipboardHelper.copy(remark)
                store.recordHistory(rmbFormatted: rmbFormatted, remark: remark)
                toastManager.show(
                    store.autoSaveHistory ? "已复制备注并保存到折算历史" : "已复制备注到剪贴板"
                )
            }
        case .history, .lab, .settings:
            break
        }
    }

    private func copyFullRemarkForActivePage() {
        guard case .valid(let rmbFormatted, let remark, _) = activeCalcState else { return }
        ClipboardHelper.copy(remark)
        store.recordHistory(rmbFormatted: rmbFormatted, remark: remark)
        toastManager.show(
            store.autoSaveHistory ? "已复制备注并保存到折算历史" : "已复制备注到剪贴板"
        )
    }

    private func resetActivePage() {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            switch store.macDestination {
            case .pure:
                store.resetPure()
                toastManager.show("已重置纯币折算", systemImage: "arrow.counterclockwise")
            case .advanced:
                store.resetAdvanced()
                toastManager.show("已重置进阶折算", systemImage: "arrow.counterclockwise")
            case .history, .lab, .settings:
                break
            }
        }
    }
    #endif
}
