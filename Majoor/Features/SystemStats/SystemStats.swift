import Foundation
import Combine
import Darwin
import IOKit
import IOKit.ps

// MARK: - Snapshot types

struct CPUStats {
    var total: Double = 0              // 0...1
    var perCore: [Double] = []         // 0...1, in kernel CPU order
}

struct MemoryStats {
    var total: UInt64 = ProcessInfo.processInfo.physicalMemory
    var app: UInt64 = 0
    var wired: UInt64 = 0
    var compressed: UInt64 = 0
    var pressure: Pressure = .normal
    var used: UInt64 { app + wired + compressed }

    enum Pressure { case normal, warning, critical }
}

struct DiskStats {
    var free: Int64 = 0
    var total: Int64 = 0
    var readPerSec: Double = 0
    var writePerSec: Double = 0
}

struct BatteryStats {
    var percent: Int = 0
    var isCharging = false
    var onAC = false
    var cycles: Int?
    var health: Int?                   // percent of design capacity
}

// MARK: - Controller

/// Samples CPU, memory, GPU, network, disk and battery once a second while
/// someone is looking: the Stats tab is open, or the compact readout is
/// enabled on the closed notch. Otherwise the timer is stopped.
@MainActor
final class SystemStatsController: ObservableObject {
    static let shared = SystemStatsController()
    static let historyLength = 40

    @Published private(set) var cpu = CPUStats()
    @Published private(set) var memory = MemoryStats()
    @Published private(set) var gpu: Double?           // nil when unreadable
    @Published private(set) var netDown: Double = 0    // bytes/s
    @Published private(set) var netUp: Double = 0
    @Published private(set) var disk = DiskStats()
    @Published private(set) var battery: BatteryStats?

    @Published private(set) var cpuHistory: [Double] = []
    @Published private(set) var memHistory: [Double] = []
    @Published private(set) var gpuHistory: [Double] = []
    @Published private(set) var downHistory: [Double] = []
    @Published private(set) var upHistory: [Double] = []

    /// Show CPU and RAM on the collapsed notch. Keeps sampling running.
    @Published var showInNotch: Bool {
        didSet {
            UserDefaults.standard.set(showInNotch, forKey: Self.showKey)
            updateRunning()
        }
    }

    let chipName: String = SystemStatsController.sysctlString("machdep.cpu.brand_string") ?? "Mac"
    let gpuCores: Int? = SystemStatsController.readGPUCoreCount()
    /// e.g. "6 Super · 12 Performance" or "4 Performance · 4 Efficiency",
    /// using the core-type names macOS itself reports.
    let coreLayout: String = SystemStatsController.readCoreLayout()

    private static let showKey = "systemStats.showInNotch"
    private var timer: Timer?
    private var tick = 0
    private var bag = Set<AnyCancellable>()

    private var prevCPUTicks: [(busy: UInt32, total: UInt32)] = []
    private var prevNet: (rx: UInt64, tx: UInt64, at: Date)?
    private var prevDisk: (r: UInt64, w: UInt64, at: Date)?

    private init() {
        showInNotch = UserDefaults.standard.bool(forKey: Self.showKey)
        let notch = NotchState.shared
        notch.$isExpanded.combineLatest(notch.$tab)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _ in self?.updateRunning() }
            .store(in: &bag)
    }

    private var statsTabVisible: Bool {
        NotchState.shared.isExpanded && NotchState.shared.tab == .stats
    }

    private func updateRunning() {
        let want = statsTabVisible || showInNotch
        if want, timer == nil {
            sample()
            let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
                Task { @MainActor in self?.sample() }
            }
            RunLoop.main.add(t, forMode: .common)
            timer = t
        } else if !want, let t = timer {
            t.invalidate()
            timer = nil
            // Fresh deltas next time instead of one huge averaged spike.
            prevCPUTicks = []
            prevNet = nil
            prevDisk = nil
        }
    }

    // MARK: Sampling

    private func sample() {
        let fullDetail = statsTabVisible
        sampleCPU()
        sampleMemory()
        if fullDetail || tick == 0 {
            gpu = Self.readGPUUtilization()
            sampleNetwork()
            if tick % 2 == 0 { sampleDiskIO() }
            if tick % 5 == 0 || disk.total == 0 { sampleDiskSpace() }
            if tick % 30 == 0 || battery == nil { battery = Self.readBattery() }
        }
        tick += 1

        push(&cpuHistory, cpu.total)
        push(&memHistory, Double(memory.used) / Double(max(memory.total, 1)))
        push(&gpuHistory, gpu ?? 0)
        push(&downHistory, netDown)
        push(&upHistory, netUp)
    }

    private func push(_ arr: inout [Double], _ v: Double) {
        arr.append(v)
        if arr.count > Self.historyLength { arr.removeFirst(arr.count - Self.historyLength) }
    }

    private func sampleCPU() {
        var numCPU: natural_t = 0
        var info: processor_info_array_t?
        var count: mach_msg_type_number_t = 0
        guard host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &numCPU, &info, &count) == KERN_SUCCESS,
              let info else { return }
        defer {
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info),
                          vm_size_t(Int(count) * MemoryLayout<integer_t>.stride))
        }

        var ticks: [(busy: UInt32, total: UInt32)] = []
        for i in 0..<Int(numCPU) {
            let base = Int(CPU_STATE_MAX) * i
            let user = UInt32(bitPattern: info[base + Int(CPU_STATE_USER)])
            let sys = UInt32(bitPattern: info[base + Int(CPU_STATE_SYSTEM)])
            let nice = UInt32(bitPattern: info[base + Int(CPU_STATE_NICE)])
            let idle = UInt32(bitPattern: info[base + Int(CPU_STATE_IDLE)])
            let busy = user &+ sys &+ nice
            ticks.append((busy, busy &+ idle))
        }

        if prevCPUTicks.count == ticks.count {
            var perCore: [Double] = []
            var busySum = 0.0, totalSum = 0.0
            for (now, old) in zip(ticks, prevCPUTicks) {
                let b = Double(now.busy &- old.busy)
                let t = Double(now.total &- old.total)
                perCore.append(t > 0 ? min(1, b / t) : 0)
                busySum += b
                totalSum += t
            }
            cpu = CPUStats(total: totalSum > 0 ? busySum / totalSum : 0,
                           perCore: perCore)
        }
        prevCPUTicks = ticks
    }

    private func sampleMemory() {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { return }
        let page = UInt64(getpagesize())
        var m = MemoryStats()
        let internalPages = UInt64(stats.internal_page_count)
        let purgeable = UInt64(stats.purgeable_count)
        m.app = (internalPages > purgeable ? internalPages - purgeable : 0) * page
        m.wired = UInt64(stats.wire_count) * page
        m.compressed = UInt64(stats.compressor_page_count) * page
        switch Self.sysctlInt("kern.memorystatus_vm_pressure_level") ?? 1 {
        case 4: m.pressure = .critical
        case 2: m.pressure = .warning
        default: m.pressure = .normal
        }
        memory = m
    }

    private func sampleNetwork() {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return }
        defer { freeifaddrs(ifaddr) }

        var rx: UInt64 = 0, tx: UInt64 = 0
        for p in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let ifa = p.pointee
            guard let addr = ifa.ifa_addr, addr.pointee.sa_family == UInt8(AF_LINK),
                  let data = ifa.ifa_data else { continue }
            let name = String(cString: ifa.ifa_name)
            guard name.hasPrefix("en") else { continue }   // Wi-Fi + Ethernet
            let d = data.assumingMemoryBound(to: if_data.self).pointee
            rx += UInt64(d.ifi_ibytes)
            tx += UInt64(d.ifi_obytes)
        }

        let now = Date()
        if let prev = prevNet {
            let dt = max(now.timeIntervalSince(prev.at), 0.001)
            // Counters are 32-bit per interface; treat a wrap as no traffic.
            netDown = rx >= prev.rx ? Double(rx - prev.rx) / dt : 0
            netUp = tx >= prev.tx ? Double(tx - prev.tx) / dt : 0
        }
        prevNet = (rx, tx, now)
    }

    private func sampleDiskSpace() {
        let url = URL(fileURLWithPath: "/")
        guard let v = try? url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey,
                                                        .volumeTotalCapacityKey]) else { return }
        disk.free = v.volumeAvailableCapacityForImportantUsage ?? 0
        disk.total = Int64(v.volumeTotalCapacity ?? 0)
    }

    private func sampleDiskIO() {
        var iter: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOBlockStorageDriver"), &iter) == KERN_SUCCESS else { return }
        defer { IOObjectRelease(iter) }
        var r: UInt64 = 0, w: UInt64 = 0
        while case let entry = IOIteratorNext(iter), entry != 0 {
            defer { IOObjectRelease(entry) }
            guard let s = IORegistryEntryCreateCFProperty(entry, "Statistics" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? [String: Any] else { continue }
            r += (s["Bytes (Read)"] as? NSNumber)?.uint64Value ?? 0
            w += (s["Bytes (Write)"] as? NSNumber)?.uint64Value ?? 0
        }
        let now = Date()
        if let prev = prevDisk {
            let dt = max(now.timeIntervalSince(prev.at), 0.001)
            disk.readPerSec = r >= prev.r ? Double(r - prev.r) / dt : 0
            disk.writePerSec = w >= prev.w ? Double(w - prev.w) / dt : 0
        }
        prevDisk = (r, w, now)
    }

    // MARK: Static readers

    private static func readGPUUtilization() -> Double? {
        var iter: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOAccelerator"), &iter) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iter) }
        var best: Double?
        while case let entry = IOIteratorNext(iter), entry != 0 {
            defer { IOObjectRelease(entry) }
            guard let perf = IORegistryEntryCreateCFProperty(entry, "PerformanceStatistics" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? [String: Any],
                  let u = perf["Device Utilization %"] as? NSNumber else { continue }
            best = max(best ?? 0, u.doubleValue / 100)
        }
        return best
    }

    private static func readGPUCoreCount() -> Int? {
        var iter: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOAccelerator"), &iter) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iter) }
        while case let entry = IOIteratorNext(iter), entry != 0 {
            defer { IOObjectRelease(entry) }
            if let n = IORegistryEntryCreateCFProperty(entry, "gpu-core-count" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? NSNumber {
                return n.intValue
            }
        }
        return nil
    }

    private static func readBattery() -> BatteryStats? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return nil }
        for ps in list {
            guard let d = IOPSGetPowerSourceDescription(info, ps)?.takeUnretainedValue() as? [String: Any],
                  (d[kIOPSTypeKey] as? String) == kIOPSInternalBatteryType else { continue }
            var b = BatteryStats()
            let cur = d[kIOPSCurrentCapacityKey] as? Int ?? 0
            let max = d[kIOPSMaxCapacityKey] as? Int ?? 100
            b.percent = max > 0 ? Int((Double(cur) / Double(max) * 100).rounded()) : cur
            b.isCharging = d[kIOPSIsChargingKey] as? Bool ?? false
            b.onAC = (d[kIOPSPowerSourceStateKey] as? String) == kIOPSACPowerValue

            let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
            if svc != 0 {
                defer { IOObjectRelease(svc) }
                // Newer macOS keeps capacities inside the nested "BatteryData" dict.
                let nested = IORegistryEntryCreateCFProperty(svc, "BatteryData" as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? [String: Any]
                func prop(_ k: String) -> Int? {
                    if let n = IORegistryEntryCreateCFProperty(svc, k as CFString, kCFAllocatorDefault, 0)?
                        .takeRetainedValue() as? NSNumber { return n.intValue }
                    return (nested?[k] as? NSNumber)?.intValue
                }
                b.cycles = prop("CycleCount")
                if let design = prop("DesignCapacity"), design > 0,
                   let full = prop("NominalChargeCapacity") ?? prop("AppleRawMaxCapacity") {
                    b.health = min(100, Int((Double(full) / Double(design) * 100).rounded()))
                }
            }
            return b
        }
        return nil
    }

    private static func readCoreLayout() -> String {
        let levels = sysctlInt("hw.nperflevels") ?? 0
        let parts = (0..<levels).compactMap { i -> String? in
            guard let n = sysctlInt("hw.perflevel\(i).logicalcpu"), n > 0 else { return nil }
            return "\(n) \(sysctlString("hw.perflevel\(i).name") ?? "cores")"
        }
        return parts.isEmpty ? "\(ProcessInfo.processInfo.activeProcessorCount) cores" : parts.joined(separator: " · ")
    }

    private static func sysctlInt(_ name: String) -> Int? {
        var v: Int32 = 0
        var size = MemoryLayout<Int32>.size
        guard sysctlbyname(name, &v, &size, nil, 0) == 0 else { return nil }
        return Int(v)
    }

    private static func sysctlString(_ name: String) -> String? {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return nil }
        var buf = [CChar](repeating: 0, count: size)
        guard sysctlbyname(name, &buf, &size, nil, 0) == 0 else { return nil }
        return String(cString: buf)
    }
}
