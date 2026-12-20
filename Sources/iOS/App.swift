import SwiftUI
import WidgetKit

@main
struct DeviceSpecsApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 5)) { _ in
                let specs = DeviceSpecs.read()
                List {
                    Section("Device") {
                        LabeledContent("Model", value: specs.device)
                        LabeledContent("System", value: specs.system)
                    }
                    Section("Usage") {
                        CPUMetric(specs: specs)
                        MemoryMetric(specs: specs)
                        DiskMetric(specs: specs)
                        BatteryMetric(specs: specs)
                    }
                    Section("System") {
                        SystemRows(specs: specs)
                    }
                    Section("Add the Widget") {
                        Text("1. Touch and hold an empty area of the Home Screen.")
                        Text("2. Tap Edit, then Add Widget.")
                        Text("3. Search for Specs, choose a size and tap Add Widget.")
                    }
                }
            }
            .navigationTitle("Specs")
        }
        .onAppear { WidgetCenter.shared.reloadAllTimelines() }
    }
}
