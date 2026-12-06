import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
#if DEBUG
    internal let inspection = Inspection<Self>()
#endif

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                SectionCard(title: "Data status") {
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        dataRow(title: "Budget categories", origin: appState.categoriesOrigin)
                        infoRow(title: "App version", value: appVersion)
                    }
                }

                SectionCard(title: "Demo mode") {
                    Toggle(isOn: Binding(
                        get: { appState.useDemoData },
                        set: { appState.setDemoDataEnabled($0) }
                    )) {
                        Text("Use demo data")
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnSecondary)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: AppColor.accentPrimary))
                    .accessibilityIdentifier("toggle_demo_data")

                    Text("Enables sample history and default scenarios.")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColor.textOnSecondary)
                }

                SectionCard(title: "Actions") {
                    PrimaryButton(title: "Reload data") {
                        Task { await appState.loadRemoteData() }
                    }
                    .accessibilityIdentifier("reload_data")
                }
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Settings")
#if DEBUG
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
#endif
    }

    private func dataRow(title: String, origin: DataOrigin) -> some View {
        HStack {
            Text(title)
                .font(AppTypography.body)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
            Spacer()
            Text(origin == .remote ? "Live" : "Offline")
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnAccent)
                .cardLine()
                .padding(.horizontal, AppSpacing.s)
                .padding(.vertical, AppSpacing.xs)
                .background(origin == .remote ? AppColor.success : AppColor.warning)
                .cornerRadius(AppRadii.s)
        }
    }

    private var appVersion: String {
        let bundle = Bundle.main
        let version = bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(AppTypography.body)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
            Spacer()
            Text(value)
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
                .valueLine()
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
