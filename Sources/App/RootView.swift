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
        lines += Self.signingLines
        if log.lines.contains(where: { $0.contains("belongs to another app") }) {
            lines.append("[*] \(L("Signing Warning")): \(L("The signature application-identifier belongs to another app"))")
        }
        return lines.joined(separator: "\n")
    }

    /// The signing summary parsed into localized [*] lines.
    private static var signingLines: [String] {
        var fields: [String: String] = [:]
        for pair in Hotd0g.signingSummary().split(separator: " ") {
            let parts = pair.split(separator: "=", maxSplits: 1)
            if parts.count == 2 { fields[String(parts[0])] = String(parts[1]) }
        }
        guard !fields.isEmpty else { return [] }
        func yesNo(_ value: String?) -> String {
            (value == "yes" || value == "YES") ? L("Yes") : L("No")
        }
        var lines: [String] = []
        if let siri = fields["siri"] {
            lines.append("[*] \(L("Siri Entitlement")): \(siri == "present" ? L("Present") : L("Absent"))")
        }
        if let team = fields["team"] {
            lines.append("[*] \(L("Signing Team")): \(team)")
        }
        if let appid = fields["appid"] {
            lines.append("[*] \(L("Application Identifier")): \(appid)")
        }
        if fields["bundleMatch"] != nil {
            lines.append("[*] \(L("Bundle Match")): \(yesNo(fields["bundleMatch"]))")
        }
        if fields["profile"] != nil {
            lines.append("[*] \(L("Provisioning Profile")): \(fields["profile"] == "yes" ? L("Present") : L("Absent"))")
        }
        if fields["siriInProfile"] != nil {
            lines.append("[*] \(L("Siri in Profile")): \(yesNo(fields["siriInProfile"]))")
        }
        return lines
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
