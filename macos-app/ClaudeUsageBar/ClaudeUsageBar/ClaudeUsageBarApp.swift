import SwiftUI

@main
struct ClaudeUsageBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    var apiClient: ClaudeAPIClient?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.title = "---%"
            button.action = #selector(togglePopover)
            button.target = self
        }

        // Create popover
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 320, height: 400)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: ContentView(apiClient: getAPIClient()))

        // Start fetching data
        Task {
            await refreshUsage()
        }

        // Set up timer to refresh every 5 minutes
        Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task {
                await self?.refreshUsage()
            }
        }
    }

    func getAPIClient() -> ClaudeAPIClient {
        if apiClient == nil {
            apiClient = ClaudeAPIClient()
        }
        return apiClient!
    }

    @objc func togglePopover() {
        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                if let button = statusItem?.button {
                    popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                }
            }
        }
    }

    @MainActor
    func refreshUsage() async {
        let client = getAPIClient()

        do {
            let usage = try await client.fetchUsage()

            // Update status bar with session percentage
            let sessionPercentage = Int(usage.fiveHour.utilization)
            if let button = statusItem?.button {
                button.title = "\(sessionPercentage)%"

                // Change color based on usage
                if sessionPercentage >= 90 {
                    button.contentTintColor = .systemRed
                } else if sessionPercentage >= 75 {
                    button.contentTintColor = .systemOrange
                } else {
                    button.contentTintColor = nil
                }
            }
        } catch {
            if let button = statusItem?.button {
                button.title = "---"
                button.contentTintColor = nil
            }
        }
    }
}
