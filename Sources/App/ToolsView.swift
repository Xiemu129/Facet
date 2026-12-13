// SPDX-License-Identifier: GPL-3.0-only
//
//  ToolsView.swift
//  Features: one row per tool.
//

import SwiftUI

struct ToolsView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        List {
            Section(L("Wallet")) {
                NavigationLink {
                    WalletCardTool()
                } label: {
                    ToolRow(icon: "creditcard",
                            title: L("Wallet Card Face"),
                            detail: L("Replace pass artwork"))
                }
            }

            Section(L("System")) {
                NavigationLink {
                    IconThemeTool()
                } label: {
                    ToolRow(icon: "app.badge.checkmark",
                            title: L("Custom App Icons"),
                            detail: L("Replace icons & auto-hide originals"))
                }
                NavigationLink {
                    BadgeTool()
                } label: {
                    ToolRow(icon: "app.badge",
                            title: L("App Badges"),
                            detail: L("Customize or clear Home Screen red badges"))
                }
                NavigationLink {
                    ShortcutsInfoView()
                } label: {
                    ToolRow(icon: "bolt.circle",
                            title: L("Shortcuts & Control Center"),
                            detail: L("Badge actions for Shortcuts and Control Center"))
                }
                NavigationLink {
                    StatusBarTool()
                } label: {
                    ToolRow(icon: "cellularbars",
                            title: L("Status Bar"),
                            detail: L("Carrier, battery and bars (dual-SIM)"))
                }
                NavigationLink {
                    SpringBoardTool(domains: [.camera], titleKey: "Camera")
                } label: {
                    ToolRow(icon: "camera.aperture",
                            title: L("Camera"),
                            detail: L("Hidden camera switches"))
                }
                NavigationLink {
                    SpringBoardTool(domains: [.springboard, .globalPreferences], titleKey: "System Tweaks")
                } label: {
                    ToolRow(icon: "switch.2",
                            title: L("System Tweaks"),
                            detail: L("Hidden preference toggles"))
                }
                NavigationLink {
                    CallToneTool()
                } label: {
                    ToolRow(icon: "phone.badge.waveform",
                            title: L("Call Recording Tones"),
                            detail: L("Silence the disclosure beeps"))
                }
            }

            Section {
                NavigationLink {
                    SandboxTokenView()
                } label: {
                    ToolRow(icon: "key.horizontal",
                            title: L("Sandbox Token (blobswap)"),
                            detail: L("Import sandbox-extension tokens"))
                }
                NavigationLink {
                    LogView()
                } label: {
                    ToolRow(icon: "text.alignleft",
                            title: L("Session Log"),
                            detail: L("What each operation did"))
                }
            }
        }
        .navigationTitle(L("Features"))
    }
}

struct ToolRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(Color.accentColor)
                .frame(width: 30, height: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(.primary)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}


/// v0.1.9 additions: Shortcuts App Intents + Control Center widgets.
struct ShortcutsInfoView: View {
    var body: some View {
        List {
            Section {
                Text(L("Add Facet actions in the Shortcuts app, or add the Facet controls to Control Center (iOS 18+)."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section(L("Shortcuts")) {
                Label(L("Clear Badges & Respring"), systemImage: "app.badge.checkmark")
                Label(L("Clear All App Badges"), systemImage: "app.badge")
                Label(L("Clear App Badge"), systemImage: "app")
                Label(L("Refresh SpringBoard"), systemImage: "arrow.clockwise")
            }
            Section(L("Control Center")) {
                Label(L("Clear Badges & Respring"), systemImage: "app.badge.checkmark")
                Label(L("Clear All App Badges"), systemImage: "app.badge")
                Label(L("Refresh SpringBoard"), systemImage: "arrow.clockwise")
            }
        }
        .navigationTitle(L("Shortcuts & Control Center"))
    }
}
