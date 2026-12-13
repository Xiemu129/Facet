// SPDX-License-Identifier: GPL-3.0-only
//
//  AboutView.swift
//

import SwiftUI

struct AboutView: View {
    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    BrandMark(size: 44)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(Brand.name).font(.headline)
                        Text(L("A toolbox for your iPhone")).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
                Link(destination: Brand.github) {
                    Label {
                        Text(L("GitHub Repository"))
                    } icon: {
                        Image("GitHubMark")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(Color(uiColor: .label))
                    }
                }
            }

            Section {
                ForEach(DeveloperCredit.all) { credit in
                    Link(destination: credit.url) {
                        HStack(spacing: 12) {
                            AsyncImage(url: credit.avatarURL) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(.secondary)
                            }
                            .frame(width: 44, height: 44)
                            .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 3) {
                                Text(credit.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text(credit.subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            } header: {
                Label(L("Acknowledgements & Open Source"), systemImage: "star")
            }

            Section {
                LabeledContent(L("Supported OS"), value: Brand.osRange)
                LabeledContent("iOS", value: UIDevice.current.systemVersion)
            }

            Section {
                NavigationLink {
                    DiagnosticsView()
                } label: {
                    Label(L("Diagnostics"), systemImage: "stethoscope")
                }
                NavigationLink {
                    CreditsView()
                } label: {
                    Label(L("Credits & Licenses"), systemImage: "text.book.closed")
                }
            }

            Section {
                Text(L("For learning and research. Rewriting system files is unofficial and may make Wallet, SpringBoard or call recording behave unexpectedly. Originals are backed up first, but use at your own risk."))
                    .font(.footnote).foregroundStyle(.secondary)
            } footer: {
                footer
            }
        }
        .navigationTitle(L("About"))
    }

    private var footer: some View {
        let year = Calendar.current.component(.year, from: .now)
        return VStack(spacing: 8) {
            Text("Version: \(Brand.version) (\(Brand.build))")
                .foregroundStyle(.secondary)
            Text("Developed by \(Brand.developer)")
                .foregroundStyle(.secondary.opacity(0.7))
            Text("© \(String(year)) \(Brand.developer). All rights reserved.")
                .foregroundStyle(.secondary.opacity(0.5))
        }
        .font(.caption)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

// MARK: - Developer credits (personal build)

private struct DeveloperCredit: Identifiable {
    let name: String
    /// GitHub login, used for the avatar (https://github.com/<login>.png).
    let login: String
    /// Optional author prefix shown before the localized role.
    let author: String?
    /// Localization key for the role description.
    let role: String
    let url: URL

    var id: String { name }
    var avatarURL: URL { URL(string: "https://github.com/\(login).png?size=132")! }
    var subtitle: String {
        if let author { return "\(author) · \(L(role))" }
        return L(role)
    }

    static let all: [DeveloperCredit] = [
        .init(name: "Xiemu129", login: "Xiemu129", author: nil,
              role: "Maintainer of this personal build",
              url: URL(string: "https://github.com/Xiemu129")!),
        .init(name: "huami1314", login: "huami1314", author: nil,
              role: "Original author of Facet",
              url: URL(string: "https://github.com/huami1314")!),
        .init(name: "hotd0g", login: "lostfnm", author: "lostfnm",
              role: "Sandbox extension shim",
              url: URL(string: "https://github.com/lostfnm/hotd0g")!),
        .init(name: "AirBeep", login: "LinkPass888", author: "LinkPass888",
              role: "Call recording tone mute",
              url: URL(string: "https://github.com/LinkPass888/AirBeep")!),
        .init(name: "NeoSpring", login: "rooootdev", author: "rooootdev",
              role: "WebKit respring technique",
              url: URL(string: "https://github.com/rooootdev/neospring")!),
        .init(name: "Nugget", login: "leminlimez", author: "leminlimez",
              role: "System customization reference",
              url: URL(string: "https://github.com/leminlimez/Nugget")!),
    ]
}

// MARK: - Credits (separate page, like GestaltX)

struct CreditsView: View {
    private struct Credit: Identifiable {
        let id = UUID()
        let name: String
        let author: String
        let license: String
        let url: String
    }

    private let credits: [Credit] = [
        .init(name: "hotd0g", author: "Simon Münch (lostfnm)", license: "GPL-3.0",
              url: "https://github.com/lostfnm/hotd0g"),
        .init(name: "WCLab", author: "huami1314", license: "GPL-3.0",
              url: "https://github.com/huami1314/WCLab"),
        .init(name: "NeoSpring", author: "rooootdev · neonmodder123 · skadz108", license: "GPL-3.0",
              url: "https://github.com/rooootdev/neospring"),
        .init(name: "Ketamine", author: "Nouvborne", license: "GPL-3.0",
              url: "https://github.com/Nouvborne/Ketamine"),
        .init(name: "AirCard-iOS", author: "Johnny Franks", license: "MIT",
              url: "https://github.com/Mak5er/AirCard-iOS"),
        .init(name: "AirBeep", author: "LinkPass888", license: "GPL-3.0",
              url: "https://github.com/LinkPass888/AirBeep"),
        .init(name: "Nugget", author: "leminlimez", license: "GPL-3.0",
              url: "https://github.com/leminlimez/Nugget"),
        .init(name: "GoldenNugget", author: "GoldensHQ", license: "AGPL-3.0",
              url: "https://github.com/GoldensHQ/GoldenNugget"),
        .init(name: "AirliftSilence", author: "YiHoooong", license: "MIT",
              url: "https://github.com/YiHoooong/AirliftSilence"),
    ]

    var body: some View {
        List {
            Section(L("License")) {
                Text("GNU GPL v3")
                Text(L("Facet is released under the GNU GPL v3. Source is available in the repository above."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section(L("Credits")) {
                ForEach(credits) { credit in
                    Link(destination: URL(string: credit.url)!) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(credit.name).foregroundStyle(.primary)
                                Text(credit.author).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Text(credit.license).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section {
                Text(L("NeoSpring respring is a WebKit-based technique. It is not a jailbreak and does not modify system binaries."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(L("Credits & Licenses"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Diagnostics

struct DiagnosticsView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var springboard: SpringBoardModel
    @EnvironmentObject private var statusBar: StatusBarModel
    @State private var text = ""
    @State private var running = false
    @State private var copied = false

    var body: some View {
        List {
            Section {
                Button {
                    Task { await run() }
                } label: {
                    HStack {
                        Label(L("Run diagnostics"), systemImage: "play.circle")
                        Spacer()
                        if running { ProgressView() }
                    }
                }
                .disabled(running)
            }
            if !text.isEmpty {
                Section {
                    Text(text)
                        .font(.caption2.monospaced())
                        .textSelection(.enabled)
                    Button {
                        UIPasteboard.general.string = text
                        copied = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
                    } label: {
                        Label(copied ? L("Copied") : L("Copy"), systemImage: copied ? "checkmark" : "doc.on.doc")
                    }
                }
            }
        }
        .navigationTitle(L("Diagnostics"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func run() async {
        running = true
        await model.runDiagnostics()
        await springboard.runDiagnostics()
        await statusBar.runDiagnostics()
        let tone = await Task.detached { ToneStore.shared.diagnostics() }.value
        text = [
            "# Wallet", model.diagnostics,
            "\n# SpringBoard", springboard.diagnostics,
            "\n# Status Bar", statusBar.diagnostics,
            "\n# Call Tones", tone,
        ].joined(separator: "\n")
        running = false
    }
}
