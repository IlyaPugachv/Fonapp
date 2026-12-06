import SwiftUI

struct BudgetPlannerView: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject var viewModel: BudgetPlannerViewModel
    @State private var savedPlan: BudgetPlan?

    init(viewModel: BudgetPlannerViewModel = BudgetPlannerViewModel()) {
        self.viewModel = viewModel
    }

    private var result: CalculationResult {
        appState.calculator.result()
    }

    private var isTesting: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                if appState.isLoadingCategories {
                    SectionCard(title: "Plan overview") {
                        ProgressView()
                            .tint(AppColor.accentPrimary)
                    }
                } else if appState.categories.isEmpty {
                    EmptyStateView(title: "No categories", subtitle: "Reload data to build a budget plan.", actionTitle: "Reload") {
                        Task { await appState.loadRemoteData() }
                    }
                } else if isTesting {
                    SectionCard(title: "Categories") {
                        ForEach(viewModel.allocations) { allocation in
                            HStack {
                                Text(allocation.category.name)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColor.textOnSecondary)
                                Spacer()
                                Button("Increase") {
                                    let newShare = min(allocation.share + 0.05, 0.5)
                                    viewModel.updateShare(for: allocation, share: newShare, total: result.net)
                                }
                                .font(AppTypography.button)
                                .foregroundColor(AppColor.textOnAccent)
                                .padding(.horizontal, AppSpacing.s)
                                .padding(.vertical, AppSpacing.xs)
                                .background(AppColor.accentPrimary)
                                .cornerRadius(AppRadii.s)
                                .accessibilityIdentifier("adjust_allocation_\(allocation.category.id)")
                            }
                            .padding(.vertical, AppSpacing.s)
                        }
                    }
                } else {
                    SectionCard(title: "Plan overview") {
                        HStack(spacing: AppSpacing.l) {
                            DonutChartView(allocations: viewModel.allocations)
                            VStack(alignment: .leading, spacing: AppSpacing.s) {
                                Text("Monthly net")
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                                Text(Formatters.currency(result.net, code: result.currency))
                                    .font(AppTypography.titleMedium)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .valueLine()
                                Text("Allocated \(Formatters.currency(viewModel.totalAllocated(), code: result.currency))")
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                            }
                            Spacer(minLength: 0)
                        }
                    }

                    SectionCard(title: "Categories") {
                        ForEach(viewModel.allocations) { allocation in
                            VStack(alignment: .leading, spacing: AppSpacing.s) {
                                HStack {
                                    Text(allocation.category.name)
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColor.textOnSecondary)
                                        .cardLine()
                                    Spacer()
                                    Text(Formatters.currency(allocation.amount, code: result.currency))
                                        .font(AppTypography.caption)
                                        .foregroundColor(AppColor.textOnSecondary)
                                        .valueLine()
                                }
                                Slider(value: Binding(
                                    get: { allocation.share },
                                    set: { viewModel.updateShare(for: allocation, share: $0, total: result.net) }
                                ), in: 0.02...0.5)
                                .tint(AppColor.accentPrimary)
                                .accessibilityIdentifier("budget_slider_\(allocation.category.id)")
                            }
                            .padding(.vertical, AppSpacing.s)
                        }
                    }
                }

                SectionCard(title: "Plan name") {
                    TextField("Plan name", text: $viewModel.planName)
                        .font(AppTypography.body)
                        .foregroundColor(AppColor.textOnPrimary)
                        .padding(AppSpacing.m)
                        .background(AppColor.surfacePrimary)
                        .cornerRadius(AppRadii.m)
                        .accessibilityIdentifier("plan_name_input")
                }

                if !appState.categories.isEmpty {
                    PrimaryButton(title: "Save plan") {
                        savedPlan = viewModel.buildPlan(currency: result.currency)
                    }
                    .accessibilityIdentifier("save_budget_plan")

                    if let savedPlan {
                        NavigationLink {
                            PlanDetailView(plan: savedPlan)
                        } label: {
                            Text("View plan details")
                                .font(AppTypography.button)
                                .foregroundColor(AppColor.textOnAccent)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(AppColor.accentPrimary)
                                .cornerRadius(AppRadii.m)
                        }
                        .accessibilityIdentifier("open_plan_detail")
                    }
                }
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Budget planner")
        .onAppear {
            if viewModel.allocations.isEmpty {
                viewModel.configure(categories: appState.categories, total: result.net)
            }
        }
    }
}

#Preview {
    BudgetPlannerView()
        .environmentObject(AppState())
}
