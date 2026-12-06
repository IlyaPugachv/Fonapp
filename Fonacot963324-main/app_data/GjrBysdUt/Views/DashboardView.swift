import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showPresetPicker = false
    @State private var showDeductions = false
    @State private var showScenarioSave = false
    @State private var showCompareAlert = false
    @State private var comparisonEntry: HistoryEntry?
#if DEBUG
    internal let inspection = Inspection<Self>()
#endif

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                header
                inputCard
                netSummary
                quickActions
                SalaryRaiseCard(calculator: appState.calculator)
                presetsSection
                lastScenarioSection
            }
            .padding(AppSpacing.l)
        }
        .background(AppColor.surfacePrimary)
        .navigationTitle("NetPay Atlas")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundColor(AppColor.textOnPrimary)
                }
                .accessibilityIdentifier("open_settings")
            }
        }
        .sheet(isPresented: $showPresetPicker) {
            CountryPresetSheet(isPresented: $showPresetPicker)
        }
        .sheet(isPresented: $showDeductions) {
            DeductionsEditor(isPresented: $showDeductions)
        }
        .sheet(isPresented: $showScenarioSave) {
            ScenarioSaveSheet(isPresented: $showScenarioSave)
        }
        .sheet(item: $comparisonEntry) { entry in
            NavigationStack {
                ComparisonView(current: appState.calculator.result(), previous: entry)
            }
        }
        .alert("Comparison needs history", isPresented: $showCompareAlert) {
            Button("OK") { }
        } message: {
            Text("Run and save at least one calculation to compare.")
        }
#if DEBUG
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
#endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("Gross-to-net calculator")
                .font(AppTypography.titleLarge)
                .foregroundColor(AppColor.textOnPrimary)
            Text("Using \(appState.presetOrigin.rawValue) presets")
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
        }
    }

    private var inputCard: some View {
        SectionCard(title: "Income input") {
            VStack(alignment: .leading, spacing: AppSpacing.m) {
                TextField("Gross amount", text: $appState.calculator.grossInput)
                    .keyboardType(.decimalPad)
                    .font(AppTypography.titleMedium)
                    .foregroundColor(AppColor.textOnPrimary)
                    .padding(AppSpacing.m)
                    .background(AppColor.surfacePrimary)
                    .cornerRadius(AppRadii.m)
                    .accessibilityIdentifier("gross_input")

                Button {
                    showPresetPicker = true
                } label: {
                    HStack {
                        Text(appState.calculator.selectedPreset?.name ?? "Select country")
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnPrimary)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(AppColor.textOnSecondary)
                    }
                    .padding(AppSpacing.m)
                    .background(AppColor.surfacePrimary)
                    .cornerRadius(AppRadii.m)
                }
                .accessibilityIdentifier("open_preset_picker")
            }
        }
    }

    private var netSummary: some View {
        let result = appState.calculator.result()
        let estimate = VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("Estimated net")
                .font(AppTypography.caption)
                .foregroundColor(AppColor.textOnSecondary)
                .cardLine()
            Text(Formatters.currency(result.net, code: result.currency))
                .font(AppTypography.titleLarge)
                .foregroundColor(AppColor.textOnPrimary)
                .valueLine()
        }
        .padding(AppSpacing.m)
        .background(AppColor.surfacePrimary)
        .cornerRadius(AppRadii.m)
        let gauge = NetGaugeView(net: result.net, gross: result.gross)

        return SectionCard(title: "Net summary") {
            VStack(spacing: AppSpacing.m) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: AppSpacing.m) {
                        estimate.fixedSize(horizontal: true, vertical: false)
                        Spacer()
                        gauge
                    }
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        estimate
                        gauge
                    }
                }
                NavigationLink {
                    ResultsBreakdownView(result: result)
                } label: {
                    HStack {
                        Text("View breakdown")
                            .font(AppTypography.button)
                            .foregroundColor(AppColor.textOnAccent)
                            .cardLine()
                        Spacer()
                        Image(systemName: "arrow.right")
                            .foregroundColor(AppColor.textOnAccent)
                    }
                    .padding(AppSpacing.m)
                    .background(AppColor.accentPrimary)
                    .cornerRadius(AppRadii.m)
                }
                .accessibilityIdentifier("open_breakdown")
            }
        }
    }

    private var quickActions: some View {
        HStack(spacing: AppSpacing.m) {
            PrimaryButton(title: "Compare") {
                if let previous = appState.history.first {
                    comparisonEntry = previous
                } else {
                    appState.addHistoryEntry(from: appState.calculator.result(), countryName: appState.calculator.selectedPreset?.name ?? "")
                    showCompareAlert = true
                }
            }
            SecondaryButton(title: "Deductions") {
                showDeductions = true
            }
        }
    }

    private var presetsSection: some View {
        SectionCard(title: "Top presets") {
            if appState.isLoadingPresets {
                ProgressView()
                    .tint(AppColor.accentPrimary)
                    .accessibilityIdentifier("presets_loading")
            } else if appState.presets.isEmpty {
                EmptyStateView(title: "No presets", subtitle: "Enable demo data or check server connection.", actionTitle: "Reload") {
                    Task { await appState.loadRemoteData() }
                }
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.m) {
                    ForEach(appState.presets.prefix(4)) { preset in
                        let isSelected = preset.id == appState.calculator.selectedPreset?.id
                        Button {
                            appState.calculator.selectedPreset = preset
                        } label: {
                            VStack(alignment: .leading, spacing: AppSpacing.s) {
                                Text(preset.name)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColor.textOnPrimary)
                                    .lineLimit(2)
                                Text(preset.tags.first ?? "Standard")
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColor.textOnSecondary)
                                    .cardLine()
                            }
                            .padding(AppSpacing.m)
                            .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                            .background(isSelected ? AppColor.surfaceSecondary : AppColor.surfacePrimary)
                            .cornerRadius(AppRadii.m)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppRadii.m)
                                    .stroke(isSelected ? AppColor.accentPrimary : AppColor.border, lineWidth: isSelected ? 2 : 1)
                            )
                        }
                        .accessibilityIdentifier("preset_card_\(preset.id)")
                    }
                }
            }
        }
    }

    private var lastScenarioSection: some View {
        SectionCard(title: "Last scenario") {
            VStack(spacing: AppSpacing.m) {
                if let scenario = appState.calculator.lastSavedScenario {
                    HStack {
                        VStack(alignment: .leading, spacing: AppSpacing.s) {
                            Text(scenario.name)
                                .font(AppTypography.titleMedium)
                                .foregroundColor(AppColor.textOnPrimary)
                                .cardLine()
                            Text(scenario.preset.name)
                                .font(AppTypography.caption)
                                .foregroundColor(AppColor.textOnSecondary)
                                .cardLine()
                        }
                        Spacer()
                        Text(Formatters.currency(scenario.gross, code: scenario.preset.currency))
                            .font(AppTypography.body)
                            .foregroundColor(AppColor.textOnPrimary)
                            .valueLine()
                    }
                    .padding(AppSpacing.m)
                    .background(AppColor.surfacePrimary)
                    .cornerRadius(AppRadii.m)
                } else {
                    Text("Save a scenario to reuse settings.")
                        .font(AppTypography.body)
                        .foregroundColor(AppColor.textOnSecondary)
                }
                HStack(spacing: AppSpacing.m) {
                    SecondaryButton(title: "Save") {
                        showScenarioSave = true
                    }
                    NavigationLink {
                        BudgetPlannerView()
                    } label: {
                        Text("Plan budget")
                            .font(AppTypography.button)
                            .foregroundColor(AppColor.textOnAccent)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(AppColor.accentPrimary)
                            .cornerRadius(AppRadii.m)
                    }
                    .accessibilityIdentifier("open_budget_planner")
                }
            }
        }
    }
}

#Preview {
    DashboardView()
        .environmentObject(AppState())
}
