import AppKit
import CoreBluetooth
import IOBluetooth
import IOKit

/// AirPods / Bluetooth audio connected or disconnected. IOBluetooth connect
/// and per-device disconnect notifications; nothing polls.
///
/// Battery: IOBluetooth has no public battery API for AirPods (only the
/// hands-free 0–5 indicator, which needs an HFP connection that would take
/// over the audio). Majoor looks the device up in the IORegistry, where
/// Apple's HID accessories publish `BatteryPercent`; AirPods usually don't,
/// so their alert shows without a battery level. No shelling out to
/// `system_profiler`.
///
/// Permission: the first IOBluetooth call shows macOS's Bluetooth prompt and
/// blocks the main thread until it's answered. So Majoor only registers at
/// launch when access is already allowed; otherwise the alert is off until
/// you turn it on in the Alerts menu, which asks through CoreBluetooth
/// (an asynchronous prompt) and registers once access is allowed.
@MainActor
final class BluetoothAlerts: NSObject {
    static let shared = BluetoothAlerts()

    private var connectNote: IOBluetoothUserNotification?
    private var disconnectNotes: [String: IOBluetoothUserNotification] = [:]
    private var registeredAt = Date.distantPast
    /// Only used to ask for Bluetooth access without blocking.
    private var permissionAsker: CBCentralManager?

    func start() {
        NotchAlertSettings.shared.onChange.append { BluetoothAlerts.shared.applySetting() }
        applySetting()
    }

    /// Bluetooth access already granted (asking would block the main thread).
    static var isAuthorized: Bool { CBManager.authorization == .allowedAlways }

    private func applySetting() {
        let on = NotchAlertSettings.shared.isEnabled(.bluetooth)
        if on, connectNote == nil, !Self.isAuthorized {
            if CBManager.authorization == .notDetermined, permissionAsker == nil {
                Log.info("Bluetooth alerts: asking for Bluetooth access")
                permissionAsker = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
            } else if CBManager.authorization != .notDetermined {
                Log.warn("Bluetooth alerts: Bluetooth access denied")
            }
        } else if on, connectNote == nil {
            registeredAt = Date()
            // Also called right away for devices that are already connected.
            connectNote = IOBluetoothDevice.register(forConnectNotifications: self,
                                                     selector: #selector(deviceConnected(_:device:)))
            // The connect callback doesn't reliably include devices that are
            // already connected, so watch those for a disconnect directly.
            for case let device as IOBluetoothDevice in IOBluetoothDevice.pairedDevices() ?? []
            where device.isConnected() && Self.isAudio(device) {
                watchDisconnect(device)
            }
            Log.info("Bluetooth alerts on (\(disconnectNotes.count) audio device(s) connected)")
        } else if !on, let note = connectNote {
            note.unregister()
            connectNote = nil
            disconnectNotes.values.forEach { $0.unregister() }
            disconnectNotes = [:]
            Log.info("Bluetooth alerts off")
        }
    }

    // IOBluetooth calls these on the main thread for some events and on a
    // CoreBluetooth background queue for others (seen with AirPods Pro on
    // macOS 26), so never assume the main actor here: hop to it.
    @objc nonisolated private func deviceConnected(_ note: IOBluetoothUserNotification, device: IOBluetoothDevice) {
        Self.onMain(device) { BluetoothAlerts.shared.connected($0) }
    }

    @objc nonisolated private func deviceDisconnected(_ note: IOBluetoothUserNotification, device: IOBluetoothDevice) {
        Self.onMain(device) { BluetoothAlerts.shared.disconnected($0) }
    }

    private nonisolated static func onMain(_ device: IOBluetoothDevice,
                                           _ body: @escaping @MainActor (IOBluetoothDevice) -> Void) {
        nonisolated(unsafe) let device = device
        if Thread.isMainThread {
            MainActor.assumeIsolated { body(device) }
        } else {
            DispatchQueue.main.async { MainActor.assumeIsolated { body(device) } }
        }
    }

    private func watchDisconnect(_ device: IOBluetoothDevice) {
        guard let address = device.addressString else { return }
        disconnectNotes[address]?.unregister()
        disconnectNotes[address] = device.register(forDisconnectNotification: self,
                                                   selector: #selector(deviceDisconnected(_:device:)))
    }

    private func connected(_ device: IOBluetoothDevice) {
        Log.info("Bluetooth connect: \(device.nameOrAddress ?? "?") class=\(device.deviceClassMajor)")
        guard Self.isAudio(device), let address = device.addressString else { return }
        // One device can report several connects (one per profile): alert once.
        let already = disconnectNotes[address] != nil
        watchDisconnect(device)
        // Already connected when Majoor started: no alert.
        guard Date().timeIntervalSince(registeredAt) > 3, !already else { return }
        Self.post(name: device.nameOrAddress ?? "Bluetooth audio", address: address, connected: true,
                  battery: Self.batteryPercent(address: address))
    }

    private func disconnected(_ device: IOBluetoothDevice) {
        Log.info("Bluetooth disconnect: \(device.nameOrAddress ?? "?")")
        guard let address = device.addressString,
              let note = disconnectNotes.removeValue(forKey: address) else { return }
        note.unregister()
        Self.post(name: device.nameOrAddress ?? "Bluetooth audio", address: address, connected: false, battery: nil)
    }

    static func post(name: String, address: String, connected: Bool, battery: Int?) {
        var parts = [connected ? "Connected" : "Disconnected"]
        if let battery { parts.append("\(battery)%") }
        NotchAlertCenter.shared.post(NotchAlert(
            // Same id for connect and disconnect: a quick flap replaces itself.
            id: "bluetooth:\(address)", kind: .bluetooth,
            symbol: symbol(for: name),
            tint: connected ? NotchAlertTint.device : NotchAlertTint.neutral,
            title: name, subtitle: parts.joined(separator: " · "),
            accessory: battery.map { .battery(percent: $0, charging: false) },
            duration: 4))
    }

    static func symbol(for name: String) -> String {
        let n = name.lowercased()
        if n.contains("airpods max") { return "airpodsmax" }
        if n.contains("airpods pro") { return "airpodspro" }
        if n.contains("airpods") { return "airpods" }
        if n.contains("beats") { return "beats.headphones" }
        return "headphones"
    }

    private static func isAudio(_ device: IOBluetoothDevice) -> Bool {
        device.deviceClassMajor == BluetoothDeviceClassMajor(kBluetoothDeviceClassMajorAudio)
    }

    /// `BatteryPercent` of the IORegistry entry with this Bluetooth address,
    /// if the accessory publishes one. One registry walk, on connect only.
    private static func batteryPercent(address: String) -> Int? {
        let want = address.lowercased().filter(\.isHexDigit)
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault,
                                           IOServiceMatching("AppleDeviceManagementHIDEventService"),
                                           &iterator) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iterator) }
        var service = IOIteratorNext(iterator)
        while service != 0 {
            defer { IOObjectRelease(service); service = IOIteratorNext(iterator) }
            guard let addr = IORegistryEntryCreateCFProperty(service, "DeviceAddress" as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? String,
                  addr.lowercased().filter(\.isHexDigit) == want,
                  let pct = IORegistryEntryCreateCFProperty(service, "BatteryPercent" as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? Int
            else { continue }
            return pct
        }
        return nil
    }
}

extension BluetoothAlerts: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            guard CBManager.authorization != .notDetermined else { return }
            permissionAsker = nil
            applySetting()
        }
    }
}
