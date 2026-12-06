import SwiftUI

struct RuleDetailView: View {
    let rule: TaxRule
    @ObservedObject var verifiedStore: VerifiedRulesStore
#if DEBUG
    internal let inspection = Inspection<Self>()
#endif

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                SectionCard(title: rule.title) {
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        Text(rule.summary)
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnSecondary)
                        Text("Effective \(rule.effectiveDate)")
                            .font(AppTypography.caption)
                            .foregroundColor(AppColor.textOnSecondary)
                    }
                }

                SectionCard(title: "Sources") {
                    ForEach(rule.sources, id: \ .self) { source in
                        Link(source, destination: URL(string: source)!)
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnSecondary)
                            .accessibilityIdentifier("rule_source_\(rule.id)")
                    }
                }

                Toggle(isOn: Binding(
                    get: { verifiedStore.isVerified(rule.id) },
                    set: { _ in verifiedStore.toggle(rule.id) }
                )) {
                    Text("Verified")
                        .font(AppTypography.body)
                        .foregroundColor(AppColor.textOnSecondary)
                }
                .toggleStyle(SwitchToggleStyle(tint: AppColor.accentPrimary))
                .accessibilityIdentifier("rule_verified_toggle")
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Rule detail")
#if DEBUG
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
#endif
    }
}

#Preview {
    RuleDetailView(rule: TaxRule(id: "us", countryCode: "US", title: "Federal tax", summary: "Progressive brackets.", effectiveDate: "2024-01-01", sources: ["https://www.irs.gov"]), verifiedStore: VerifiedRulesStore())
}
