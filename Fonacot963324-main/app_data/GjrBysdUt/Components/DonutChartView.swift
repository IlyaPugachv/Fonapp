import SwiftUI

struct DonutChartView: View {
    let allocations: [BudgetAllocation]

    var body: some View {
        ZStack {
            ForEach(Array(allocations.enumerated()), id: \ .offset) { index, allocation in
                Circle()
                    .trim(from: startAngle(for: index), to: endAngle(for: index))
                    .stroke(color(for: allocation.category.tone), style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            Text("Budget")
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
        }
        .frame(width: 130, height: 130)
        .accessibilityIdentifier("donut_chart")
    }

    private func startAngle(for index: Int) -> CGFloat {
        let previous = allocations.prefix(index).reduce(0) { $0 + $1.share }
        return CGFloat(previous)
    }

    private func endAngle(for index: Int) -> CGFloat {
        let current = allocations.prefix(index + 1).reduce(0) { $0 + $1.share }
        return CGFloat(current)
    }

    private func color(for tone: CategoryTone) -> Color {
        switch tone {
        case .steady:
            return AppColor.accentPrimary
        case .mindful:
            return AppColor.accentPrimary.opacity(0.65)
        case .ambitious:
            return AppColor.accentPrimary.opacity(0.4)
        }
    }
}
