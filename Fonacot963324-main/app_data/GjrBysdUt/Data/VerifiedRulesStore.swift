import Combine
import Foundation
import SwiftUI

final class VerifiedRulesStore: ObservableObject {
    @AppStorage("verifiedRuleIDs") private var storedIDs: String = ""

    @Published private(set) var ids: Set<String> = []

    init() {
        ids = Set(storedIDs.split(separator: ",").map(String.init))
    }

    func isVerified(_ id: String) -> Bool {
        ids.contains(id)
    }

    func toggle(_ id: String) {
        if ids.contains(id) {
            ids.remove(id)
        } else {
            ids.insert(id)
        }
        storedIDs = ids.joined(separator: ",")
    }
}
