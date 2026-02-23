import Foundation

protocol XPService {
    func awardXP(_ amount: Int, reason: String) async
    func calculateLevel(totalXP: Int) -> Int
    func xpNeededForNextLevel(totalXP: Int) -> Int
}

class MockXPService: XPService, ObservableObject {
    @Published var totalXP: Int = 0
    
    func awardXP(_ amount: Int, reason: String) async {
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1s delay
        totalXP += amount
        print("Awarded \(amount) XP for: \(reason)")
    }
    
    func calculateLevel(totalXP: Int) -> Int {
        let level = Int(sqrt(Double(totalXP) / 50.0))
        return max(1, level)
    }
    
    func xpNeededForNextLevel(totalXP: Int) -> Int {
        let currentLevel = calculateLevel(totalXP: totalXP)
        let nextLevelXP = (currentLevel + 1) * (currentLevel + 1) * 50
        return nextLevelXP - totalXP
    }
}
