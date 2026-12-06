import Foundation

typealias CurrencyCode = String

enum DataOrigin: String {
    case remote = "Remote"
    case local = "Local"
}

struct CountryPreset: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let countryCode: String
    let currency: CurrencyCode
    let baseRate: Double
    let socialRate: Double
    let localRate: Double
    let allowance: Double
    let tags: [String]
}

struct TaxRule: Identifiable, Codable, Equatable {
    let id: String
    let countryCode: String
    let title: String
    let summary: String
    let effectiveDate: String
    let sources: [String]
}

struct BudgetCategory: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let defaultShare: Double
    let tone: CategoryTone
}

enum CategoryTone: String, Codable {
    case steady
    case mindful
    case ambitious
}

struct DeductionItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let amount: Double
}

struct CalculationResult: Equatable {
    let gross: Double
    let net: Double
    let currency: CurrencyCode
    let items: [DeductionItem]
}

struct BudgetAllocation: Identifiable, Equatable {
    let id = UUID()
    let category: BudgetCategory
    var amount: Double
    var share: Double
}

struct BudgetPlan: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let allocations: [BudgetAllocation]
    let total: Double
    let currency: CurrencyCode
}

struct HistoryEntry: Identifiable, Equatable {
    let id: UUID
    let date: Date
    let countryName: String
    let gross: Double
    let net: Double
    let currency: CurrencyCode

    init(id: UUID = UUID(), date: Date, countryName: String, gross: Double, net: Double, currency: CurrencyCode) {
        self.id = id
        self.date = date
        self.countryName = countryName
        self.gross = gross
        self.net = net
        self.currency = currency
    }
}

struct Scenario: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let gross: Double
    let preset: CountryPreset
    let deductions: DeductionsProfile
}

struct DeductionsProfile: Equatable {
    var retirementRate: Double
    var insuranceRate: Double
    var benefits: Double
}

struct InsightMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let trend: String
}

struct TrendPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
}
