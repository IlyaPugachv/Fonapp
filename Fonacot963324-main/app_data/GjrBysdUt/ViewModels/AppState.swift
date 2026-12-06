import Combine
import Foundation
import SwiftUI

final class AppState: ObservableObject {
    @Published var presets: [CountryPreset] = []
    @Published var taxRules: [TaxRule] = []
    @Published var categories: [BudgetCategory] = []

    @Published var presetOrigin: DataOrigin = .local
    @Published var rulesOrigin: DataOrigin = .local
    @Published var categoriesOrigin: DataOrigin = .local

    @Published var isLoadingPresets = false
    @Published var isLoadingRules = false
    @Published var isLoadingCategories = false

    @Published var history: [HistoryEntry] = []

    @AppStorage("useDemoData") var useDemoData: Bool = false

    @Published var calculator = CalculatorViewModel()
    private var cancellables = Set<AnyCancellable>()

    init(loadRemote: Bool = true) {
        calculator.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        seedDemoIfNeeded()
        if loadRemote {
            Task {
                await loadRemoteData()
            }
        }
    }

    func seedDemoIfNeeded() {
        if useDemoData {
            history = DemoData.history
        } else {
            history = []
        }
    }

    @MainActor
    func loadRemoteData() async {
        isLoadingPresets = true
        isLoadingRules = true
        isLoadingCategories = true

        async let presetsResult: (PresetResponse, DataOrigin) = RemoteDataService.shared.fetch(endpointKey: "PresetURL", fallbackJSON: EmbeddedJSON.presets)
        async let rulesResult: (TaxRuleResponse, DataOrigin) = RemoteDataService.shared.fetch(endpointKey: "TaxRulesURL", fallbackJSON: EmbeddedJSON.taxRules)
        async let categoriesResult: (BudgetCategoryResponse, DataOrigin) = RemoteDataService.shared.fetch(endpointKey: "BudgetCategoriesURL", fallbackJSON: EmbeddedJSON.budgetCategories)

        let (presetsResponse, presetsOrigin) = await presetsResult
        let (rulesResponse, rulesOrigin) = await rulesResult
        let (categoriesResponse, categoriesOrigin) = await categoriesResult

        presets = presetsResponse.presets
        taxRules = rulesResponse.rules
        categories = categoriesResponse.categories
        presetOrigin = presetsOrigin
        self.rulesOrigin = rulesOrigin
        self.categoriesOrigin = categoriesOrigin

        if calculator.selectedPreset == nil {
            calculator.selectedPreset = presets.first
        }

        isLoadingPresets = false
        isLoadingRules = false
        isLoadingCategories = false
    }

    func addHistoryEntry(from result: CalculationResult, countryName: String) {
        let entry = HistoryEntry(date: Date(), countryName: countryName, gross: result.gross, net: result.net, currency: result.currency)
        history.insert(entry, at: 0)
    }

    func setDemoDataEnabled(_ enabled: Bool) {
        useDemoData = enabled
        seedDemoIfNeeded()
    }
}

enum DemoData {
    static let history: [HistoryEntry] = [
        HistoryEntry(date: Date().addingTimeInterval(-86400 * 3), countryName: "Germany (Berlin)", gross: 5200, net: 3320, currency: "EUR"),
        HistoryEntry(date: Date().addingTimeInterval(-86400 * 9), countryName: "United States (CA)", gross: 7000, net: 4700, currency: "USD"),
        HistoryEntry(date: Date().addingTimeInterval(-86400 * 15), countryName: "Spain (Madrid)", gross: 4800, net: 3220, currency: "EUR"),
        HistoryEntry(date: Date().addingTimeInterval(-86400 * 21), countryName: "Poland (Warsaw)", gross: 4500, net: 3150, currency: "PLN")
    ]
}
