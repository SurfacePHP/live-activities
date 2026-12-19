import Foundation
import ActivityKit

@objc(SurfaceLiveActivitiesHandler)
public final class Bridge: NSObject {
    @objc(performOperation:arguments:completion:)
    public static func perform(_ op: String, arguments: NSDictionary, completion: @escaping (Any?, String?) -> Void) {
        guard let title = arguments["title"] as? String, !title.isEmpty, title.utf8.count <= 160,
              let progress = arguments["progress"] as? Double, (0...1).contains(progress),
              let id = arguments["id"] as? String else { completion(nil, "invalid_request"); return }
        Task { @MainActor in
            let state = SurfaceProgressAttributes.ContentState(title: title, progress: progress)
            let content = ActivityContent(state: state, staleDate: nil)
            if op == "start" {
                guard ActivityAuthorizationInfo().areActivitiesEnabled else { completion(nil, "disabled"); return }
                do {
                    let activity = try Activity.request(attributes: SurfaceProgressAttributes(), content: content, pushType: nil)
                    completion(activity.id, nil)
                } catch { completion(nil, "start_failed") }
                return
            }
            guard let activity = Activity<SurfaceProgressAttributes>.activities.first(where: { $0.id == id })
            else { completion(nil, "not_found"); return }
            switch op {
            case "update": await activity.update(content)
            case "end": await activity.end(content, dismissalPolicy: .immediate)
            default: completion(nil, "unknown_operation"); return
            }
            completion(id, nil)
        }
    }
}
