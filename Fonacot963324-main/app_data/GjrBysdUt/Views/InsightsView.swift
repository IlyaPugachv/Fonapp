import SwiftUI
import Charts

struct InsightsView: View {
    @EnvironmentObject private var appState: AppState

    private var metrics: [InsightMetric] {
        let averageNet = appState.history.map { $0.net }.reduce(0, +) / Double(max(appState.history.count, 1))
        return [
            InsightMetric(title: "Average net", value: Formatters.currency(averageNet, code: "USD"), trend: "Stable"),
            InsightMetric(title: "Top country", value: appState.history.first?.countryName ?? "—", trend: "This month"),
            InsightMetric(title: "Runs", value: "\(appState.history.count)", trend: "Saved")
        ]
    }

    private var trend: [TrendPoint] {
        let sorted = appState.history.prefix(6).reversed()
        return sorted.enumerated().map { offset, entry in
            TrendPoint(label: "W\(offset + 1)", value: entry.net)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                header
                metricsGrid
                trendCard
                actions
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("Insights")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("Your net patterns")
                .font(AppTypography.titleLarge)
                .foregroundColor(AppColor.textOnPrimary)
            Text("Based on your saved calculations")
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
        }
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.m) {
            ForEach(metrics) { metric in
                MetricCard(title: metric.title, value: metric.value, subtitle: metric.trend)
            }
        }
    }

    private var trendCard: some View {
        SectionCard(title: "Net trend") {
            if trend.isEmpty {
                Text("Save calculations to see a trend.")
                    .font(AppTypography.body)
                    .foregroundColor(AppColor.textOnSecondary)
            } else {
                Chart(trend) { point in
                    LineMark(
                        x: .value("Week", point.label),
                        y: .value("Net", point.value)
                    )
                    .foregroundStyle(AppColor.accentPrimary)
                }
                .frame(height: 160)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: AppSpacing.m) {
            NavigationLink {
                HistoryTimelineView()
            } label: {
                Text("Open history")
                    .font(AppTypography.button)
                    .foregroundColor(AppColor.textOnAccent)
                    .cardLine()
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppColor.accentPrimary)
                    .cornerRadius(AppRadii.m)
            }
            .accessibilityIdentifier("open_history")

            NavigationLink {
                TaxRulesLibraryView()
            } label: {
                Text("Tax rules library")
                    .font(AppTypography.button)
                    .foregroundColor(AppColor.textOnSecondary)
                    .cardLine()
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(AppColor.surfaceSecondary)
                    .cornerRadius(AppRadii.m)
            }
            .accessibilityIdentifier("open_tax_rules")
        }
    }
}

#Preview {
    InsightsView()
        .environmentObject(AppState())
}
