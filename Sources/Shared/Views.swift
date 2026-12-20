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

struct CPUMetric: View {
    let specs: DeviceSpecs

    var body: some View {
        Metric(symbol: "cpu", title: "CPU", value: specs.cpuPercent,
               caption: "in use", fraction: specs.cpuFraction)
    }
}

struct BatteryMetric: View {
    let specs: DeviceSpecs

    var body: some View {
        if let battery = specs.battery, let percent = specs.batteryPercent {
            Metric(symbol: battery.isCharging ? "battery.100percent.bolt" : "battery.100percent",
                   title: "Battery", value: percent,
                   caption: battery.isCharging ? "charging" : "left", fraction: battery.fraction,
                   warning: battery.fraction <= 0.2 && !battery.isCharging ? "Low battery" : nil)
        }
    }
}

struct MetricGrid: View {
    let specs: DeviceSpecs

    var body: some View {
        Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 10) {
            GridRow {
                CPUMetric(specs: specs)
                MemoryMetric(specs: specs, compact: true)
            }
            GridRow {
                DiskMetric(specs: specs, compact: true)
                BatteryMetric(specs: specs)
            }
        }
    }
}

struct SpecRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).frame(width: 18)
            Text(title)
            Spacer(minLength: 8)
            Text(value).monospacedDigit()
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .combine)
    }
}

struct SystemRows: View {
    let specs: DeviceSpecs

    var body: some View {
        SpecRow(symbol: "square.grid.2x2", title: "CPU cores", value: "\(specs.cores)")
        SpecRow(symbol: "memorychip", title: "Installed memory", value: specs.memoryTotal)
        SpecRow(symbol: "internaldrive", title: "Disk size", value: specs.diskTotal)
        SpecRow(symbol: "thermometer.medium", title: "Thermal state", value: specs.thermal)
        if let uptime = specs.uptime {
            SpecRow(symbol: "clock", title: "Uptime", value: uptime)
        }
    }
}

// Shared by the menu and the large widget.
struct DetailsView: View {
    let specs: DeviceSpecs

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Header(specs: specs)
            Divider()
            MetricGrid(specs: specs)
            Divider()
            SystemRows(specs: specs)
        }
    }
}

struct MenuCard: View {
    let specs: DeviceSpecs

    var body: some View {
        DetailsView(specs: specs)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .frame(width: 300, alignment: .leading)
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
        MetricGrid(specs: specs).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct LargeWidgetView: View {
    let specs: DeviceSpecs

    var body: some View {
        DetailsView(specs: specs).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
