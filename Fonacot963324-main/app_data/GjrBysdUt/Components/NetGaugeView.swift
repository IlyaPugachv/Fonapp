import SwiftUI

struct NetGaugeView: View {
    let net: Double
    let gross: Double

    private var ratio: Double {
        gross == 0 ? 0 : min(max(net / gross, 0), 1)
    }

    var body: some View {
        VStack(spacing: AppSpacing.s) {
            Gauge(value: ratio) {
                Text("Net Ratio")
                    .font(AppTypography.caption)
                    .foregroundColor(AppColor.textOnSecondary)
            } currentValueLabel: {
                Text(Formatters.percent(ratio))
                    .font(AppTypography.titleMedium)
                    .foregroundColor(AppColor.textOnSecondary)
            }
            .tint(AppColor.accentPrimary)

            Text("Net vs gross")
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
        }
        .accessibilityIdentifier("net_gauge")
    }
}
