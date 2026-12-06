import SwiftUI

struct StackedBarView: View {
    let items: [DeductionItem]
    let total: Double

    private func width(for amount: Double, totalWidth: CGFloat) -> CGFloat {
        guard total > 0 else { return 0 }
        return totalWidth * CGFloat(amount / total)
    }

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \ .offset) { index, item in
                    Rectangle()
                        .fill(index % 2 == 0 ? AppColor.accentPrimary : AppColor.accentPrimary.opacity(0.5))
                        .frame(width: width(for: item.amount, totalWidth: proxy.size.width))
                }
            }
            .frame(height: 14)
            .cornerRadius(AppRadii.s)
        }
        .frame(height: 14)
        .accessibilityIdentifier("stacked_bar")
    }
}
