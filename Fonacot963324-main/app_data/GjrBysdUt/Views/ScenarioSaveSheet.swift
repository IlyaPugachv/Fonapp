import SwiftUI

struct ScenarioSaveSheet: View {
    @EnvironmentObject private var appState: AppState
    @Binding var isPresented: Bool
    @State private var name: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: AppSpacing.l) {
                TextField("Scenario name", text: $name)
                    .font(AppTypography.body)
                    .foregroundColor(AppColor.textOnSecondary)
                    .padding(AppSpacing.m)
                    .background(AppColor.surfaceSecondary)
                    .cornerRadius(AppRadii.m)
                    .accessibilityIdentifier("scenario_name_input")

                PrimaryButton(title: "Save") {
                    let trimmed = name.trimmingCharacters(in: .whitespaces)
                    if !trimmed.isEmpty {
                        appState.calculator.saveScenario(name: trimmed)
                        isPresented = false
                    }
                }
                .accessibilityIdentifier("save_scenario")

                Spacer()
            }
            .padding(AppSpacing.l)
            .background(AppColor.surfacePrimary)
            .navigationTitle("Save scenario")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { isPresented = false }
                        .foregroundColor(AppColor.textOnPrimary)
                        .accessibilityIdentifier("close_scenario_save")
                }
            }
        }
    }
}

#Preview {
    ScenarioSaveSheet(isPresented: .constant(true))
        .environmentObject(AppState())
}
