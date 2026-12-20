import ActivityKit
import Foundation

struct PastaActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endTime: Date
        var totalSeconds: TimeInterval
        var levelLabel: String
        var isPaused: Bool
        var pausedRemaining: TimeInterval
    }

    var brand: String
    var shape: String
}