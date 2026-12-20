import Foundation

// Native APIs instead of shell commands: the widgets run sandboxed.
struct DeviceSpecs {
    let device: String
    let system: String
    let memoryUsed: String
    let memoryTotal: String
    let memoryFraction: Double
    let diskFree: String
    let diskTotal: String
    let diskFraction: Double

    var isDiskAlmostFull: Bool { diskFraction >= 0.9 }
    var memoryPercent: String { Self.percent(memoryFraction) }
    var diskPercent: String { Self.percent(diskFraction) }

    static func read() -> DeviceSpecs {
        let memoryTotal = Int64(ProcessInfo.processInfo.physicalMemory)
        let memoryUsed = usedMemory()
        let disk = diskSpace()
        return DeviceSpecs(
            device: deviceName(),
            system: systemName(),
            memoryUsed: ByteCountFormatter.string(fromByteCount: memoryUsed, countStyle: .memory),
            memoryTotal: ByteCountFormatter.string(fromByteCount: memoryTotal, countStyle: .memory),
            memoryFraction: Double(memoryUsed) / Double(memoryTotal),
            diskFree: ByteCountFormatter.string(fromByteCount: disk.free, countStyle: .file),
            diskTotal: ByteCountFormatter.string(fromByteCount: disk.total, countStyle: .file),
            diskFraction: disk.total > 0 ? Double(disk.total - disk.free) / Double(disk.total) : 0
        )
    }

    private static func percent(_ fraction: Double) -> String {
        fraction.formatted(.percent.precision(.fractionLength(0)))
    }

    // Same sum as "Memory Used" in Activity Monitor: app memory, wired and compressed.
    private static func usedMemory() -> Int64 {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)
        let status = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        var pageSize: vm_size_t = 0
        guard status == KERN_SUCCESS, host_page_size(mach_host_self(), &pageSize) == KERN_SUCCESS else { return 0 }
        let pages = Int64(stats.internal_page_count) - Int64(stats.purgeable_count)
            + Int64(stats.wire_count) + Int64(stats.compressor_page_count)
        return pages * Int64(pageSize)
    }

    private static func diskSpace() -> (free: Int64, total: Int64) {
        let home = URL(fileURLWithPath: NSHomeDirectory())
        #if os(iOS)
        // What the Settings app reports: includes space iOS can purge on demand.
        let values = try? home.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey])
        let free = values?.volumeAvailableCapacityForImportantUsage ?? 0
        #else
        let values = try? home.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
        let free = Int64(values?.volumeAvailableCapacity ?? 0)
        #endif
        return (free, Int64(values?.volumeTotalCapacity ?? 0))
    }

    private static func sysctlString(_ name: String) -> String {
        var size = 0
        sysctlbyname(name, nil, &size, nil, 0)
        var buffer = [UInt8](repeating: 0, count: size)
        sysctlbyname(name, &buffer, &size, nil, 0)
        return String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
    }

    private static func deviceName() -> String {
        #if os(iOS)
        // iOS does not expose the chip name, only the model identifier.
        ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? sysctlString("hw.machine")
        #else
        sysctlString("machdep.cpu.brand_string")
        #endif
    }

    private static func systemName() -> String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        #if os(iOS)
        let name = deviceName().hasPrefix("iPad") ? "iPadOS" : "iOS"
        #else
        let name = "macOS"
        #endif
        return "\(name) \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }
}
