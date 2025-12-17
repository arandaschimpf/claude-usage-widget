# Claude Usage Bar - macOS

A native macOS menu bar app that displays your Claude.ai usage statistics in real-time. Built with Swift and SwiftUI for Apple Silicon and Intel Macs.

![macOS Menu Bar](../assets/macos-menubar-preview.png)

## Features

- 📊 **Menu Bar Display** - Session percentage visible at a glance
- 🎨 **Color-Coded Status** - Visual indicators for usage levels (normal/warning/critical)
- 📈 **Detailed Popover** - Click to see session and weekly usage details
- ⏱️ **Live Timers** - Countdown to session/weekly resets
- 🔄 **Auto-refresh** - Updates every 5 minutes automatically
- 🔒 **Secure Storage** - Credentials stored in macOS Keychain
- 🚀 **Native Performance** - Built with Swift for optimal battery life
- 💻 **Universal Binary** - Supports both Apple Silicon and Intel Macs

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15.0 or later (for building from source)
- Active Claude.ai account

## Installation

### Option 1: Download Pre-built Release (Coming Soon)

1. Download the latest `ClaudeUsageBar.app.zip` from [Releases](../../releases)
2. Unzip and drag `ClaudeUsageBar.app` to Applications folder
3. Launch the app - it will appear in your menu bar
4. Click the menu bar icon and select "Login to Claude.ai"

### Option 2: Build from Source

**Prerequisites:**
- macOS 13.0 or later
- Xcode 15.0 or later
- Xcode Command Line Tools

**Steps:**

```bash
# Clone the repository
git clone https://github.com/yourusername/claude-usage-widget.git
cd claude-usage-widget/macos-app

# Open in Xcode
open ClaudeUsageBar/ClaudeUsageBar.xcodeproj

# Build and run:
# - Select "ClaudeUsageBar" scheme
# - Product > Run (⌘R)
# OR build for release:
# - Product > Archive
# - Distribute App > Copy App
```

Alternatively, build from command line:

```bash
cd ClaudeUsageBar
xcodebuild -project ClaudeUsageBar.xcodeproj \
           -scheme ClaudeUsageBar \
           -configuration Release \
           -derivedDataPath ./build

# App will be in: build/Build/Products/Release/ClaudeUsageBar.app
```

## Usage

### First Launch

1. Launch ClaudeUsageBar - it will appear in your menu bar as "---"
2. Click the menu bar icon
3. Click "Login to Claude.ai" button
4. A window will open with Claude.ai login page
5. Login with your Claude.ai credentials
6. The app will automatically capture your session
7. The menu bar will update to show your current session percentage (e.g., "42%")

### Menu Bar Icon

The menu bar displays your current session usage percentage:
- **Blue text (0-74%)** - Normal usage
- **Orange text (75-89%)** - High usage warning
- **Red text (90-100%)** - Critical usage level

### Popover Window

Click the menu bar icon to open the popover showing:

**Current Session (5-hour limit):**
- Usage percentage with color-coded progress bar
- Time remaining until session resets
- Visual indicator (blue/orange/red)

**Weekly Limit (7-day period):**
- Weekly usage percentage
- Time remaining until weekly reset (Wednesdays 7:00 AM)
- Visual indicator

**Controls:**
- 🔄 Refresh button - Update data immediately
- 🚪 Logout button - Clear credentials and logout

## Understanding the Display

### Color Coding

Both the menu bar icon and progress bars use color coding:
- **Blue** - Normal (0-74%)
- **Orange** - Warning (75-89%)
- **Red** - Critical (90-100%)

### Session Reset

The 5-hour session resets automatically after 5 hours of inactivity or when the timer expires.

### Weekly Reset

The weekly limit resets every Wednesday at 7:00 AM (based on your timezone).

## Configuration

### Auto-start on Login

To launch ClaudeUsageBar automatically when you login:

1. System Settings > General > Login Items
2. Click the "+" button
3. Select ClaudeUsageBar.app
4. Enable the app

### Refresh Interval

The app auto-refreshes every 5 minutes. To change this:

Edit `ClaudeUsageBarApp.swift` line ~42:

```swift
Timer.scheduledTimer(withTimeInterval: 300, repeats: true) // 300 = 5 minutes
```

Change `300` to your desired interval in seconds.

## Troubleshooting

### App not appearing in menu bar

- Check if the app is running in Activity Monitor
- Try quitting and relaunching the app
- Restart your Mac

### "Login Required" persists

- Your Claude.ai session may have expired
- Click "Logout" then "Login to Claude.ai" again
- Make sure you can access Claude.ai in Safari

### Data not updating

- Click the refresh button manually
- Check your internet connection
- Ensure Claude.ai is accessible
- Try logging out and back in

### Build errors in Xcode

```bash
# Clean build folder
# Xcode: Product > Clean Build Folder (⌘⇧K)

# Or from command line:
xcodebuild clean -project ClaudeUsageBar.xcodeproj
```

### Keychain access prompts

On first run, macOS may ask for keychain access. Click "Always Allow" to avoid repeated prompts.

## Privacy & Security

- **Local Storage Only** - Credentials stored in macOS Keychain
- **No Third-Party Servers** - Direct communication with Claude.ai only
- **Secure HTTPS** - All API calls use encrypted connections
- **Sandboxed** - App runs in macOS sandbox for security
- **Open Source** - All code is available for review

## Technical Details

**Built with:**
- Swift 5.9+
- SwiftUI for UI
- Foundation URLSession for networking
- Security framework for Keychain storage
- WebKit for login flow

**Architecture:**
- Native macOS menu bar app (NSStatusItem)
- MVVM pattern with ObservableObject
- Async/await for network calls
- Secure credential storage in Keychain

**API Endpoints:**
```
https://claude.ai/api/organizations          # Fetch organization ID
https://claude.ai/api/organizations/{id}/usage  # Fetch usage data
```

**Storage:**
```
Keychain Service: com.claudeusage.menubar
Accounts: sessionKey, organizationId
```

## Comparison with Electron Version

| Feature | macOS (Swift) | Windows (Electron) |
|---------|---------------|-------------------|
| Memory Usage | ~20-30 MB | ~80-150 MB |
| App Size | ~2-3 MB | ~150-200 MB |
| Battery Impact | Minimal | Moderate |
| Native Feel | ✅ 100% Native | ❌ Web-based |
| Menu Bar | ✅ Native | ❌ System Tray |
| Auto-refresh | ✅ 5 min | ✅ 5 min |
| Secure Storage | ✅ Keychain | ✅ Encrypted |

## Development

### Project Structure

```
ClaudeUsageBar/
├── ClaudeUsageBar.xcodeproj/
│   └── project.pbxproj
└── ClaudeUsageBar/
    ├── ClaudeUsageBarApp.swift      # Main app & menu bar
    ├── ContentView.swift             # Popover UI
    ├── ClaudeAPIClient.swift         # API client
    ├── KeychainManager.swift         # Secure storage
    ├── MenuBarView.swift             # Placeholder
    ├── Info.plist                    # App configuration
    ├── ClaudeUsageBar.entitlements   # Sandbox permissions
    └── Assets.xcassets/              # App icons
```

### Adding Features

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly on both Apple Silicon and Intel
5. Submit a pull request

## Roadmap

- [x] macOS menu bar app
- [x] Session usage display
- [x] Weekly usage display
- [x] Auto-refresh
- [x] Keychain storage
- [ ] Notification alerts at usage thresholds
- [ ] Custom refresh intervals in UI
- [ ] Usage history graphs
- [ ] Multiple account support
- [ ] Keyboard shortcuts
- [ ] Sparkle auto-updater integration

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use and modify as needed.

## Disclaimer

This is an unofficial tool and is not affiliated with or endorsed by Anthropic. Use at your own discretion.

## Support

If you encounter issues:
1. Check the [Issues](../../issues) page
2. Create a new issue with:
   - macOS version
   - Mac model (Intel/Apple Silicon)
   - Error messages or screenshots
   - Steps to reproduce

---

Made with ❤️ for the Claude.ai community | macOS Edition
