import AppKit
import IOKit.ps

/// Charger connected / disconnected and low battery (20 %, 10 %). Driven by
/// IOKit's power-source notification run-loop source: no polling.
@MainActor
final class PowerAlerts {
    static let shared = PowerAlerts()

    struct Reading: Equatable {
        var onAC: Bool
        var charging: Bool
        var percent: Int
        /// Minutes, nil while macOS is still estimating.
        var toFull: Int?
        var toEmpty: Int?
    }

    private var source: CFRunLoopSource?
    private var last: Reading?
    private var warned: Set<Int> = []
    static let lowThresholds = [20, 10]

    private init() {}

    func start() {
        guard source == nil else { return }
        last = Self.read()
        // Already below a threshold at launch: don't warn for it now.
        if let r = last, !r.onAC { warned = Set(Self.lowThresholds.filter { r.percent <= $0 }) }
        guard last != nil else {
            Log.info("Power alerts: no battery")
            return
        }
        let src = IOPSNotificationCreateRunLoopSource({ _ in
            MainActor.assumeIsolated { PowerAlerts.shared.changed() }
        }, nil)?.takeRetainedValue()
        if let src {
            CFRunLoopAddSource(CFRunLoopGetMain(), src, .defaultMode)
            source = src
        }
    }

    private func changed() {
        guard let now = Self.read() else { return }
        let before = last
        last = now
        guard now != before else { return }
        handle(now, before: before)
    }

    /// Also used by the debug commands with made-up readings.
    func handle(_ now: Reading, before: Reading?) {
        let center = NotchAlertCenter.shared
        if now.onAC != before?.onAC, before != nil {
            warned = []
            center.post(Self.chargerAlert(now))
        } else if now.onAC, center.isShowing("power") {
            // The time-to-full estimate came in while the alert is up.
            center.post(Self.chargerAlert(now))
        }
        if !now.onAC, let threshold = Self.lowThresholds.last(where: { now.percent <= $0 }),
           !warned.contains(threshold) {
            Self.lowThresholds.filter { $0 >= threshold }.forEach { warned.insert($0) }
            center.post(Self.lowAlert(now, threshold: threshold))
        }
        if now.onAC { center.remove(id: "lowBattery") }
    }

    static func chargerAlert(_ r: Reading) -> NotchAlert {
        var parts = ["\(r.percent)%"]
        let title: String
        if r.onAC {
            if r.percent >= 100 || (!r.charging && r.percent >= 95) {
                title = "Charged"
            } else if r.charging {
                title = "Charging"
                parts.append(r.toFull.map { "\(duration($0)) until full" } ?? "Estimating time…")
            } else {
                title = "Plugged in · Not charging"
            }
        } else {
            title = "On battery"
            if let m = r.toEmpty { parts.append("\(duration(m)) left") }
        }
        return NotchAlert(
            id: "power", kind: .charging,
            symbol: r.onAC ? "bolt.fill" : "battery.75",
            tint: r.onAC ? NotchAlertTint.done : NotchAlertTint.neutral,
            title: title, subtitle: parts.joined(separator: " · "),
            accessory: .battery(percent: r.percent, charging: r.onAC),
            duration: 4)
    }

    static func lowAlert(_ r: Reading, threshold: Int) -> NotchAlert {
        var subtitle = "Plug in your Mac soon"
        if let m = r.toEmpty { subtitle = "About \(duration(m)) left · plug in soon" }
        return NotchAlert(
            id: "lowBattery", kind: .lowBattery, priority: .high,
            symbol: "battery.25",
            tint: threshold <= 10 ? NotchAlertTint.critical : NotchAlertTint.warning,
            title: "Low battery · \(r.percent)%", subtitle: subtitle,
            accessory: .battery(percent: r.percent, charging: false),
            duration: threshold <= 10 ? 12 : 8)
    }

    private static func duration(_ minutes: Int) -> String {
        minutes >= 60 ? "\(minutes / 60):\(String(format: "%02d", minutes % 60))" : "\(minutes) min"
    }

    /// The internal battery, or nil on a Mac without one.
    static func read() -> Reading? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return nil }
        for ps in list {
            guard let d = IOPSGetPowerSourceDescription(info, ps)?.takeUnretainedValue() as? [String: Any],
                  d[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  d[kIOPSIsPresentKey] as? Bool ?? true else { continue }
            let cur = d[kIOPSCurrentCapacityKey] as? Int ?? 0
            let max = d[kIOPSMaxCapacityKey] as? Int ?? 100
            let pct = max > 0 ? Int((Double(cur) / Double(max) * 100).rounded()) : cur
            func minutes(_ key: String) -> Int? {
                guard let v = d[key] as? Int, v > 0 else { return nil }
                return v
            }
            return Reading(
                onAC: d[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue,
                charging: d[kIOPSIsChargingKey] as? Bool ?? false,
                percent: pct,
                toFull: minutes(kIOPSTimeToFullChargeKey),
                toEmpty: minutes(kIOPSTimeToEmptyKey))
        }
        return nil
    }
}
