import SwiftUI

struct HistoryTimelineView: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject private var viewModel: HistoryTimelineViewModel

    init(viewModel: HistoryTimelineViewModel = HistoryTimelineViewModel()) {
        self.viewModel = viewModel
    }

    private var filters: [String] {
        let countries = appState.history.map { $0.countryName }
        return ["All"] + Array(Set(countries)).sorted()
    }

    private var filteredHistory: [HistoryEntry] {
        if viewModel.selectedFilter == "All" {
            return appState.history
        }
        return appState.history.filter { $0.countryName == viewModel.selectedFilter }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                filterChips
                if filteredHistory.isEmpty {
                    EmptyStateView(title: "No history", subtitle: "Run a calculation to build history.", actionTitle: "Go to dashboard") {
                        viewModel.selectedFilter = "All"
                    }
                } else {
                    VStack(spacing: AppSpacing.m) {
                        ForEach(filteredHistory) { entry in
                            NavigationLink {
                                HistoryDetailView(entry: entry)
                            } label: {
                                HStack(spacing: AppSpacing.m) {
                                    Circle()
                                        .fill(AppColor.accentPrimary)
                                        .frame(width: 10, height: 10)
                                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                                        Text(entry.countryName)
                                            .font(AppTypography.body)
                                            .foregroundColor(AppColor.textOnPrimary)
                                            .cardLine()
                                        Text(Formatters.shortDate(entry.date))
                                            .font(AppTypography.caption)
                                            .foregroundColor(AppColor.textOnSecondary)
                                            .cardLine()
                                    }
                                    Spacer()
                                    Text(Formatters.currency(entry.net, code: entry.currency))
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColor.textOnPrimary)
                                        .valueLine()
                                }
                                .padding(AppSpacing.m)
                                .background(AppColor.surfacePrimary)
                                .cornerRadius(AppRadii.m)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadii.m)
                                        .stroke(AppColor.border, lineWidth: 1)
                                )
                            }
                            .accessibilityIdentifier("history_row_\(entry.id)")
                        }
                    }
                }
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("History")
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.s) {
                ForEach(filters, id: \ .self) { filter in
                    Button {
                        viewModel.selectedFilter = filter
                    } label: {
                        ChipView(title: filter, isSelected: viewModel.selectedFilter == filter)
                    }
                    .accessibilityIdentifier("history_filter_\(filter)")
                }
            }
        }
    }
}

#Preview {
    HistoryTimelineView()
        .environmentObject(AppState())
}
