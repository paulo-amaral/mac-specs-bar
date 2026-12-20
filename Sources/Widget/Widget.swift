import SwiftUI
import WidgetKit

struct Entry: TimelineEntry {
    let date = Date()
    let specs = DeviceSpecs.read()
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
            switch family {
            case .systemSmall: SmallWidgetView(specs: entry.specs)
            case .systemMedium: MediumWidgetView(specs: entry.specs)
            default: LargeWidgetView(specs: entry.specs)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct MacSpecsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MacSpecsWidget", provider: Provider()) { EntryView(entry: $0) }
            .configurationDisplayName("Specs")
            .description("CPU, memory, disk, battery and system info.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
