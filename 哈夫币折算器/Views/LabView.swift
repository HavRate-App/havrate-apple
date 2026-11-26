import SwiftUI

struct LabView: View {
    @Bindable var store: HavocStore

    var body: some View {
        Form {
            Section {
                Toggle(
                    "自动检测哈夫币单位",
                    isOn: Binding(
                        get: { store.autoDetectCoinUnit },
                        set: { store.setAutoDetectCoinUnit($0) }
                    )
                )
            } footer: {
                Text("开启后允许输入 K / M / B 自动切换单位并隐藏字母；关闭时仅允许输入数字，手动选择单位。")
            }

            Section {
                Toggle(
                    "显示特殊金皮",
                    isOn: Binding(
                        get: { store.showSpecialGoldSkin },
                        set: { store.setShowSpecialGoldSkin($0) }
                    )
                )
            } footer: {
                Text("开启后在「进阶折算」中显示独立的特殊金皮选项，内置列表仅供参考，不一定完整。")
            }

            Section {
                Toggle(
                    "显示普通金皮",
                    isOn: Binding(
                        get: { store.showGoldSkin },
                        set: { store.setShowGoldSkin($0) }
                    )
                )
            } footer: {
                Text("开启后在「进阶折算」中显示独立的金皮选项，内置列表仅供参考，不一定完整。")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("实验室")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
