import ActivityKit
import WidgetKit
import SwiftUI

@main struct SurfaceProgressWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SurfaceProgressAttributes.self) { context in
            ProgressView(context.state.title, value: context.state.progress).padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) { Text(context.state.title) }
                DynamicIslandExpandedRegion(.bottom) { ProgressView(value: context.state.progress) }
            } compactLeading: {
                Image(systemName: "clock")
            } compactTrailing: {
                Text(context.state.progress, format: .percent.precision(.fractionLength(0)))
            } minimal: {
                Image(systemName: "clock")
            }
        }
    }
}
