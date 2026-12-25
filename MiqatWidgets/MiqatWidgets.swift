import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MiqatWidgets: WidgetBundle {
    var body: some Widget {
        IqamaActivityWidget()
    }
}

struct IqamaActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IqamaActivityAttributes.self) { context in
            HStack {
                VStack(alignment: .leading) {
                    Text(context.attributes.prayerName).font(.headline)
                    Text(context.attributes.iqamaLabel).foregroundStyle(.secondary)
                }
                Spacer()
                countdown(context.state).font(.title)
            }
            .padding()
            .environment(\.layoutDirection, context.attributes.isRightToLeft ? .rightToLeft : .leftToRight)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.prayerName).font(.headline)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    countdown(context.state).font(.title2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(timerInterval: context.state.adhan...context.state.iqama, countsDown: true)
                }
            } compactLeading: {
                Text(context.attributes.prayerName)
            } compactTrailing: {
                countdown(context.state).frame(maxWidth: 52)
            } minimal: {
                countdown(context.state)
            }
        }
    }

    private func countdown(_ state: IqamaActivityAttributes.ContentState) -> some View {
        Text(timerInterval: state.adhan...state.iqama, countsDown: true)
            .monospacedDigit()
            .foregroundStyle(state.warningColorHex.map(color(hex:)) ?? .primary)
            .animation(.easeInOut(duration: 1), value: state.warningColorHex)
            .multilineTextAlignment(.trailing)
    }

    private func color(hex: String) -> Color {
        let value = UInt32(hex, radix: 16) ?? 0xFF3B30
        return Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
