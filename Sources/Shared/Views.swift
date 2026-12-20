import SwiftUI
import WidgetKit

struct UsageBar: View {
    let fraction: Double
    var color = Color.blue

    var body: some View {
        Capsule()
            .fill(.quaternary)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(color)
                        .frame(width: proxy.size.width * min(max(fraction, 0), 1))
                        .widgetAccentable()
                }
            }
            .frame(height: 6)
            .accessibilityHidden(true)
    }
}

struct Metric: View {
    let symbol: String
    let title: String
    let value: String
    let caption: String
    let fraction: Double
    var warning: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(title, systemImage: symbol).font(.subheadline).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value).font(.title3).bold().monospacedDigit()
                Text(caption).font(.caption).foregroundStyle(.secondary)
                // A symbol goes with the red bar so the warning does not rely on color.
                if let warning {
                    Image(systemName: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.red)
                        .accessibilityLabel(warning)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            UsageBar(fraction: fraction, color: warning == nil ? .blue : .red)
        }
        .accessibilityElement(children: .combine)
    }
}

struct MemoryMetric: View {
    let specs: DeviceSpecs
    var compact = false

    var body: some View {
        Metric(symbol: "memorychip", title: "Memory", value: specs.memoryUsed,
               caption: compact ? "used" : "of \(specs.memoryTotal) used", fraction: specs.memoryFraction)
    }
}

struct DiskMetric: View {
    let specs: DeviceSpecs
    var compact = false

    var body: some View {
        Metric(symbol: "internaldrive", title: "Disk", value: specs.diskFree,
               caption: compact ? "free" : "free of \(specs.diskTotal)", fraction: specs.diskFraction,
               warning: specs.isDiskAlmostFull ? "Low disk space" : nil)
    }
}

struct Header: View {
    let specs: DeviceSpecs

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(specs.device).font(.headline)
            Text(specs.system).font(.subheadline).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

struct MenuCard: View {
    let specs: DeviceSpecs

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Header(specs: specs)
            Divider()
            MemoryMetric(specs: specs)
            DiskMetric(specs: specs)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .frame(width: 270, alignment: .leading)
    }
}

struct SmallWidgetView: View {
    let specs: DeviceSpecs

    var body: some View {
        VStack(alignment: .leading) {
            MemoryMetric(specs: specs, compact: true)
            Spacer(minLength: 8)
            DiskMetric(specs: specs, compact: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct MediumWidgetView: View {
    let specs: DeviceSpecs

    var body: some View {
        VStack(alignment: .leading) {
            Header(specs: specs)
            Spacer(minLength: 8)
            HStack(alignment: .top, spacing: 16) {
                MemoryMetric(specs: specs, compact: true).frame(maxWidth: .infinity, alignment: .leading)
                DiskMetric(specs: specs, compact: true).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
