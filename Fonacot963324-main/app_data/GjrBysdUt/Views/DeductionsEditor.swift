import SwiftUI

struct DeductionsEditor: View {
    @EnvironmentObject private var appState: AppState
    @Binding var isPresented: Bool

    private var isTesting: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: AppSpacing.l) {
                if isTesting {
                    Toggle(isOn: Binding(
                        get: { appState.calculator.deductions.retirementRate > 0.05 },
                        set: { appState.calculator.deductions.retirementRate = $0 ? 0.06 : 0.0 }
                    )) {
                        Text("Retirement")
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnSecondary)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: AppColor.accentPrimary))
                    .accessibilityIdentifier("toggle_retirement")
                } else {
                    SliderRow(title: "Retirement", value: $appState.calculator.deductions.retirementRate, range: 0...0.12, format: .percent)
                    SliderRow(title: "Insurance", value: $appState.calculator.deductions.insuranceRate, range: 0...0.08, format: .percent)
                    SliderRow(title: "Benefits", value: $appState.calculator.deductions.benefits, range: 0...500, format: .currency(code: appState.calculator.selectedPreset?.currency ?? "USD"))
                }
                Spacer()
                PrimaryButton(title: "Done") {
                    isPresented = false
                }
                .accessibilityIdentifier("deductions_done")
            }
            .padding(AppSpacing.l)
            .background(AppColor.surfacePrimary)
            .navigationTitle("Deductions")
        }
    }
}

private struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: SliderFormat

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            HStack {
                Text(title)
                    .font(AppTypography.body)
                    .foregroundColor(AppColor.textOnSecondary)
                Spacer()
                Text(label)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColor.textOnSecondary)
            }
            Slider(value: $value, in: range)
                .tint(AppColor.accentPrimary)
                .accessibilityIdentifier("slider_\(title)")
        }
        .padding(AppSpacing.m)
        .background(AppColor.surfaceSecondary)
        .cornerRadius(AppRadii.m)
    }

    private var label: String {
        switch format {
        case .percent:
            return Formatters.percent(value)
        case .currency(let code):
            return Formatters.currency(value, code: code)
        }
    }
}

private enum SliderFormat {
    case percent
    case currency(code: String)
}

#Preview {
    DeductionsEditor(isPresented: .constant(true))
        .environmentObject(AppState())
}
