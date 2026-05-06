// Brainrot iOS Widget — Phase 15 (mock data).
//
// Three families share one Widget bundle:
//   - .systemSmall (2×2)         home
//   - .systemMedium (4×2)        home
//   - .accessoryRectangular      lock screen
//
// Phase 12 swaps the placeholder/snapshot/timeline data sources to read the
// JSON file written by the DeviceActivityReportExtension into the App Group
// container `group.com.brainrot.app`. Until then the entry is hardcoded.
//
// References:
//   https://developer.apple.com/documentation/widgetkit
//   https://developer.apple.com/documentation/widgetkit/creating-lock-screen-widgets-and-watch-complications

import SwiftUI
import WidgetKit

// MARK: - TimelineEntry

struct BrainrotEntry: TimelineEntry {
    let date: Date
    let emoji: String
    let level: String       // e.g. "Rotting"
    let screenTime: String  // e.g. "5h 23m"
    let delta: String       // e.g. "▲ 47m vs yesterday"
    let topApp: String      // e.g. "TikTok"
    let topAppTime: String  // e.g. "2h 14m"

    static let mock = BrainrotEntry(
        date: Date(),
        emoji: "😩",
        level: "Rotting",
        screenTime: "5h 23m",
        delta: "▲ 47m vs yesterday",
        topApp: "TikTok",
        topAppTime: "2h 14m"
    )
}

// MARK: - Provider

struct BrainrotProvider: TimelineProvider {
    func placeholder(in context: Context) -> BrainrotEntry { .mock }

    func getSnapshot(in context: Context, completion: @escaping (BrainrotEntry) -> Void) {
        completion(.mock)
    }

    /// Refresh ~ every 30 minutes; system can throttle further.
    func getTimeline(in context: Context, completion: @escaping (Timeline<BrainrotEntry>) -> Void) {
        let entry = BrainrotEntry.mock
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: entry.date) ?? entry.date
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Entry view

struct BrainrotWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BrainrotEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallHomeView(entry: entry)
        case .systemMedium:
            MediumHomeView(entry: entry)
        case .accessoryRectangular:
            LockRectangularView(entry: entry)
        default:
            SmallHomeView(entry: entry)
        }
    }
}

// MARK: - Small home (2×2)

private struct SmallHomeView: View {
    let entry: BrainrotEntry

    var body: some View {
        VStack(spacing: 4) {
            Text(entry.emoji).font(.system(size: 44))
            Text(entry.screenTime)
                .font(.system(size: 18, weight: .heavy))
                .lineLimit(1)
            Text(entry.level.uppercased())
                .font(.system(size: 9, weight: .heavy))
                .foregroundStyle(Color(red: 0.72, green: 0.45, blue: 0.10))
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
}

// MARK: - Medium home (4×2)

private struct MediumHomeView: View {
    let entry: BrainrotEntry

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 2) {
                Text(entry.emoji).font(.system(size: 50))
                Text(entry.level.uppercased())
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(Color(red: 0.72, green: 0.45, blue: 0.10))
                    .tracking(0.5)
            }
            .frame(width: 80)

            VStack(alignment: .leading, spacing: 2) {
                Text("TODAY")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(.secondary)
                    .tracking(0.5)
                Text(entry.screenTime)
                    .font(.system(size: 22, weight: .heavy))
                Text(entry.delta)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.red)
                Spacer().frame(height: 4)
                Text("\(entry.topApp) \(entry.topAppTime)")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Lock rectangular (iOS 16+)

private struct LockRectangularView: View {
    let entry: BrainrotEntry

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(entry.emoji).font(.system(size: 22))
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.screenTime).font(.headline)
                Text("\(entry.level) · \(entry.delta)")
                    .font(.caption2)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Widget bundle

@main
struct BrainrotWidget: Widget {
    let kind: String = "BrainrotWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BrainrotProvider()) { entry in
            // .containerBackground is required on iOS 17+ for both home and lock.
            // Reference: https://developer.apple.com/documentation/widgetkit/widget/containerbackground(for:alignment:content:)
            BrainrotWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Brainrot")
        .description("See your brainrot level at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
