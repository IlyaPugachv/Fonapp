import SwiftUI

struct ComparisonView: View {
    let current: CalculationResult
    let previous: HistoryEntry

    private var delta: Double {
        current.net - previous.net
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.l) {
                SectionCard(title: "Current") {
                    ComparisonCard(title: "Now", amount: current.net, currency: current.currency)
                }

                SectionCard(title: "Previous") {
                    ComparisonCard(title: previous.countryName, amount: previous.net, currency: previous.currency)
                }

                SectionCard(title: "Delta") {
                    HStack {
                        Text(delta >= 0 ? "Higher by" : "Lower by")
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnSecondary)
                            .cardLine()
                        Spacer()
                        Text(Formatters.currency(abs(delta), code: current.currency))
                            .font(AppTypography.titleMedium)
                            .foregroundColor(AppColor.textOnAccent)
                            .valueLine()
                            .padding(.horizontal, AppSpacing.m)
                            .padding(.vertical, AppSpacing.xs)
                            .background(delta >= 0 ? AppColor.success : AppColor.warning)
                            .cornerRadius(AppRadii.s)
                    }
                }
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Comparison")
    }
}

private struct ComparisonCard: View {
    let title: String
    let amount: Double
    let currency: CurrencyCode

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppSpacing.s) {
                Text(title)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColor.textOnSecondary)
                    .cardLine()
                Text(Formatters.currency(amount, code: currency))
                    .font(AppTypography.titleMedium)
                    .foregroundColor(AppColor.textOnSecondary)
                    .valueLine()
            }
            Spacer()
        }
    }
}

#Preview {
    ComparisonView(current: CalculationResult(gross: 6000, net: 4100, currency: "USD", items: []), previous: HistoryEntry(date: Date(), countryName: "Germany", gross: 5200, net: 3320, currency: "EUR"))
}
