import SwiftUI

struct CountryPresetSheet: View {
    @EnvironmentObject private var appState: AppState
    @Binding var isPresented: Bool
    @State private var selectedTag: String = "All"

    private var tags: [String] {
        let allTags = appState.presets.flatMap { $0.tags }
        return ["All"] + Array(Set(allTags)).sorted()
    }

    private var filteredPresets: [CountryPreset] {
        if selectedTag == "All" {
            return appState.presets
        }
        return appState.presets.filter { $0.tags.contains(selectedTag) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: AppSpacing.m) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.s) {
                        ForEach(tags, id: \ .self) { tag in
                            Button {
                                selectedTag = tag
                            } label: {
                                ChipView(title: tag, isSelected: selectedTag == tag)
                            }
                            .accessibilityIdentifier("filter_tag_\(tag)")
                        }
                    }
                    .padding(.horizontal, AppSpacing.l)
                }

                List(filteredPresets) { preset in
                    Button {
                        appState.calculator.selectedPreset = preset
                        isPresented = false
                    } label: {
                        VStack(alignment: .leading, spacing: AppSpacing.s) {
                            Text(preset.name)
                                .font(AppTypography.body)
                                .foregroundColor(AppColor.textOnPrimary)
                            Text("Allowance \(Formatters.currency(preset.allowance, code: preset.currency))")
                                .font(AppTypography.caption)
                                .foregroundColor(AppColor.textOnSecondary)
                                .valueLine()
                        }
                        .padding(.vertical, AppSpacing.s)
                    }
                    .accessibilityIdentifier("preset_row_\(preset.id)")
                    .listRowBackground(AppColor.surfacePrimary)
                }
                .listStyle(.plain)
            }
            .background(AppColor.surfacePrimary)
            .navigationTitle("Choose country")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { isPresented = false }
                        .foregroundColor(AppColor.textOnPrimary)
                        .accessibilityIdentifier("close_preset_picker")
                }
            }
        }
    }
}

#Preview {
    CountryPresetSheet(isPresented: .constant(true))
        .environmentObject(AppState())
}
