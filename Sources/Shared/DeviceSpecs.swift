import Foundation
#if os(iOS)
import UIKit
#else
import IOKit.ps
#endif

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
    let cpuFraction: Double
    let cores: Int
    let thermal: String
    /// nil on Macs without a battery and in the simulator.
    let battery: Battery?
    /// nil on iOS: Apple does not allow showing the boot time there.
    let uptime: String?

    struct Battery {
        let fraction: Double
        let isCharging: Bool
    }

    var isDiskAlmostFull: Bool { diskFraction >= 0.9 }
    var memoryPercent: String { Self.percent(memoryFraction) }
    var diskPercent: String { Self.percent(diskFraction) }
    var cpuPercent: String { Self.percent(cpuFraction) }
    var batteryPercent: String? { battery.map { Self.percent($0.fraction) } }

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
            diskFraction: disk.total > 0 ? Double(disk.total - disk.free) / Double(disk.total) : 0,
            cpuFraction: cpuUsage(),
            cores: ProcessInfo.processInfo.activeProcessorCount,
            thermal: thermalState(),
            battery: readBattery(),
            uptime: readUptime()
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

    // Usage is a difference between two samples of the CPU tick counters.
    private static func cpuUsage() -> Double {
        // host_processor_info, because host_statistics is rate limited and repeats values.
        func ticks() -> (busy: UInt32, idle: UInt32) {
            var cpuCount: natural_t = 0
            var info: processor_info_array_t?
            var infoCount: mach_msg_type_number_t = 0
            guard host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &cpuCount, &info, &infoCount) == KERN_SUCCESS,
                  let info else { return (0, 0) }
            defer {
                vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: info)),
                              vm_size_t(infoCount) * vm_size_t(MemoryLayout<integer_t>.stride))
            }
            var busy: UInt32 = 0
            var idle: UInt32 = 0
            for cpu in 0..<Int(cpuCount) {
                let base = cpu * Int(CPU_STATE_MAX)
                for state in [CPU_STATE_USER, CPU_STATE_SYSTEM, CPU_STATE_NICE] {
                    busy &+= UInt32(bitPattern: info[base + Int(state)])
                }
                idle &+= UInt32(bitPattern: info[base + Int(CPU_STATE_IDLE)])
            }
            return (busy, idle)
        }
        let first = ticks()
        usleep(200_000)
        let second = ticks()
        let busy = Double(second.busy &- first.busy)
        let total = busy + Double(second.idle &- first.idle)
        return total > 0 ? busy / total : 0
    }

    private static func thermalState() -> String {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: "Normal"
        case .fair: "Fair"
        case .serious: "Serious"
        case .critical: "Critical"
        @unknown default: "Unknown"
        }
    }

    private static func readBattery() -> Battery? {
        #if os(iOS)
        // UIDevice is main actor only and widgets may read from another thread.
        let read: @MainActor @Sendable () -> (level: Float, state: Int) = {
            UIDevice.current.isBatteryMonitoringEnabled = true
            return (UIDevice.current.batteryLevel, UIDevice.current.batteryState.rawValue)
        }
        let value = Thread.isMainThread
            ? MainActor.assumeIsolated(read)
            : DispatchQueue.main.sync { MainActor.assumeIsolated(read) }
        guard value.level >= 0 else { return nil }
        return Battery(fraction: Double(value.level), isCharging: value.state == UIDevice.BatteryState.charging.rawValue)
        #else
        let info = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        for source in IOPSCopyPowerSourcesList(info).takeRetainedValue() as [CFTypeRef] {
            guard let details = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  details[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  let current = details[kIOPSCurrentCapacityKey] as? Int,
                  let max = details[kIOPSMaxCapacityKey] as? Int, max > 0 else { continue }
            return Battery(fraction: Double(current) / Double(max),
                           isCharging: details[kIOPSIsChargingKey] as? Bool ?? false)
        }
        return nil
        #endif
    }

    private static func readUptime() -> String? {
        #if os(iOS)
        return nil
        #else
        var boot = timeval()
        var size = MemoryLayout<timeval>.stride
        guard sysctlbyname("kern.boottime", &boot, &size, nil, 0) == 0 else { return nil }
        let seconds = Date().timeIntervalSince1970 - Double(boot.tv_sec)
        return Duration.seconds(seconds).formatted(
            .units(allowed: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 2)
                .locale(Locale(identifier: "en_US")))
        #endif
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
