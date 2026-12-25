import ActivityKit
import Foundation

/// Data of the adhan→iqama Live Activity, shared by the app and its widget
/// extension. Names are passed already localized: the extension can't read
/// the app's language setting.
@available(macOS 27.3, *)
struct IqamaActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        let adhan: Date
        let iqama: Date
        /// `RRGGBB` for the countdown once the iqama is near, else nil.
        let warningColorHex: String?
    }

    let prayerName: String
    let iqamaLabel: String
    let isRightToLeft: Bool
}
