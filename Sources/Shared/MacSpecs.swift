import Foundation

// Native APIs instead of shell commands: the widget runs sandboxed.
struct MacSpecs {
    let chip: String
    let memory: String
    let system: String
    let diskFree: String
    let diskTotal: String
    let diskUsed: Double

    var isDiskAlmostFull: Bool { diskUsed >= 0.9 }
    var diskPercent: String { diskUsed.formatted(.percent.precision(.fractionLength(0))) }

    static func read() -> MacSpecs {
        var size = 0
        sysctlbyname("machdep.cpu.brand_string", nil, &size, nil, 0)
        var brand = [UInt8](repeating: 0, count: size)
        sysctlbyname("machdep.cpu.brand_string", &brand, &size, nil, 0)

        let version = ProcessInfo.processInfo.operatingSystemVersion
        let volume = try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
        let total = Int64(volume?.volumeTotalCapacity ?? 0)
        let free = Int64(volume?.volumeAvailableCapacity ?? 0)

        return MacSpecs(
            chip: String(decoding: brand.prefix { $0 != 0 }, as: UTF8.self),
            memory: ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .memory),
            system: "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)",
            diskFree: ByteCountFormatter.string(fromByteCount: free, countStyle: .file),
            diskTotal: ByteCountFormatter.string(fromByteCount: total, countStyle: .file),
            diskUsed: total > 0 ? Double(total - free) / Double(total) : 0
        )
    }
}
