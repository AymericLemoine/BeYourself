import Foundation

extension Date {
    /// Returns a short French-style relative timestamp ("Il y a 8 h",
    /// "Il y a 2 min", "À l'instant"). Used in the feed post header.
    func relativeFR(now: Date = Date()) -> String {
        let interval = now.timeIntervalSince(self)
        if interval < 60 { return "À l'instant" }
        let minutes = Int(interval / 60)
        if minutes < 60 { return "Il y a \(minutes) min" }
        let hours = Int(interval / 3600)
        if hours < 24 { return "Il y a \(hours) h" }
        let days = Int(interval / 86400)
        return "Il y a \(days) j"
    }
}
