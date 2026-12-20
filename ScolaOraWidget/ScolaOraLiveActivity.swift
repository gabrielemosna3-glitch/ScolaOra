import ActivityKit
import WidgetKit
import SwiftUI

private let islandSurface = Color(red: 27/255, green: 28/255, blue: 26/255)
private let islandContainer = Color(red: 48/255, green: 49/255, blue: 47/255)
private let tomatoRed = Color(red: 217/255, green: 56/255, blue: 41/255)
private let offWhite = Color(red: 250/255, green: 248/255, blue: 245/255)

@main
struct ScolaOraWidgetBundle: WidgetBundle {
    var body: some Widget {
        ScolaOraLiveActivity()
    }
}

struct ScolaOraLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PastaActivityAttributes.self) { context in
            // Lock Screen Live Activity
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(tomatoRed).frame(width: 40, height: 40)
                        Image(systemName: "timer")
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(context.attributes.brand) · \(context.attributes.shape)")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(offWhite)
                            .lineLimit(1)
                        Text("ScolaOra · \(context.state.levelLabel)")
                            .font(.system(size: 13))
                            .foregroundColor(offWhite.opacity(0.75))
                    }
                    Spacer()
                    if context.state.isPaused {
                        Text(formatTime(context.state.pausedRemaining))
                            .font(.system(size: 20, weight: .bold).monospacedDigit())
                            .foregroundColor(offWhite)
                    } else {
                        Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                            .font(.system(size: 20, weight: .bold).monospacedDigit())
                            .foregroundColor(offWhite)
                            .multilineTextAlignment(.trailing)
                    }
                }
                ProgressView(value: progressValue(for: context.state))
                    .tint(tomatoRed)
                    .background(islandContainer)
            }
            .padding(16)
            .activityBackgroundTint(islandSurface)
            .activitySystemActionForegroundColor(offWhite)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        ZStack {
                            Circle().fill(tomatoRed).frame(width: 34, height: 34)
                            Image(systemName: "fork.knife")
                                .foregroundColor(.white)
                                .font(.system(size: 14, weight: .bold))
                        }
                        VStack(alignment: .leading) {
                            Text(context.attributes.brand)
                                .font(.caption2)
                                .foregroundColor(offWhite.opacity(0.7))
                            Text(context.attributes.shape)
                                .font(.subheadline.bold())
                                .foregroundColor(offWhite)
                                .lineLimit(1)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing) {
                        if context.state.isPaused {
                            Text(formatTime(context.state.pausedRemaining))
                                .font(.title3.bold().monospacedDigit())
                                .foregroundColor(offWhite)
                        } else {
                            Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                                .font(.title3.bold().monospacedDigit())
                                .foregroundColor(offWhite)
                                .multilineTextAlignment(.trailing)
                        }
                        Text(context.state.levelLabel)
                            .font(.caption2)
                            .foregroundColor(offWhite.opacity(0.75))
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: progressValue(for: context.state))
                        .tint(tomatoRed)
                        .padding(.top, 6)
                }
            } compactLeading: {
                ZStack {
                    Circle().fill(tomatoRed).frame(width: 22, height: 22)
                    Image(systemName: "timer")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }
            } compactTrailing: {
                if context.state.isPaused {
                    Text(formatTime(context.state.pausedRemaining))
                        .font(.caption.bold().monospacedDigit())
                        .foregroundColor(offWhite)
                } else {
                    Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                        .font(.caption.bold().monospacedDigit())
                        .foregroundColor(offWhite)
                        .frame(maxWidth: 48)
                }
            } minimal: {
                Image(systemName: "timer")
                    .foregroundColor(tomatoRed)
            }
        }
    }

    private func progressValue(for state: PastaActivityAttributes.ContentState) -> Double {
        guard state.totalSeconds > 0 else { return 0 }
        let remaining = state.isPaused ? state.pausedRemaining : max(0, state.endTime.timeIntervalSinceNow)
        return max(0, min(1, 1.0 - (remaining / state.totalSeconds)))
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}