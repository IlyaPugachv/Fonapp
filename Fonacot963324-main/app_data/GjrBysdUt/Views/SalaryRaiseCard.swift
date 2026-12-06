import SwiftUI

struct SalaryRaiseCard: View {
    @ObservedObject var calculator: CalculatorViewModel
    @State private var raisePercent = 10.0

    var body: some View {
        SectionCard(title: "What if I get a raise?") {
            if calculator.selectedPreset == nil {
                Text("Select a country to estimate your raise.")
                    .font(AppTypography.body)
            } else if calculator.grossAmount == 0 {
                Text("Enter a gross amount to estimate your raise.")
                    .font(AppTypography.body)
            } else {
                controls
                projection
            }
        }
        .foregroundStyle(AppColor.textOnSecondary)
    }

    private var controls: some View {
        VStack(spacing: AppSpacing.s) {
            HStack(spacing: AppSpacing.s) {
                ForEach([5, 10, 15], id: \.self) { percent in
                    let selected = raisePercent == Double(percent)
                    Button {
                        raisePercent = Double(percent)
                    } label: {
                        Text("+\(percent)%")
                            .font(AppTypography.button)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(selected ? AppColor.textOnAccent : AppColor.accentPrimary)
                            .background(selected ? AppColor.accentPrimary : AppColor.surfacePrimary)
                            .clipShape(RoundedRectangle(cornerRadius: AppRadii.s))
                            .overlay {
                                RoundedRectangle(cornerRadius: AppRadii.s)
                                    .stroke(AppColor.border, lineWidth: 1)
                            }
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("raise_preset_\(percent)")
                }
            }
            HStack(spacing: AppSpacing.s) {
                Slider(value: $raisePercent, in: 0...50, step: 1) {
                    Text("Salary increase")
                }
                .tint(AppColor.accentPrimary)
                .accessibilityValue("\(Int(raisePercent))%")
                .accessibilityIdentifier("raise_slider")
                Text("\(Int(raisePercent))%")
                    .font(AppTypography.button)
                    .monospacedDigit()
                    .frame(minWidth: 44, alignment: .trailing)
                    .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private var projection: some View {
        let current = calculator.result()
        let newGross = current.gross * (1 + raisePercent / 100)
        if newGross.isFinite {
            let projected = calculator.result(for: newGross)
            let currency = FloatingPointFormatStyle<Double>.Currency(code: current.currency)
                .precision(.fractionLength(0...2))
            VStack(alignment: .leading, spacing: AppSpacing.s) {
                amountRow("New gross", value: newGross.formatted(currency))
                amountRow("New take-home", value: projected.net.formatted(currency))
                Divider()
                amountRow("Net increase", value: (projected.net - current.net).formatted(currency))
                    .font(AppTypography.titleMedium)
            }
            .font(AppTypography.body)
        } else {
            Text("Enter a smaller gross amount.")
                .font(AppTypography.body)
        }
    }

    private func amountRow(_ title: String, value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                Text(title).fixedSize()
                Spacer(minLength: AppSpacing.s)
                Text(value).fixedSize()
            }
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(title)
                Text(value).valueLine()
            }
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }
}
