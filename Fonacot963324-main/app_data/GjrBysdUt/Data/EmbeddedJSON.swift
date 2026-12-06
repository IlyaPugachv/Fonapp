import Foundation

enum EmbeddedJSON {
    static let presets = """
    {
      "presets": [
        {
          "id": "us_ca",
          "name": "United States (CA)",
          "countryCode": "US",
          "currency": "USD",
          "baseRate": 0.22,
          "socialRate": 0.0765,
          "localRate": 0.010,
          "allowance": 1300,
          "tags": ["Resident", "Standard"]
        },
        {
          "id": "de_berlin",
          "name": "Germany (Berlin)",
          "countryCode": "DE",
          "currency": "EUR",
          "baseRate": 0.21,
          "socialRate": 0.094,
          "localRate": 0.020,
          "allowance": 1200,
          "tags": ["Employee", "Solidarity"]
        },
        {
          "id": "pl_warsaw",
          "name": "Poland (Warsaw)",
          "countryCode": "PL",
          "currency": "PLN",
          "baseRate": 0.17,
          "socialRate": 0.085,
          "localRate": 0.012,
          "allowance": 900,
          "tags": ["Standard", "No Church Tax"]
        },
        {
          "id": "es_madrid",
          "name": "Spain (Madrid)",
          "countryCode": "ES",
          "currency": "EUR",
          "baseRate": 0.19,
          "socialRate": 0.0635,
          "localRate": 0.015,
          "allowance": 1100,
          "tags": ["Standard", "Regional"]
        },
        {
          "id": "ua_kyiv",
          "name": "Ukraine (Kyiv)",
          "countryCode": "UA",
          "currency": "UAH",
          "baseRate": 0.18,
          "socialRate": 0.015,
          "localRate": 0.015,
          "allowance": 500,
          "tags": ["Employee", "Military Levy"]
        }
      ]
    }
    """

    static let taxRules = """
    {
      "rules": [
        {
          "id": "us_federal_2024",
          "countryCode": "US",
          "title": "Federal income tax brackets",
          "summary": "Progressive brackets with standard deduction applied before rates.",
          "effectiveDate": "2024-01-01",
          "sources": ["https://www.irs.gov/credits-deductions"]
        },
        {
          "id": "de_social_2024",
          "countryCode": "DE",
          "title": "Social insurance contributions",
          "summary": "Pension, health, care, and unemployment contributions.",
          "effectiveDate": "2024-01-01",
          "sources": ["https://www.bmas.de/EN/Services/Press/sozialversicherung.html"]
        },
        {
          "id": "pl_health_2024",
          "countryCode": "PL",
          "title": "Health insurance base",
          "summary": "Health insurance is calculated on taxable income with capped deductions.",
          "effectiveDate": "2024-01-01",
          "sources": ["https://www.gov.pl/web/finance"]
        },
        {
          "id": "es_irpf_2024",
          "countryCode": "ES",
          "title": "IRPF withholding guide",
          "summary": "Withholding rates adjusted by region and family status.",
          "effectiveDate": "2024-01-01",
          "sources": ["https://www.agenciatributaria.es/AEAT.internet/en_gb/Inicio.shtml"]
        },
        {
          "id": "ua_income_2024",
          "countryCode": "UA",
          "title": "Income tax and military levy",
          "summary": "Income tax with an additional military levy for employees.",
          "effectiveDate": "2024-01-01",
          "sources": ["https://tax.gov.ua/en/"]
        }
      ]
    }
    """

    static let budgetCategories = """
    {
      "categories": [
        {"id": "housing", "name": "Housing", "defaultShare": 0.35, "tone": "steady"},
        {"id": "food", "name": "Food", "defaultShare": 0.18, "tone": "mindful"},
        {"id": "transport", "name": "Transport", "defaultShare": 0.12, "tone": "steady"},
        {"id": "savings", "name": "Savings", "defaultShare": 0.20, "tone": "ambitious"},
        {"id": "lifestyle", "name": "Lifestyle", "defaultShare": 0.10, "tone": "mindful"},
        {"id": "health", "name": "Health", "defaultShare": 0.05, "tone": "steady"}
      ]
    }
    """
}

struct PresetResponse: Codable {
    let presets: [CountryPreset]
}

struct TaxRuleResponse: Codable {
    let rules: [TaxRule]
}

struct BudgetCategoryResponse: Codable {
    let categories: [BudgetCategory]
}
