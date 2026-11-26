import SwiftUI

struct ChangelogView: View {
    private let highlights: [(title: String, description: String)] = [
        ("纯币折算", "居中极简布局，键盘弹起自动收紧视野，支持 无 / K / M / B 单位切换、动态单位闪烁与快捷复制/分享。"),
        ("进阶折算与常驻结果栏", "底部毛玻璃结果栏实时展示总价与明细，支持点击展开预览备注；皮肤改为可搜索的模态弹窗选择，保险与特勤处支持单行快捷菜单，折叠动画丝滑流畅。"),
        ("特殊物品计价", "支持 A大子弹、六套、红弹 数量与单价录入，标题栏实时展示小计徽章并自动累加至总价。"),
        ("遵循 Apple 设计规范", "采用 4 标签底部导航、原生手势与模态交互、等宽数字排版、可搜索折算历史与上下文菜单，并完整支持浅色/深色/跟随系统主题与触觉反馈。")
    ]

    var body: some View {
        List {
            Section {
                HStack {
                    Text("版本 V\(AppInfo.versionName)")
                        .font(.headline)
                    Spacer()
                    Text("当前版本")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.tint)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.accentColor.opacity(0.14), in: Capsule())
                }

                ForEach(highlights, id: \.title) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("• \(item.title)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text(item.description)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.leading, 12)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        #if os(iOS)
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .navigationTitle("更新说明")
    }
}
