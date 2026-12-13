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

    var body: some View {
        List {
            Section {
                ScrollViewReader { proxy in
                    ScrollView {
                        Text(log.lines.isEmpty ? L("No activity yet.") : log.text)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .environment(\.layoutDirection, .leftToRight)
                            .id("logBottom")
                    }
                    .frame(height: 240)
                    .onChange(of: log.lines.count) { _ in
                        proxy.scrollTo("logBottom", anchor: .bottom)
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { shareLog() } label: { Image(systemName: "square.and.arrow.up") }
                    .disabled(log.lines.isEmpty)
                    .accessibilityLabel(L("Share Log"))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Clear")) { log.clear() }
                    .disabled(log.lines.isEmpty)
            }
        }
        .sheet(item: $export) { ShareSheet(export: $0) }
    }

    private func shareLog() {
        guard !log.lines.isEmpty else { return }
        let name = "Facet-session-\(Int(Date.now.timeIntervalSince1970)).log"
        export = try? TemporaryExport(data: Data(log.text.utf8), name: name)
    }

    /// e.g. "iPhone18,1"
    private static var hardwareModel: String { sysctlString("hw.machine") }

    /// e.g. "27.2.1 (24B156)"
    private static var iOSVersion: String {
        let build = sysctlString("kern.osversion")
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
