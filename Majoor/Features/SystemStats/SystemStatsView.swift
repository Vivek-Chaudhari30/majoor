import SwiftUI

// MARK: - Palette

private enum StatColor {
    static let cpu = Color(red: 0.31, green: 0.82, blue: 0.65)
    static let mem = Color(red: 0.48, green: 0.65, blue: 1.0)
    static let wired = Color(red: 0.71, green: 0.55, blue: 1.0)
    static let gpu = Color(red: 0.94, green: 0.71, blue: 0.35)
    static let up = Color(red: 1.0, green: 0.48, blue: 0.56)
    static let warn = Color(red: 0.94, green: 0.71, blue: 0.35)
    static let crit = Color(red: 1.0, green: 0.37, blue: 0.43)
    static let dim = Color.white.opacity(0.5)
}

// MARK: - Formatting

private enum Fmt {
    static func gb(_ bytes: UInt64) -> String { String(format: "%.1f", Double(bytes) / 1_073_741_824) }
    static func gbInt(_ bytes: Int64) -> String { "\(Int((Double(bytes) / 1_000_000_000).rounded()))" }

    static func rate(_ bytesPerSec: Double) -> (value: String, unit: String) {
        if bytesPerSec >= 1_000_000 { return (String(format: "%.1f", bytesPerSec / 1_000_000), "MB/s") }
        if bytesPerSec >= 1_000 { return (String(format: "%.0f", bytesPerSec / 1_000), "KB/s") }
        return (String(format: "%.0f", bytesPerSec), "B/s")
    }

    static func pct(_ v: Double) -> String { "\(Int((v * 100).rounded()))" }
}

// MARK: - Stats tab

struct SystemStatsExpandedView: View {
    @ObservedObject private var stats = SystemStatsController.shared

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(spacing: 10) {
                    tile { cpuTile }
                    tile { gpuTile }
                }
                VStack(spacing: 10) {
                    tile { memoryTile }
                    tile { networkTile }
                }
            }
            HStack(alignment: .top, spacing: 10) {
                tile { diskTile }
                tile { batteryTile }
            }
            HStack(spacing: 10) {
                Image(systemName: "gauge.with.dots.needle.33percent")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(stats.showInNotch ? StatColor.cpu : StatColor.dim)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Always show CPU and RAM")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                    Text(stats.showInNotch ? "On: visible on the closed notch" : "Off: only inside this tab")
                        .font(.system(size: 10.5))
                        .foregroundStyle(StatColor.dim)
                }
                Spacer()
                Toggle("", isOn: $stats.showInNotch)
                    .labelsHidden()
                    .toggleStyle(NotchSwitchStyle(tint: StatColor.cpu))
            }
            .notchCard(padding: 12, radius: 14)
        }
    }

    // MARK: Tiles

    private var cpuTile: some View {
        VStack(alignment: .leading, spacing: 4) {
            header("CPU", trailing: stats.chipName)
            bigValue(Fmt.pct(stats.cpu.total), unit: "%")
            Sparkline(values: stats.cpuHistory, max: 1, color: StatColor.cpu)
                .frame(height: 30)
            CoreBars(cpu: stats.cpu)
                .frame(height: 20)
                .padding(.top, 2)
            Text(stats.coreLayout)
                .font(.system(size: 9.5).monospacedDigit())
                .foregroundStyle(StatColor.dim)
        }
    }

    private var memoryTile: some View {
        let m = stats.memory
        let total = Double(max(m.total, 1))
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                label("Memory")
                Spacer()
                pressureChip(m.pressure)
            }
            bigValue(Fmt.gb(m.used), unit: "/ \(Fmt.gb(m.total)) GB")
            GeometryReader { geo in
                HStack(spacing: 0) {
                    Rectangle().fill(StatColor.mem).frame(width: geo.size.width * Double(m.app) / total)
                    Rectangle().fill(StatColor.wired).frame(width: geo.size.width * Double(m.wired) / total)
                    Rectangle().fill(StatColor.warn).frame(width: geo.size.width * Double(m.compressed) / total)
                    Spacer(minLength: 0)
                }
            }
            .frame(height: 7)
            .background(Color.white.opacity(0.1))
            .clipShape(Capsule())
            .animation(.easeInOut(duration: 0.5), value: m.used)
            HStack(spacing: 10) {
                legend("App", StatColor.mem)
                legend("Wired", StatColor.wired)
                legend("Compressed", StatColor.warn)
            }
            Sparkline(values: stats.memHistory, max: 1, color: StatColor.mem)
                .frame(height: 26)
        }
    }

    private var gpuTile: some View {
        VStack(alignment: .leading, spacing: 4) {
            header("GPU", trailing: stats.gpuCores.map { "\($0)-core" } ?? "")
            if let g = stats.gpu {
                bigValue(Fmt.pct(g), unit: "%")
            } else {
                bigValue("–", unit: "")
            }
            Sparkline(values: stats.gpuHistory, max: 1, color: StatColor.gpu)
                .frame(height: 30)
        }
    }

    private var networkTile: some View {
        let down = Fmt.rate(stats.netDown)
        let up = Fmt.rate(stats.netUp)
        return VStack(alignment: .leading, spacing: 4) {
            header("Network", trailing: "Wi-Fi / Ethernet")
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("↓ Down").font(.system(size: 10).monospacedDigit()).foregroundStyle(StatColor.dim)
                    bigValue(down.value, unit: down.unit, size: 17)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text("↑ Up").font(.system(size: 10).monospacedDigit()).foregroundStyle(StatColor.up.opacity(0.8))
                    bigValue(up.value, unit: up.unit, size: 17)
                }
            }
            Sparkline(values: stats.downHistory, max: nil, color: StatColor.mem,
                      second: stats.upHistory, secondColor: StatColor.up)
                .frame(height: 30)
        }
    }

    private var diskTile: some View {
        let d = stats.disk
        let usedFrac = d.total > 0 ? Double(d.total - d.free) / Double(d.total) : 0
        let r = Fmt.rate(d.readPerSec), w = Fmt.rate(d.writePerSec)
        return VStack(alignment: .leading, spacing: 5) {
            header("Disk", trailing: "R \(r.value) \(r.unit) · W \(w.value) \(w.unit)")
            Text("\(Fmt.gbInt(d.free)) GB free of \(Fmt.gbInt(d.total)) GB")
                .font(.system(size: 11).monospacedDigit())
                .foregroundStyle(.white.opacity(0.85))
            meter(usedFrac, color: .white.opacity(0.55))
        }
    }

    @ViewBuilder
    private var batteryTile: some View {
        if let b = stats.battery {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    label("Battery")
                    Spacer()
                    chip(b.isCharging ? "Charging" : (b.onAC ? "Plugged in" : "On battery"),
                         color: b.percent <= 20 && !b.onAC ? StatColor.crit : StatColor.cpu)
                }
                Text(batteryLine(b))
                    .font(.system(size: 11).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.85))
                meter(Double(b.percent) / 100, color: b.percent <= 20 ? StatColor.crit : StatColor.cpu)
            }
        } else {
            VStack(alignment: .leading, spacing: 5) {
                label("Power")
                Text("No battery · on AC power")
                    .font(.system(size: 11).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private func batteryLine(_ b: BatteryStats) -> String {
        var parts = ["\(b.percent)%"]
        if let h = b.health { parts.append("Health \(h)%") }
        if let c = b.cycles { parts.append("\(c) cycles") }
        return parts.joined(separator: " · ")
    }

    // MARK: Pieces

    private func tile<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(11)
            .background(NotchCardBackground(radius: 14))
    }

    private func label(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 9.5, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(StatColor.dim)
    }

    private func header(_ title: String, trailing: String) -> some View {
        HStack {
            label(title)
            Spacer(minLength: 6)
            Text(trailing)
                .font(.system(size: 10).monospacedDigit())
                .foregroundStyle(StatColor.dim)
                .lineLimit(1)
        }
    }

    private func bigValue(_ value: String, unit: String, size: CGFloat = 22) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(value)
                .font(.system(size: size, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .contentTransition(.numericText())
            Text(unit)
                .font(.system(size: 11).monospacedDigit())
                .foregroundStyle(StatColor.dim)
        }
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func legend(_ text: String, _ color: Color) -> some View {
        HStack(spacing: 3) {
            RoundedRectangle(cornerRadius: 1.5).fill(color).frame(width: 6, height: 6)
            Text(text).font(.system(size: 9.5)).foregroundStyle(StatColor.dim)
        }
    }

    private func chip(_ text: String, color: Color) -> some View {
        Text(text.uppercased())
            .font(.system(size: 8.5, weight: .bold))
            .tracking(0.5)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .foregroundStyle(color)
            .background(Capsule().fill(color.opacity(0.16)))
    }

    private func pressureChip(_ p: MemoryStats.Pressure) -> some View {
        switch p {
        case .normal: return chip("Normal", color: StatColor.cpu)
        case .warning: return chip("Warning", color: StatColor.warn)
        case .critical: return chip("Critical", color: StatColor.crit)
        }
    }

    private func meter(_ fraction: Double, color: Color) -> some View {
        GeometryReader { geo in
            Capsule().fill(color).frame(width: geo.size.width * min(max(fraction, 0), 1))
        }
        .frame(height: 6)
        .background(Capsule().fill(Color.white.opacity(0.1)))
    }
}

// MARK: - Sparkline

private struct Sparkline: View {
    let values: [Double]
    let max: Double?
    let color: Color
    var second: [Double]? = nil
    var secondColor: Color = .clear

    var body: some View {
        GeometryReader { geo in
            let n = SystemStatsController.historyLength
            let top = max ?? Swift.max(1, (values + (second ?? [])).max() ?? 1)
            let pts = points(values, n: n, top: top, size: geo.size)
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: geo.size.height / 2))
                    p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height / 2))
                }
                .stroke(Color.white.opacity(0.06), lineWidth: 0.5)

                if let first = pts.first, let last = pts.last {
                    Path { p in
                        p.move(to: CGPoint(x: first.x, y: geo.size.height))
                        pts.forEach { p.addLine(to: $0) }
                        p.addLine(to: CGPoint(x: last.x, y: geo.size.height))
                        p.closeSubpath()
                    }
                    .fill(LinearGradient(colors: [color.opacity(0.28), color.opacity(0.02)],
                                         startPoint: .top, endPoint: .bottom))
                    Path { p in p.addLines(pts) }
                        .stroke(color, style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))
                    Circle().fill(color).frame(width: 4, height: 4).position(last)
                }
                if let second {
                    Path { p in p.addLines(points(second, n: n, top: top, size: geo.size)) }
                        .stroke(secondColor, style: StrokeStyle(lineWidth: 1.2, lineJoin: .round, dash: [3, 2]))
                }
            }
        }
    }

    /// Right-aligned so the newest sample is always at the right edge.
    private func points(_ v: [Double], n: Int, top: Double, size: CGSize) -> [CGPoint] {
        guard n > 1 else { return [] }
        let step = size.width / CGFloat(n - 1)
        let offset = n - v.count
        return v.enumerated().map { i, val in
            CGPoint(x: CGFloat(i + offset) * step,
                    y: size.height - 2 - CGFloat(Swift.min(val / top, 1)) * (size.height - 4))
        }
    }
}

// MARK: - Per-core bars

private struct CoreBars: View {
    let cpu: CPUStats

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(Array(cpu.perCore.enumerated()), id: \.offset) { _, load in
                GeometryReader { geo in
                    VStack {
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(StatColor.cpu.opacity(0.35 + 0.65 * load))
                            .frame(height: Swift.max(2, geo.size.height * load))
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: cpu.perCore)
        .help("Load on each CPU core")
    }
}

// MARK: - Collapsed notch readout

struct SystemStatsCompactView: View {
    @ObservedObject private var stats = SystemStatsController.shared

    var body: some View {
        HStack(spacing: 8) {
            item("CPU", Fmt.pct(stats.cpu.total) + "%", widest: "100%")
            item("RAM", Fmt.gb(stats.memory.used) + "G", widest: Self.widestRAM(total: stats.memory.total))
        }
        .font(.system(size: 10.5, weight: .medium))
        .monospacedDigit()
        .lineLimit(1)
        .fixedSize()
    }

    /// Each value sits in a slot as wide as the widest value it can show
    /// ("100%", "88.8G" on a 16–99 GB Mac), right-aligned, so the pill and
    /// everything beside it keep their width as the numbers change
    /// (9% → 18%, 9.8G → 19.5G).
    private func item(_ label: String, _ value: String, widest: String) -> some View {
        HStack(spacing: 3) {
            Text(label).foregroundStyle(.white.opacity(0.5))
            Text(widest)
                .hidden()
                .overlay(alignment: .trailing) {
                    Text(value).foregroundStyle(.white.opacity(0.95))
                }
        }
    }

    /// "8.8G" / "88.8G" / "888.8G": one 8 per digit of the installed memory
    /// in GB (8 is the widest digit; digits are monospaced anyway).
    static func widestRAM(total: UInt64) -> String {
        let gb = max(1, Int(Double(total) / 1_073_741_824))
        return String(repeating: "8", count: String(gb).count) + ".8G"
    }
}
