import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.button)
                .foregroundColor(AppColor.textOnAccent)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(AppColor.accentPrimary)
                .cornerRadius(AppRadii.m)
        }
        .accessibilityIdentifier("primary_button_\(title)")
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.button)
                .foregroundColor(AppColor.textOnSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(AppColor.surfaceSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadii.m)
                        .stroke(AppColor.border, lineWidth: 1)
                )
        }
        .accessibilityIdentifier("secondary_button_\(title)")
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            Text(title)
                .font(AppTypography.titleMedium)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
            content
        }
        .padding(AppSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surfaceSecondary)
        .cornerRadius(AppRadii.l)
        .appShadow(AppShadows.soft)
    }
}

struct ChipView: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(AppTypography.chip)
            .foregroundColor(isSelected ? AppColor.textOnAccent : AppColor.textOnSecondary)
            .padding(.horizontal, AppSpacing.m)
            .padding(.vertical, AppSpacing.xs)
            .background(isSelected ? AppColor.accentPrimary : AppColor.surfaceTertiary)
            .cornerRadius(AppRadii.s)
            .accessibilityIdentifier("chip_\(title)")
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text(title)
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
            Text(value)
                .font(AppTypography.titleMedium)
                .foregroundColor(AppColor.textOnPrimary)
                .valueLine()
            Text(subtitle)
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
        }
        .padding(AppSpacing.m)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
        .background(AppColor.surfacePrimary)
        .cornerRadius(AppRadii.m)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadii.m)
                .stroke(AppColor.border, lineWidth: 1)
        )
    }
}

struct EmptyStateView: View {
    let title: String
    let subtitle: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.m) {
            Text(title)
                .font(AppTypography.titleMedium)
                .foregroundColor(AppColor.textOnSecondary)
            Text(subtitle)
                .font(AppTypography.body)
                .foregroundColor(AppColor.textOnSecondary)
                .multilineTextAlignment(.center)
            PrimaryButton(title: actionTitle, action: action)
        }
        .padding(AppSpacing.l)
        .background(AppColor.surfaceSecondary)
        .cornerRadius(AppRadii.l)
    }
}

extension View {
    func cardLine() -> some View {
        self.lineLimit(1)
            .truncationMode(.tail)
            .minimumScaleFactor(0.85)
    }

    func valueLine() -> some View {
        self.lineLimit(1)
            .truncationMode(.middle)
            .minimumScaleFactor(0.7)
            .layoutPriority(1)
            .monospacedDigit()
            .allowsTightening(true)
    }
}
