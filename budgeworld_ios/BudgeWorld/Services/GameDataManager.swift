import Foundation
import SwiftUI
import Combine

class GameDataManager: ObservableObject {
    static let shared = GameDataManager()

    @AppStorage("user_stars") private var storedStars: Int = 50
    @Published var stars: Int = 50

    private init() {
        self.stars = self.storedStars
    }

    func addStars(_ amount: Int) {
        stars += amount
        storedStars = stars
    }

    func spendStars(_ amount: Int) -> Bool {
        if stars >= amount {
            stars -= amount
            storedStars = stars
            return true
        }
        return false
    }

    func resetStars() {
        stars = 50
        storedStars = 50
    }
}
