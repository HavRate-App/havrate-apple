import SwiftUI

struct ContentView: View {
    @Bindable var store: HavocStore
    let toastManager: ToastManager

    var body: some View {
        #if os(macOS)
        macOSLayout
            .frame(minWidth: 780, minHeight: 540)
            .preferredColorScheme(store.themeMode.preferredColorScheme)
            .overlay(alignment: .bottom) {
                if let toast = toastManager.currentToast {
                    ToastBannerView(toast: toast) {
                        toastManager.dismiss()
                    }
                    .padding(.bottom, 18)
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.32, dampingFraction: 0.85), value: toastManager.currentToast)
        #else
        iOSLayout
            .preferredColorScheme(store.themeMode.preferredColorScheme)
            .overlay(alignment: .top) {
                if let toast = toastManager.currentToast {
                    ToastBannerView(toast: toast) {
                        toastManager.dismiss()
                    }
                    .padding(.top, 2)
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.32, dampingFraction: 0.85), value: toastManager.currentToast)
        #endif
    }

    #if os(macOS)
    private var macOSLayout: some View {
        NavigationSplitView {
            List(
                selection: Binding<MacSidebarDestination?>(
                    get: { store.macDestination },
                    set: { if let target = $0 { store.macDestination = target } }
                )
            ) {
                Section("折算") {
                    sidebarItem(.pure)
                    sidebarItem(.advanced)
                    sidebarItem(.history, badge: store.historyEntries.count)
                }

                Section("偏好") {
                    sidebarItem(.lab, badge: store.activeLabFeatureCount)
                    sidebarItem(.settings)
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 190, ideal: 215, max: 260)
        } detail: {
            switch store.macDestination {
            case .pure:
                PureConvertView(store: store, toastManager: toastManager)
            case .advanced:
                AdvancedConvertView(store: store, toastManager: toastManager)
            case .history:
                HistoryView(store: store, toastManager: toastManager)
            case .lab:
                LabView(store: store)
            case .settings:
                SettingsView(
                    store: store,
                    toastManager: toastManager,
                    showLabSection: false
                )
            }
        }
    }

    private func sidebarItem(
        _ destination: MacSidebarDestination,
        badge: Int = 0
    ) -> some View {
        Label(destination.title, systemImage: destination.systemImage)
            .badge(badge)
            .tag(destination)
    }
    #else
    private var iOSLayout: some View {
        TabView(selection: $store.selectedTab) {
            PureConvertView(store: store, toastManager: toastManager)
                .tabItem {
                    Label("纯币", systemImage: "yensign.circle")
                }
                .tag(AppTab.pure)

            AdvancedConvertView(store: store, toastManager: toastManager)
                .tabItem {
                    Label("进阶", systemImage: "arrow.left.arrow.right")
                }
                .tag(AppTab.advanced)

            HistoryView(store: store, toastManager: toastManager)
                .tabItem {
                    Label("历史", systemImage: "clock.arrow.circlepath")
                }
                .badge(store.historyEntries.count)
                .tag(AppTab.history)

            SettingsView(store: store, toastManager: toastManager)
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
                .tag(AppTab.settings)
        }
    }
    #endif
}

#Preview {
    ContentView(store: HavocStore(), toastManager: ToastManager())
}
