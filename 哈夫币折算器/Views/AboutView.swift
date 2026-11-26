import SwiftUI

struct AboutView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(iconTileBackground)
                            .frame(width: 80, height: 80)
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(
                                        Color.primary.opacity(colorScheme == .dark ? 0.14 : 0.08),
                                        lineWidth: 1
                                    )
                            }
                            .shadow(
                                color: Color.black.opacity(colorScheme == .dark ? 0.25 : 0.06),
                                radius: 8,
                                x: 0,
                                y: 3
                            )

                        HavocBrandLogo(fixedBrandColor: colorScheme == .light)
                            .frame(width: 44, height: 49)
                    }

                    Text("哈夫币折算器")
                        .font(.headline)

                    Text("当前版本 V\(AppInfo.versionName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section {
                NavigationLink {
                    ChangelogView()
                } label: {
                    Text("更新说明")
                }

                HStack {
                    Text("运行模式")
                    Spacer()
                    Text("纯本地离线")
                        .foregroundStyle(.secondary)
                }
            } footer: {
                VStack(spacing: 14) {
                    Text("所有折算均在本机离线完成，不联网、不收集任何个人数据。\n历史记录与偏好设置仅保存在本机。")
                        .multilineTextAlignment(.center)
                    Text("天空属于哈夫克！")
                        .font(.footnote)
                        .foregroundStyle(.secondary.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 14)
            }
        }
        #if os(iOS)
        .listStyle(.insetGrouped)
        .navigationBarTitleDisplayMode(.inline)
        #elseif os(macOS)
        .listStyle(.inset)
        #endif
        .navigationTitle("关于哈夫币折算器")
    }

    private var iconTileBackground: Color {
        #if canImport(UIKit)
        Color(uiColor: .secondarySystemGroupedBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }
}
