import XCTest
import ViewInspector
import SwiftUI
@testable import GjrBysdUt

final class ViewInspectorTests: XCTestCase {
    override func setUpWithError() throws {
        try super.setUpWithError()
        let version = ProcessInfo.processInfo.operatingSystemVersion
        if version.majorVersion >= 26 {
            throw XCTSkip("ViewInspector crashes on iOS 26.x simulators; run these tests on iOS 17/18.")
        }
    }

    func testDashboardCompareAddsHistory() {
        let appState = AppState(loadRemote: false)
        let preset = CountryPreset(id: "us_ca", name: "United States (CA)", countryCode: "US", currency: "USD", baseRate: 0.2, socialRate: 0.08, localRate: 0.01, allowance: 1000, tags: ["Standard"])
        appState.presets = [preset]
        appState.calculator.selectedPreset = preset

        let view = DashboardView().environmentObject(appState)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "primary_button_Compare").button().tap())
        XCTAssertEqual(appState.history.count, 1)
    }

    func testDeductionsSliderUpdatesState() {
        let appState = AppState(loadRemote: false)
        let preset = CountryPreset(id: "us_ca", name: "United States (CA)", countryCode: "US", currency: "USD", baseRate: 0.2, socialRate: 0.08, localRate: 0.01, allowance: 1000, tags: ["Standard"])
        appState.calculator.selectedPreset = preset

        let view = DeductionsEditor(isPresented: .constant(true)).environmentObject(appState)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "toggle_retirement").toggle().tap())
        XCTAssertEqual(appState.calculator.deductions.retirementRate, 0.06, accuracy: 0.002)
    }

    func testSettingsToggleChangesDemoMode() {
        let appState = AppState(loadRemote: false)
        appState.useDemoData = false

        let view = SettingsView().environmentObject(appState)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "toggle_demo_data").toggle().tap())
        XCTAssertTrue(appState.useDemoData)
    }

    func testTaxRulesSearchFiltersList() {
        let appState = AppState(loadRemote: false)
        appState.taxRules = [
            TaxRule(id: "one", countryCode: "US", title: "Federal income tax brackets", summary: "Summary", effectiveDate: "2024-01-01", sources: ["https://example.com"]),
            TaxRule(id: "two", countryCode: "DE", title: "Social insurance contributions", summary: "Summary", effectiveDate: "2024-01-01", sources: ["https://example.com"])
        ]

        let viewModel = TaxRulesLibraryViewModel()
        let view = TaxRulesLibraryView(viewModel: viewModel).environmentObject(appState)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "rule_search").textField().setInput("Federal"))
        XCTAssertEqual(viewModel.query, "Federal")
    }

    func testRuleDetailTogglePersists() {
        let store = VerifiedRulesStore()
        let rule = TaxRule(id: "us", countryCode: "US", title: "Federal tax", summary: "Progressive brackets.", effectiveDate: "2024-01-01", sources: ["https://example.com"])
        let view = RuleDetailView(rule: rule, verifiedStore: store)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "rule_verified_toggle").toggle().tap())
        XCTAssertTrue(store.isVerified("us"))
    }

    func testHistoryFilterReducesRows() {
        let appState = AppState(loadRemote: false)
        let germanyId = UUID()
        let usId = UUID()
        appState.history = [
            HistoryEntry(id: germanyId, date: Date(), countryName: "Germany (Berlin)", gross: 5000, net: 3300, currency: "EUR"),
            HistoryEntry(id: usId, date: Date(), countryName: "United States (CA)", gross: 6000, net: 4200, currency: "USD")
        ]

        let viewModel = HistoryTimelineViewModel()
        let view = HistoryTimelineView(viewModel: viewModel).environmentObject(appState)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "history_filter_Germany (Berlin)").button().tap())
        XCTAssertEqual(viewModel.selectedFilter, "Germany (Berlin)")
    }

    func testBudgetPlannerSliderUpdatesAllocation() {
        let appState = AppState(loadRemote: false)
        let categories = [
            BudgetCategory(id: "housing", name: "Housing", defaultShare: 0.3, tone: .steady)
        ]
        appState.categories = categories
        let preset = CountryPreset(id: "us_ca", name: "United States (CA)", countryCode: "US", currency: "USD", baseRate: 0.2, socialRate: 0.08, localRate: 0.01, allowance: 1000, tags: ["Standard"])
        appState.calculator.selectedPreset = preset
        appState.calculator.grossInput = "5000"

        let viewModel = BudgetPlannerViewModel()
        viewModel.configure(categories: categories, total: appState.calculator.result().net)
        let view = BudgetPlannerView(viewModel: viewModel).environmentObject(appState)
        let inspected = try? view.inspect()
        XCTAssertNoThrow(try inspected?.find(viewWithAccessibilityIdentifier: "adjust_allocation_housing").button().tap())
        XCTAssertEqual(viewModel.allocations.first?.share ?? 0, 0.35, accuracy: 0.01)
    }
}

extension DashboardView: Inspectable {}
extension DeductionsEditor: Inspectable {}
extension SettingsView: Inspectable {}
extension TaxRulesLibraryView: Inspectable {}
extension RuleDetailView: Inspectable {}
extension HistoryTimelineView: Inspectable {}
extension BudgetPlannerView: Inspectable {}
