**English** · [Русский](README.ru.md)

# <img src="https://raw.githubusercontent.com/Salesao/No-halla/refs/heads/master/docs/images/no-halla-banner.jpg" alt="No-halla · Valhalla can wait." width="100%">

**When your VPN drops, No-halla can pause a whole Mac app or just the terminal sessions running AI agents.** Say you have Codex working in Orca and Claude Code in macOS Terminal. Enable **Agent terminals** for both apps and those sessions pause together, including the commands the agents started. A build or SSH session in another tab keeps running. When the VPN returns, both agents resume.

**[Download No-halla 1.0.0](https://github.com/Salesao/No-halla/releases/download/v1.0.0/No-halla-1.0.0.dmg)** · [Chrome extension](https://chromewebstore.google.com/detail/fnphlcfgnfnfachhcofhggpnhjcibieh) · [Firefox extension](https://addons.mozilla.org/en-US/firefox/addon/no-halla-gate/) · [First launch](#first-launch) · [Build from source](docs/USER_GUIDE.md#build-from-source) · [Troubleshooting](docs/USER_GUIDE.md#troubleshooting)

## Browser extensions

The Chrome and Firefox extensions block a list of domains when your public IP is not trusted. They are standalone artifacts: the macOS app is not required, and they do not read its configuration. Both keep settings and the last verdict locally; the only outbound requests are the configured HTTPS IP-check endpoints: the main one plus any fallbacks you add. The main endpoint can be picked from a preset list or typed; one endpoint is used per check, a failed endpoint cools down, and up to eight fallbacks are tried on later checks. When a listed tab is already open, the check runs from that tab so it uses the same network path; Chrome includes the tab's origin in the request (the Referer is suppressed). When the active tab is a visible listed domain with focus and the gate is trusted, it is checked about every 5 seconds; the 30 s fallback alarm covers a hidden or unfocused window, so switching to another tab or domain makes no automatic requests (manual, startup, and navigation checks still run).

### Get the extensions

- **Chrome Web Store:** [Install No-halla Gate](https://chromewebstore.google.com/detail/fnphlcfgnfnfachhcofhggpnhjcibieh) (Chrome 121+). For development, load `extension/` unpacked; see [extension/README.md](extension/README.md).
- **Firefox AMO:** [Install No-halla Gate](https://addons.mozilla.org/en-US/firefox/addon/no-halla-gate/) (Firefox 140+). For development, load `extension-firefox/manifest.json` via `about:debugging`; see [extension-firefox/README.md](extension-firefox/README.md).
- **Store previews:** [store-assets/README.md](store-assets/README.md) has the Chrome/AMO screenshots, promotional tiles and listing copy.

Both artifacts are version **1.0.2** and share the design tokens and EN/RU copy source. The Firefox build is prepared for AMO signing.

## Protection in action

| VPN connected | Public IP outside the trusted list |
| :--- | :--- |
| [![VPN connected. Terminal, Linear and ChatGPT are active.](docs/images/protected-en.png)](docs/images/protected-en.png) | [![The IP check marks the address as untrusted. Linear and ChatGPT are frozen while Terminal stays active.](docs/images/frozen-en.png)](docs/images/frozen-en.png) |

## Install

Open the DMG, drag **No-halla** to **Applications**, then open it. Version 1.0.0 runs on **macOS 13 or later**, on Apple silicon and Intel. The download is ad-hoc signed. If macOS asks for approval, use **System Settings → Privacy & Security**. [ZIP](https://github.com/Salesao/No-halla/releases/download/v1.0.0/No-halla-1.0.0.zip) · [SHA-256 checksums](https://github.com/Salesao/No-halla/releases/download/v1.0.0/SHA256SUMS.txt)

## First launch

1. **Choose what pauses for each app.** Select **App** to freeze the whole Claude desktop app. To protect a CLI agent, add the app you run it in, such as Orca or macOS Terminal, and select **Agent terminals**. [Supported agents](docs/USER_GUIDE.md#terminal-agents)
2. **Choose what you trust.** **VPN tunnel** (default) watches for an active tunnel on your Mac. Choose **IP whitelist** if you need a specific public IPv4 address or range. Connect to your VPN before selecting **Trust this IP**.
3. **Finish setup.** Skip **Blocked sites** for app-only protection. Open the menu bar icon or the Dock window to see the result. To try it, disconnect and reconnect your VPN with a selected app open. In VPN tunnel mode you should see **Frozen**, then **Protected**.

**What a pause covers.** No-halla uses `SIGSTOP` to pause user-space execution. macOS can still send buffered data or finish existing connections, and an AI request already sent can finish on the server. Packet-level blocking requires a firewall.

For site blocking, the 1.0.0 package includes the helper that blocks a domain and its subdomains through the system proxy. Existing connections and apps that ignore the proxy can bypass it. [Site blocker setup](docs/USER_GUIDE.md#blocked-sites) · [Recovery and privacy](docs/USER_GUIDE.md#recovery-and-privacy) · [Removal](docs/USER_GUIDE.md#removal) · [MIT license](LICENSE)
