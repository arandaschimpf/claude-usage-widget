# macOS Menu Bar App

A native macOS menu bar app for monitoring Claude.ai usage statistics.

## Quick Start

### For macOS Users (Apple Silicon & Intel)

The macOS version is a **native Swift app** that lives in your menu bar and shows your Claude usage percentage at a glance.

**Full documentation:** [macOS README](macos-app/README.md)

### Quick Install

```bash
cd macos-app
./build.sh
open ClaudeUsageBar/build/Build/Products/Release/ClaudeUsageBar.app
```

Or open the Xcode project:

```bash
cd macos-app
open ClaudeUsageBar/ClaudeUsageBar.xcodeproj
```

Then press ⌘R to build and run.

### What You Get

- **Menu bar icon** showing session percentage (e.g., "42%")
- **Color-coded status** (blue/orange/red based on usage)
- **Click to expand** - Shows detailed session and weekly usage
- **Auto-refresh** - Updates every 5 minutes
- **Secure storage** - Uses macOS Keychain
- **Native performance** - ~20MB RAM vs 150MB for Electron

### Features

- Session usage (5-hour limit)
- Weekly usage (7-day limit)
- Live countdown timers
- Progress bars with color coding
- One-click refresh
- Secure login via WebKit

### Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15.0+ (for building)

---

For complete documentation, see the [full macOS README](macos-app/README.md).
