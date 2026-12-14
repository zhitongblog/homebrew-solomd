# homebrew-solomd

Homebrew tap for [SoloMD](https://solomd.app) — a Markdown editor that doubles as an MCP endpoint for any LLM client.

## Install

```bash
brew install --cask zhitongblog/solomd/solomd
```

Updates with `brew upgrade --cask solomd` once installed.

## What's inside

| Cask | Description |
|---|---|
| `solomd` | The desktop app (universal macOS dmg, notarized). Includes the bundled `solomd-mcp` server inside `SoloMD.app/Contents/Resources/`. |

## How updates work

When Homebrew loads the cask, it checks [SoloMD's latest stable release](https://github.com/zhitongblog/solomd/releases/latest) for the universal macOS DMG. Homebrew compares the release version with the installed version and verifies the download against GitHub's SHA-256 digest.

The cask caches release metadata in `~/Library/Caches/homebrew-solomd/latest.json` for five minutes. If GitHub is unavailable or the release lacks a matching DMG or checksum, the cask warns and uses the last valid response. It rejects versions older than the installed one. Without usable cached data, the lookup must succeed before Homebrew can resolve the cask.

## Other platforms

- **Windows / Linux:** [github.com/zhitongblog/solomd/releases](https://github.com/zhitongblog/solomd/releases)
- **iPad:** [App Store](https://apps.apple.com/app/solomd/id6762498874)
- **One-line installer (mac/linux):** `curl -fsSL https://solomd.app/install.sh | bash`

## License

This tap is MIT-licensed (same as SoloMD itself). Cask metadata only — the dmg artifacts live in the SoloMD release page.
