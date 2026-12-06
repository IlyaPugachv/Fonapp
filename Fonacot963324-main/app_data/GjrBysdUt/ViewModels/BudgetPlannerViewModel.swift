import Combine
import Foundation

final class BudgetPlannerViewModel: ObservableObject {
    @Published var allocations: [BudgetAllocation] = []
    @Published var planName: String = "Monthly Plan"

    func configure(categories: [BudgetCategory], total: Double) {
        allocations = categories.map { category in
            let amount = total * category.defaultShare
            return BudgetAllocation(category: category, amount: amount, share: category.defaultShare)
        }
    }

    func updateShare(for allocation: BudgetAllocation, share: Double, total: Double) {
        if let index = allocations.firstIndex(where: { $0.id == allocation.id }) {
            allocations[index].share = share
            allocations[index].amount = total * share
        }
    }

    func totalAllocated() -> Double {
        allocations.reduce(0) { $0 + $1.amount }
    }

    func buildPlan(currency: CurrencyCode) -> BudgetPlan {
        BudgetPlan(name: planName, allocations: allocations, total: totalAllocated(), currency: currency)
    }
}
