import XCTest
import SnapshotTesting
import SwiftUI
@testable import GjrBysdUt

final class SnapshotTests: XCTestCase {
    private let traits = UITraitCollection(traitsFrom: [
        UITraitCollection(displayScale: 3),
        UITraitCollection(userInterfaceStyle: .light),
        UITraitCollection(preferredContentSizeCategory: .large)
    ])

    func testDashboardSnapshot() {
        let appState = AppState(loadRemote: false)
        appState.presets = [
            CountryPreset(id: "us_ca", name: "United States (CA)", countryCode: "US", currency: "USD", baseRate: 0.2, socialRate: 0.08, localRate: 0.01, allowance: 1000, tags: ["Standard"]),
            CountryPreset(id: "de_berlin", name: "Germany (Berlin)", countryCode: "DE", currency: "EUR", baseRate: 0.21, socialRate: 0.09, localRate: 0.02, allowance: 1200, tags: ["Employee"])
        ]
        appState.calculator.selectedPreset = appState.presets.first

        let view = NavigationStack { DashboardView() }.environmentObject(appState)
        assertSnapshot(of: view, as: .image(layout: .device(config: .iPhoneSe), traits: traits))
    }

    func testBudgetPlannerSnapshot() {
        let appState = AppState(loadRemote: false)
        appState.categories = [
            BudgetCategory(id: "housing", name: "Housing", defaultShare: 0.35, tone: .steady),
            BudgetCategory(id: "food", name: "Food", defaultShare: 0.18, tone: .mindful),
            BudgetCategory(id: "savings", name: "Savings", defaultShare: 0.2, tone: .ambitious)
        ]
        let preset = CountryPreset(id: "us_ca", name: "United States (CA)", countryCode: "US", currency: "USD", baseRate: 0.2, socialRate: 0.08, localRate: 0.01, allowance: 1000, tags: ["Standard"])
        appState.calculator.selectedPreset = preset
        appState.calculator.grossInput = "5000"

        let view = NavigationStack { BudgetPlannerView() }.environmentObject(appState)
        assertSnapshot(of: view, as: .image(layout: .device(config: .iPhoneSe), traits: traits))
    }

    func testHistorySnapshot() {
        let appState = AppState(loadRemote: false)
        let referenceDate = Date(timeIntervalSince1970: 1_767_268_800) // January 1, 2026 at noon UTC
        appState.history = [
            HistoryEntry(date: referenceDate, countryName: "Germany (Berlin)", gross: 5000, net: 3300, currency: "EUR"),
            HistoryEntry(date: referenceDate.addingTimeInterval(-86400 * 7), countryName: "United States (CA)", gross: 6000, net: 4200, currency: "USD")
        ]

        let view = NavigationStack { HistoryTimelineView() }.environmentObject(appState)
        assertSnapshot(of: view, as: .image(layout: .device(config: .iPhoneSe), traits: traits))
    }
}
