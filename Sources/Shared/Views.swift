import SwiftUI
import WidgetKit

struct SpecRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 18)
            Text(title)
            Spacer(minLength: 8)
            Text(value).foregroundStyle(.secondary).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}

struct DiskBar: View {
    let specs: MacSpecs

    var body: some View {
        Capsule()
            .fill(.quaternary)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(specs.isDiskAlmostFull ? Color.red : Color.blue)
                        .frame(width: proxy.size.width * specs.diskUsed)
                        .widgetAccentable()
                }
            }
            .frame(height: 6)
            .accessibilityElement()
            .accessibilityLabel("Disk used")
            .accessibilityValue(specs.diskPercent)
    }
}

// A symbol goes with the red tint so the warning does not rely on color.
struct DiskStatus: View {
    let specs: MacSpecs

    var body: some View {
        HStack(spacing: 4) {
            if specs.isDiskAlmostFull {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.red)
                    .accessibilityLabel("Low disk space")
            }
            Text("\(specs.diskPercent) used of \(specs.diskTotal)").foregroundStyle(.secondary)
        }
        .font(.subheadline)
    }
}

struct Header: View {
    let specs: MacSpecs

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(specs.chip).font(.headline)
            Text(specs.system).font(.subheadline).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

struct MenuCard: View {
    let specs: MacSpecs

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Header(specs: specs)
            Divider()
            SpecRow(symbol: "memorychip", title: "Memory", value: specs.memory)
            SpecRow(symbol: "internaldrive", title: "Free disk", value: specs.diskFree)
            DiskBar(specs: specs)
            DiskStatus(specs: specs)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .frame(width: 270, alignment: .leading)
    }
}

struct SmallWidgetView: View {
    let specs: MacSpecs

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Disk", systemImage: "internaldrive").font(.subheadline).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(specs.diskFree).font(.title).bold().minimumScaleFactor(0.7).lineLimit(1)
            Text("free").font(.subheadline).foregroundStyle(.secondary)
            DiskBar(specs: specs)
            DiskStatus(specs: specs).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct MediumWidgetView: View {
    let specs: MacSpecs

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Header(specs: specs)
                Spacer(minLength: 0)
                Label(specs.memory, systemImage: "memorychip").font(.title3)
                Text("of memory").font(.subheadline).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Divider()
            SmallWidgetView(specs: specs)
        }
    }
}
