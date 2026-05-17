import Foundation

extension Date {
    /// Returns a short English-style relative timestamp ("8 h ago",
    /// "2 min ago", "Just now"). Used in the feed post header.
    func relativeShort(now: Date = Date()) -> String {
        let interval = now.timeIntervalSince(self)
        if interval < 60 { return "Just now" }
        let minutes = Int(interval / 60)
        if minutes < 60 { return "\(minutes) min ago" }
        let hours = Int(interval / 3600)
        if hours < 24 { return "\(hours) h ago" }
        let days = Int(interval / 86400)
        return "\(days) d ago"
    }
}
