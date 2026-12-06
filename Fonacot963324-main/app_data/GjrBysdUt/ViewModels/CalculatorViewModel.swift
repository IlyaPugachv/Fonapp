import Combine
import Foundation

final class CalculatorViewModel: ObservableObject {
    @Published var grossInput: String = "6000"
    @Published var selectedPreset: CountryPreset?
    @Published var deductions = DeductionsProfile(retirementRate: 0.04, insuranceRate: 0.02, benefits: 120)
    @Published var lastSavedScenario: Scenario?

    var grossAmount: Double {
        var digits = grossInput.filter { "0123456789.,".contains($0) }
        if let comma = digits.lastIndex(of: ",") {
            let usesDecimalComma = digits.lastIndex(of: ".").map { comma > $0 }
                ?? (Locale.current.decimalSeparator == "," || digits[comma...].count <= 3)
            if usesDecimalComma {
                digits.removeAll { $0 == "." }
                digits = digits.replacingOccurrences(of: ",", with: ".")
            } else {
                digits.removeAll { $0 == "," }
            }
        }
        guard let amount = Double(digits), amount.isFinite else { return 0 }
        return amount
    }

    func result() -> CalculationResult {
        result(for: grossAmount)
    }

    func result(for grossAmount: Double) -> CalculationResult {
        guard let preset = selectedPreset else {
            return CalculationResult(gross: grossAmount, net: grossAmount, currency: "", items: [])
        }

        let baseTax = max(0, grossAmount - preset.allowance) * preset.baseRate
        let socialTax = grossAmount * preset.socialRate
        let localTax = grossAmount * preset.localRate
        let retirement = grossAmount * deductions.retirementRate
        let insurance = grossAmount * deductions.insuranceRate
        let benefits = deductions.benefits

        let items = [
            DeductionItem(name: "Base tax", amount: baseTax),
            DeductionItem(name: "Social contributions", amount: socialTax),
            DeductionItem(name: "Local levy", amount: localTax),
            DeductionItem(name: "Retirement", amount: retirement),
            DeductionItem(name: "Insurance", amount: insurance),
            DeductionItem(name: "Benefits", amount: benefits)
        ]

        let totalDeductions = items.reduce(0) { $0 + $1.amount }
        let net = max(0, grossAmount - totalDeductions)
        return CalculationResult(gross: grossAmount, net: net, currency: preset.currency, items: items)
    }

    func saveScenario(name: String) {
        guard let preset = selectedPreset else { return }
        lastSavedScenario = Scenario(name: name, gross: grossAmount, preset: preset, deductions: deductions)
    }
}
