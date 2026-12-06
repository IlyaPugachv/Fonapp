import SwiftUI

struct TaxRulesLibraryView: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject private var verifiedStore: VerifiedRulesStore
    @ObservedObject private var viewModel: TaxRulesLibraryViewModel

    init(verifiedStore: VerifiedRulesStore = VerifiedRulesStore(), viewModel: TaxRulesLibraryViewModel = TaxRulesLibraryViewModel()) {
        self.verifiedStore = verifiedStore
        self.viewModel = viewModel
    }

    private var filteredRules: [TaxRule] {
        if viewModel.query.isEmpty { return appState.taxRules }
        return appState.taxRules.filter { $0.title.localizedCaseInsensitiveContains(viewModel.query) || $0.countryCode.localizedCaseInsensitiveContains(viewModel.query) }
    }

    var body: some View {
        VStack(spacing: AppSpacing.m) {
            searchField
            if appState.isLoadingRules {
                ProgressView()
                    .tint(AppColor.accentPrimary)
                    .accessibilityIdentifier("rules_loading")
            } else if filteredRules.isEmpty {
                EmptyStateView(title: "No rules", subtitle: "Try another search.", actionTitle: "Clear") {
                    viewModel.query = ""
                }
            } else {
                List(filteredRules) { rule in
                    NavigationLink {
                        RuleDetailView(rule: rule, verifiedStore: verifiedStore)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: AppSpacing.s) {
                                Text(rule.title)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColor.textOnPrimary)
                                    .cardLine()
                                Text(rule.countryCode)
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                            }
                            Spacer()
                            if verifiedStore.isVerified(rule.id) {
                                Text("Verified")
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColor.textOnAccent)
                                    .padding(.horizontal, AppSpacing.s)
                                    .padding(.vertical, AppSpacing.xs)
                                    .background(AppColor.success)
                                    .cornerRadius(AppRadii.s)
                            }
                        }
                        .padding(.vertical, AppSpacing.s)
                    }
                    .accessibilityIdentifier("rule_row_\(rule.id)")
                    .listRowBackground(AppColor.surfacePrimary)
                }
                .listStyle(.plain)
            }
        }
        .padding(AppSpacing.l)
        .background(AppColor.surfacePrimary)
        .navigationTitle("Tax rules")
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColor.textOnSecondary)
            TextField("Search rules", text: $viewModel.query)
                .font(AppTypography.body)
                .foregroundColor(AppColor.textOnPrimary)
                .accessibilityIdentifier("rule_search")
        }
        .padding(AppSpacing.m)
        .background(AppColor.surfacePrimary)
        .cornerRadius(AppRadii.m)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadii.m)
                .stroke(AppColor.border, lineWidth: 1)
        )
    }
}

#Preview {
    TaxRulesLibraryView()
        .environmentObject(AppState())
}
