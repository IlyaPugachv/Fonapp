import SwiftUI

struct HistoryDetailView: View {
    @EnvironmentObject private var appState: AppState
    let entry: HistoryEntry

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.l) {
                SectionCard(title: "Snapshot") {
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        Text(entry.countryName)
                            .font(AppTypography.titleMedium)
                            .foregroundColor(AppColor.textOnSecondary)
                            .cardLine()
                        Text(Formatters.shortDate(entry.date))
                            .font(AppTypography.caption)
                            .foregroundColor(AppColor.textOnSecondary)
                            .cardLine()
                        HStack {
                            Text("Gross")
                                .font(AppTypography.caption)
                                .foregroundColor(AppColor.textOnSecondary)
                                .cardLine()
                            Spacer()
                            Text(Formatters.currency(entry.gross, code: entry.currency))
                                .font(AppTypography.body)
                                .foregroundColor(AppColor.textOnSecondary)
                                .valueLine()
                        }
                        HStack {
                            Text("Net")
                                .font(AppTypography.caption)
                                .foregroundColor(AppColor.textOnSecondary)
                                .cardLine()
                            Spacer()
                            Text(Formatters.currency(entry.net, code: entry.currency))
                                .font(AppTypography.body)
                                .foregroundColor(AppColor.textOnSecondary)
                                .valueLine()
                        }
                    }
                }

                NavigationLink {
                    ComparisonView(current: appState.calculator.result(), previous: entry)
                } label: {
                    Text("Compare with current")
                        .font(AppTypography.button)
                        .foregroundColor(AppColor.textOnAccent)
                        .cardLine()
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(AppColor.accentPrimary)
                        .cornerRadius(AppRadii.m)
                }
                .accessibilityIdentifier("compare_with_current")
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("History detail")
    }
}

#Preview {
    HistoryDetailView(entry: HistoryEntry(date: Date(), countryName: "Germany (Berlin)", gross: 5200, net: 3320, currency: "EUR"))
        .environmentObject(AppState())
}
