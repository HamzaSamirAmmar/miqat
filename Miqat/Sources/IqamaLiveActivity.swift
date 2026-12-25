import ActivityKit
import AppKit
import Foundation
import os

/// Keeps one Live Activity in step with the pending iqama: started after the
/// adhan when chosen in the settings, ended at the iqama. Needs macOS 27.3, the first release where
/// ActivityKit works for Mac apps.
@available(macOS 27.3, *)
@MainActor
final class IqamaLiveActivity {
    private var current: IqamaCalculator.Pending?
    private var warningColorHex: String?
    private var failed = false
    private let log = Logger(subsystem: "personal.hamza.miqat", category: "live-activity")

    /// False when starting failed or the user dismissed it.
    var isShowing: Bool {
        Activity<IqamaActivityAttributes>.activities.contains { $0.activityState == .active }
    }

    func sync(_ pending: IqamaCalculator.Pending?, today: [PrayerEntry], warningColorHex: String?) {
        guard pending != current || (failed && NSApp.isActive) else {
            recolor(warningColorHex)
            return
        }
        current = pending
        self.warningColorHex = warningColorHex
        failed = false

        // Also sweeps up activities left behind by a previous run.
        let stale = Activity<IqamaActivityAttributes>.activities
        Task {
            for activity in stale {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }

        guard let pending,
              let adhan = today.first(where: { $0.key == pending.prayer })?.date
        else { return }
        let attributes = IqamaActivityAttributes(
            prayerName: pending.prayer.displayName,
            iqamaLabel: Localization.shared.string("iqama.label"),
            isRightToLeft: Localization.shared.layoutDirection == .rightToLeft
        )
        let state = IqamaActivityAttributes.ContentState(
            adhan: adhan,
            iqama: pending.iqama,
            warningColorHex: warningColorHex
        )
        do {
            _ = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: pending.iqama)
            )
            log.notice("Started iqama activity")
        } catch {
            failed = true
            // The menu bar countdown still works, so only record why.
            log.error("Could not start iqama activity: \(String(describing: error), privacy: .public)")
        }
    }

    /// Updating, unlike starting, works while the app is in the background.
    private func recolor(_ hex: String?) {
        guard hex != warningColorHex else { return }
        warningColorHex = hex
        for activity in Activity<IqamaActivityAttributes>.activities {
            let old = activity.content.state
            let state = IqamaActivityAttributes.ContentState(
                adhan: old.adhan,
                iqama: old.iqama,
                warningColorHex: hex
            )
            Task {
                await activity.update(ActivityContent(state: state, staleDate: old.iqama))
            }
        }
    }
}
