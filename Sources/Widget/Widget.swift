import SwiftUI
import WidgetKit

struct Entry: TimelineEntry {
    let date = Date()
    let specs = MacSpecs.read()
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry() }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(Entry()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry()], policy: .after(Date(timeIntervalSinceNow: 15 * 60))))
    }
}

struct EntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Entry

    var body: some View {
        Group {
            if family == .systemSmall {
                SmallWidgetView(specs: entry.specs)
            } else {
                MediumWidgetView(specs: entry.specs)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct MacSpecsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MacSpecsWidget", provider: Provider()) { EntryView(entry: $0) }
            .configurationDisplayName("Mac Specs")
            .description("Chip, memory, macOS and free disk space.")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}
