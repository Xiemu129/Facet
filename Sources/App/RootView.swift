// SPDX-License-Identifier: GPL-3.0-only
//
//  RootView.swift
//  Facet root: Home / Features / Backups / About tabs, first-run welcome.
//

import SwiftUI
import Darwin

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @AppStorage("Facet.acceptedWelcome.v2") private var acceptedWelcome = false
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { HomeView() }
                .tabItem { Label(L("Home"), systemImage: "house") }
                .tag(0)
            NavigationStack { ToolsView() }
                .tabItem { Label(L("Features"), systemImage: "wrench.and.screwdriver") }
                .tag(1)
            NavigationStack { BackupsView() }
                .tabItem { Label(L("Backups"), systemImage: "clock.arrow.circlepath") }
                .tag(2)
            NavigationStack { AboutView() }
                .tabItem { Label(L("About"), systemImage: "info.circle") }
                .tag(3)
        }
        .tint(Color.accentColor)
        .task { await model.bootstrap() }
        .sheet(isPresented: Binding(get: { !acceptedWelcome }, set: { _ in })) {
            WelcomeView { acceptedWelcome = true }
        }
        .fullScreenCover(isPresented: $model.isRespringing) {
            NeoSpringView()
        }
        .onAppear {
            if RespringBridge.consumePending() {
                model.respring()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .facetTriggerRespring)) { _ in
            _ = RespringBridge.consumePending()
            model.respring()
        }
    }
}

/// App icon rendered as a small rounded logo for headers.
struct BrandMark: View {
    var size: CGFloat = 44
    var body: some View {
        Image("AppMark")
            .resizable()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
            .accessibilityHidden(true)
    }
}

// MARK: - Home (runtime log + quick actions, Erosion style)

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @ObservedObject private var log = FacetLog.shared
    @State private var export: TemporaryExport?

    /// Device / software info plus the signing lines from the session log.
    private var infoText: String {
        var lines = [
            "[*] \(Brand.name) v\(Brand.version) (Build \(Brand.build))",
            "[*] \(L("Runtime Environment")): iOS \(UIDevice.current.systemVersion)",
            "[*] \(L("Device Identifier")): \(Self.hardwareModel)",
            "[*] \(L("Sandbox Exploit")): hotd0g",
            "[*] \(L("Supported OS")): \(Brand.osRange)",
            "[*] \(L("Verified System")): \(Self.isSupportedSystem ? L("Supported") : L("Unsupported"))",
        ]
        lines += log.lines
            .filter { $0.contains("[hotd0g]") }
            .suffix(30)
            .compactMap(Self.translateHotd0g)
        return lines.joined(separator: "\n")
    }

    /// One [hotd0g] session-log line as a localized [*] line (signing skipped).
    private static func translateHotd0g(_ raw: String) -> String? {
        guard let range = raw.range(of: "[hotd0g] ") else { return nil }
        let msg = String(raw[range.upperBound...])
        if msg.hasPrefix("signing:") || msg.hasPrefix("read ") || msg.hasPrefix("write ")
            || msg.hasPrefix("interface:") || msg.hasPrefix("grant")
            || msg.hasPrefix("carrier: bookmark failed")
            || msg.hasPrefix("chflags ") { return nil }
        func after(_ prefix: String) -> String? {
            msg.hasPrefix(prefix) ? String(msg.dropFirst(prefix.count)) : nil
        }
        if let rest = after("dlopen ") {
            let parts = rest.components(separatedBy: " -> ")
            if parts.count == 2 {
                return parts[1] == "ok"
                    ? "[*] \(L("Load")) \(parts[0]): \(L("OK"))"
                    : "[*] \(L("Load")) \(parts[0]): \(L("Failed")) (\(parts[1]))"
            }
        }
        if msg.hasPrefix("connect: ready") {
            return "[*] \(L("Sandbox Connection")): \(L("Ready"))"
        }
        if msg == "!! XPC connection interrupted" {
            return "[*] XPC \(L("Connection Interrupted"))"
        }
        if msg == "!! XPC connection invalidated" {
            return "[*] XPC \(L("Connection Invalidated"))"
        }
        if let rest = after("XPC proxy error: ") {
            return "[*] XPC \(L("Proxy Error")): \(rest)"
        }
        if let rest = after("carrier: ready (") {
            let bytes = rest.components(separatedBy: " ").first ?? rest
            return "[*] \(L("Carrier Ready")): \(bytes) \(L("bytes"))"
        }
        if let rest = after("carrier: bookmark failed (") {
            return "[*] \(L("Carrier Bookmark Failed")): \(rest)"
        }
        if let rest = after("carrier: no usable file-provider identifier (") {
            return "[*] \(L("No Usable File Provider Identifier")): \(rest)"
        }
        if let rest = after("inode map: ") {
            let count = rest.components(separatedBy: " ").first ?? rest
            return "[*] inode \(L("Map")): \(count) \(L("paths"))"
        }
        if let rest = after("grant(bookmark): ") {
            let target = rest.components(separatedBy: " (handle").first ?? rest
            return "[*] \(L("Bookmark Grant")): \(target)"
        }
        if let rest = after("grant: ") {
            return "[*] \(L("Granted")): \(rest)"
        }
        if msg.hasPrefix("grant(") {
            return "[*] \(L("Grant")): \(msg.dropFirst(6))"
        }
        if let rest = after("read ") {
            return "[*] \(L("Read")) \(rest.replacingOccurrences(of: " bytes", with: " \(L("bytes"))"))"
        }
        if let rest = after("write ") {
            return "[*] \(L("Write")) \(rest.replacingOccurrences(of: " bytes", with: " \(L("bytes"))"))"
        }
        if let rest = after("chflags ") {
            if rest.contains(" failed: ") {
                return "[*] \(L("File Flags Failed")) \(rest.replacingOccurrences(of: " failed: ", with: ": "))"
            }
            return "[*] \(L("File Flags")) \(rest)"
        }
        return "[*] hotd0g: \(msg)"
    }

    /// Whether the current iOS falls in the supported range (16.0 – 27.3).
    private static var isSupportedSystem: Bool {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        let current = (v.majorVersion, v.minorVersion, v.patchVersion)
        return current >= (16, 0, 0) && current <= (27, 3, 0)
    }

    var body: some View {
        List {
            Section {
                ScrollView {
                    Text(infoText)
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .environment(\.layoutDirection, .leftToRight)
                        .padding(12)
                }
                .frame(height: 340)
                .background(Self.logBlockColor,
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .contextMenu {
                    Button {
                        UIPasteboard.general.string = infoText
                    } label: {
                        Label(L("Copy Log"), systemImage: "doc.on.doc")
                    }
                    Button {
                        exportLog()
                    } label: {
                        Label(L("Export Log"), systemImage: "square.and.arrow.up")
                    }
                }
            } header: {
                Label(L("Runtime Log"), systemImage: "terminal")
            } footer: {
                Text("v\(Brand.version) (Build \(Brand.build)) · iOS \(Self.iOSVersion) · \(Self.hardwareModel)")
            }

            Section {
                Button {
                    model.respring()
                } label: {
                    Text(L("Respring"))
                        .foregroundStyle(Color.accentColor)
                }
            } header: {
                Label(L("Quick Actions"), systemImage: "gearshape")
            }
        }
        .navigationTitle(Brand.name)
        .sheet(item: $export) { ShareSheet(export: $0) }
    }

    private func exportLog() {
        let name = "Facet-info-\(Int(Date.now.timeIntervalSince1970)).log"
        export = try? TemporaryExport(data: Data(infoText.utf8), name: name)
    }

    /// e.g. "iPhone18,1"
    private static var hardwareModel: String { sysctlString("hw.machine") }

    /// Gray log block: secondarySystemBackground matches the dark-mode
    /// list row color, so use a lighter gray there to stay visible.
    private static var logBlockColor: Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? .tertiarySystemBackground
                : .secondarySystemBackground
        })
    }

    /// e.g. "24B156"
    private static var osBuild: String { sysctlString("kern.osversion") }

    /// e.g. "27.2.1 (24B156)"
    private static var iOSVersion: String {
        let build = osBuild
        let version = UIDevice.current.systemVersion
        return build.isEmpty ? version : "\(version) (\(build))"
    }

    private static func sysctlString(_ name: String) -> String {
        var size = 0
        sysctlbyname(name, nil, &size, nil, 0)
        guard size > 0 else { return "" }
        var buffer = [CChar](repeating: 0, count: size)
        sysctlbyname(name, &buffer, &size, nil, 0)
        return String(cString: buffer)
    }
}
