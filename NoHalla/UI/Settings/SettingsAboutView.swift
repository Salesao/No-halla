//
//  SettingsAboutView.swift
//  NoHalla
//
//  About tab (design §7.4, FR-33, spec D21/D26): app icon, name, tagline,
//  version, MIT line, SIGSTOP note, browser extension links, repository link,
//  Copy version info, gate ornament.
//

import AppKit
import SwiftUI

struct SettingsAboutView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.spacing4) {
            HStack(alignment: .center, spacing: DesignTokens.spacing5) {
                VStack(alignment: .leading, spacing: DesignTokens.spacing2) {
                    Image(nsImage: AppIdentityIcon.image)
                        .resizable()
                        .frame(width: 86, height: 86)
                        .accessibilityHidden(true)
                    Text(L10n.string("brand.name"))
                        .font(.system(size: DesignTokens.typeHero, weight: .semibold))
                        .foregroundStyle(DesignTokens.text)
                    Text(L10n.string("brand.tagline"))
                        .font(.system(size: DesignTokens.typeBody))
                        .foregroundStyle(DesignTokens.text)
                    Text(L10n.string("ui.version", Self.appVersion))
                        .font(.system(size: DesignTokens.typeSmall))
                        .foregroundStyle(DesignTokens.muted)
                }
                GateSceneView(variant: .about)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            GateRuleView()
            Text(L10n.string("ui.free-and-open-source-mit-license"))
                .font(.system(size: DesignTokens.typeBody))
                .foregroundStyle(DesignTokens.muted)
            Text(L10n.string("ui.sigstop-pauses-app-execution-macos-can-still-send-buffered-data-or-finish-existing-connections"))
                .font(.system(size: DesignTokens.typeSmall))
                .foregroundStyle(DesignTokens.muted)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: DesignTokens.spacing2) {
                Text(L10n.string("ui.browser-extensions-help"))
                    .font(.system(size: DesignTokens.typeSmall))
                    .foregroundStyle(DesignTokens.muted)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: DesignTokens.spacing4) {
                    extensionLink(
                        key: "ui.chrome-extension",
                        urlString: "https://chromewebstore.google.com/detail/fnphlcfgnfnfachhcofhggpnhjcibieh",
                        host: "chromewebstore.google.com"
                    )
                    extensionLink(
                        key: "ui.firefox-extension",
                        urlString: "https://addons.mozilla.org/en-US/firefox/addon/no-halla-gate/",
                        host: "addons.mozilla.org"
                    )
                }
            }
            Link(destination: URL(string: "https://github.com/Salesao/No-halla")!) {
                Text(L10n.string("ui.repository"))
                    .font(.system(size: DesignTokens.typeBody))
            }
            .buttonStyle(.link)
            .accessibilityLabel("\(L10n.string("ui.repository")): github.com/Salesao/No-halla")
            Button(L10n.string("ui.copy-version-info")) { copyVersionInfo() }
                .buttonStyle(.bordered)
                .tint(DesignTokens.blue)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 72)
        .padding(.top, DesignTokens.spacing5)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

    }

    @ViewBuilder
    private func extensionLink(key: String, urlString: String, host: String) -> some View {
        if let url = URL(string: urlString) {
            Link(destination: url) {
                Text(L10n.string(key))
                    .font(.system(size: DesignTokens.typeBody))
            }
            .buttonStyle(.link)
            .accessibilityLabel("\(L10n.string(key)): \(host)")
        }
    }

    private static var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.9.0"
    }

    private func copyVersionInfo() {
        let info = "No-halla \(Self.appVersion)\nmacOS \(ProcessInfo.processInfo.operatingSystemVersionString)"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(info, forType: .string)
    }
}

#Preview {
    SettingsAboutView()
        .frame(width: 680, height: 520)
}
