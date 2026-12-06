import SwiftUI

struct ResultsBreakdownView: View {
    let result: CalculationResult

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                SectionCard(title: "Tax breakdown") {
                    StackedBarView(items: result.items, total: result.gross)
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        ForEach(result.items) { item in
                            HStack {
                                Text(item.name)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                                Spacer()
                                Text(Formatters.currency(item.amount, code: result.currency))
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .valueLine()
                            }
                            .accessibilityIdentifier("deduction_\(item.name)")
                        }
                    }
                }

                SectionCard(title: "Take-home pay") {
                    VStack(spacing: AppSpacing.s) {
                        HStack {
                            Text("Net")
                                .font(AppTypography.caption)
                                .foregroundColor(AppColor.textOnSecondary)
                                .cardLine()
                            Spacer()
                            Text(Formatters.currency(result.net, code: result.currency))
                                .font(AppTypography.titleLarge)
                                .foregroundColor(AppColor.textOnPrimary)
                                .valueLine()
                        }
                        HStack {
                            Text("Gross")
                                .font(AppTypography.caption)
                                .foregroundColor(AppColor.textOnSecondary)
                                .cardLine()
                            Spacer()
                            Text(Formatters.currency(result.gross, code: result.currency))
                                .font(AppTypography.body)
                                .foregroundColor(AppColor.textOnPrimary)
                                .valueLine()
                        }
                    }
                    .padding(AppSpacing.m)
                    .background(AppColor.surfacePrimary)
                    .cornerRadius(AppRadii.m)
                }

                NavigationLink {
                    BudgetPlannerView()
                } label: {
                    Text("Plan budget")
                        .font(AppTypography.button)
                        .foregroundColor(AppColor.textOnAccent)
                        .cardLine()
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppColor.accentPrimary)
                        .cornerRadius(AppRadii.m)
                }
                .accessibilityIdentifier("breakdown_to_budget")
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Breakdown")
    }
}

#Preview {
    ResultsBreakdownView(result: CalculationResult(gross: 6000, net: 4200, currency: "USD", items: [
        DeductionItem(name: "Base tax", amount: 900),
        DeductionItem(name: "Social", amount: 400)
    ]))
}
