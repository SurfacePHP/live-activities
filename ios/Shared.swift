import ActivityKit

struct SurfaceProgressAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        let title: String
        let progress: Double
    }
}
