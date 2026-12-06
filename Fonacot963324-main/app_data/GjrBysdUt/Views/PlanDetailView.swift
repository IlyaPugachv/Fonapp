import SwiftUI

struct PlanDetailView: View {
    let plan: BudgetPlan

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                SectionCard(title: plan.name) {
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        Text("Total allocated")
                            .font(AppTypography.caption)
                            .foregroundColor(AppColor.textOnSecondary)
                            .cardLine()
                        Text(Formatters.currency(plan.total, code: plan.currency))
                            .font(AppTypography.titleLarge)
                            .foregroundColor(AppColor.textOnSecondary)
                            .valueLine()
                    }
                }

                SectionCard(title: "Timeline") {
                    ForEach(plan.allocations) { allocation in
                        HStack {
                            VStack(alignment: .leading, spacing: AppSpacing.s) {
                                Text(allocation.category.name)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                                Text("\(Int(allocation.share * 100))% of net")
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                            }
                            Spacer()
                            Text(Formatters.currency(allocation.amount, code: plan.currency))
                                .font(AppTypography.body)
                                .foregroundColor(AppColor.textOnSecondary)
                                .valueLine()
                        }
                        .padding(.vertical, AppSpacing.s)
                    }
                }
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Plan detail")
    }
}

#Preview {
    PlanDetailView(plan: BudgetPlan(name: "Monthly Plan", allocations: [
        BudgetAllocation(category: BudgetCategory(id: "housing", name: "Housing", defaultShare: 0.3, tone: .steady), amount: 1200, share: 0.3)
    ], total: 1200, currency: "USD"))
}
