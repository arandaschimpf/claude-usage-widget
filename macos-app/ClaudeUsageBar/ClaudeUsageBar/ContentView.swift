import SwiftUI
import WebKit

struct ContentView: View {
    @ObservedObject var apiClient: ClaudeAPIClient
    @State private var showingLoginSheet = false
    @State private var isRefreshing = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Claude Usage")
                    .font(.headline)
                Spacer()
                Button(action: {
                    Task {
                        await refreshData()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                        .rotationEffect(.degrees(isRefreshing ? 360 : 0))
                        .animation(isRefreshing ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: isRefreshing)
                }
                .buttonStyle(.plain)
                .disabled(isRefreshing)
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            if apiClient.isLoggedIn {
                if let usage = apiClient.currentUsage {
                    // Usage display
                    ScrollView {
                        VStack(spacing: 20) {
                            // Session Usage
                            UsageSection(
                                title: "Current Session",
                                subtitle: "5-hour limit",
                                utilization: usage.fiveHour.utilization,
                                resetsAt: usage.fiveHour.resetsAt
                            )

                            Divider()

                            // Weekly Usage
                            UsageSection(
                                title: "Weekly Limit",
                                subtitle: "7-day period",
                                utilization: usage.sevenDay.utilization,
                                resetsAt: usage.sevenDay.resetsAt
                            )
                        }
                        .padding()
                    }
                } else {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Loading usage data...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                Divider()

                // Footer
                HStack {
                    Button("Logout") {
                        apiClient.clearCredentials()
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.red)

                    Spacer()

                    if let errorMessage = apiClient.errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .lineLimit(1)
                    }
                }
                .padding()
            } else {
                // Login required
                VStack(spacing: 20) {
                    Image(systemName: "person.crop.circle.badge.exclamationmark")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)

                    Text("Login Required")
                        .font(.headline)

                    Text("Please login to Claude.ai to view your usage statistics.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Button("Login to Claude.ai") {
                        showingLoginSheet = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            }
        }
        .frame(width: 320, height: 400)
        .sheet(isPresented: $showingLoginSheet) {
            LoginView(apiClient: apiClient, isPresented: $showingLoginSheet)
        }
    }

    func refreshData() async {
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            _ = try await apiClient.fetchUsage()
        } catch {
            print("Error refreshing: \(error)")
        }
    }
}

struct UsageSection: View {
    let title: String
    let subtitle: String
    let utilization: Double
    let resetsAt: String?

    var utilizationPercentage: Int {
        Int(utilization.rounded())
    }

    var progressColor: Color {
        if utilization >= 90 {
            return .red
        } else if utilization >= 75 {
            return .orange
        } else {
            return .blue
        }
    }

    var remainingTime: String {
        guard let resetsAt = resetsAt else {
            return "Not started"
        }

        let dateFormatter = ISO8601DateFormatter()
        guard let resetDate = dateFormatter.date(from: resetsAt) else {
            return "Invalid date"
        }

        let now = Date()
        let diff = resetDate.timeIntervalSince(now)

        if diff <= 0 {
            return "Resetting..."
        }

        let hours = Int(diff / 3600)
        let minutes = Int((diff.truncatingRemainder(dividingBy: 3600)) / 60)

        if hours >= 24 {
            let days = hours / 24
            let remainingHours = hours % 24
            return "\(days)d \(remainingHours)h"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(utilizationPercentage)%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(progressColor)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(progressColor)
                        .frame(width: geometry.size.width * (utilization / 100), height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)

            // Timer
            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Resets in: \(remainingTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
            }
        }
    }
}

struct LoginView: View {
    @ObservedObject var apiClient: ClaudeAPIClient
    @Binding var isPresented: Bool
    @State private var isLoggingIn = false
    @State private var loginError: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("Login to Claude.ai")
                .font(.headline)
                .padding(.top)

            if isLoggingIn {
                ProgressView()
                Text("Checking login status...")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                WebView(apiClient: apiClient, isPresented: $isPresented, isLoggingIn: $isLoggingIn, loginError: $loginError)

                if let error = loginError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }

            HStack {
                Button("Cancel") {
                    isPresented = false
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom)
        }
        .frame(width: 600, height: 500)
    }
}

struct WebView: NSViewRepresentable {
    @ObservedObject var apiClient: ClaudeAPIClient
    @Binding var isPresented: Bool
    @Binding var isLoggingIn: Bool
    @Binding var loginError: String?

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.configuration.websiteDataStore = WKWebsiteDataStore.default()

        // Load Claude.ai
        if let url = URL(string: "https://claude.ai") {
            webView.load(URLRequest(url: url))
        }

        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        var checkTimer: Timer?

        init(_ parent: WebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Start checking for session cookie
            checkTimer?.invalidate()
            checkTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
                self?.checkForSession(webView: webView)
            }
        }

        func checkForSession(webView: WKWebView) {
            let cookieStore = webView.configuration.websiteDataStore.httpCookieStore

            cookieStore.getAllCookies { [weak self] cookies in
                guard let self = self else { return }

                if let sessionCookie = cookies.first(where: { $0.name == "sessionKey" }) {
                    let sessionKey = sessionCookie.value

                    Task { @MainActor in
                        self.parent.isLoggingIn = true
                        self.checkTimer?.invalidate()
                        self.checkTimer = nil

                        do {
                            let orgId = try await self.parent.apiClient.fetchOrganizations(sessionKey: sessionKey)
                            self.parent.apiClient.saveCredentials(sessionKey: sessionKey, organizationId: orgId)
                            _ = try await self.parent.apiClient.fetchUsage()

                            self.parent.isPresented = false
                        } catch {
                            self.parent.loginError = "Login failed. Please try again."
                            self.parent.isLoggingIn = false
                        }
                    }
                }
            }
        }

        deinit {
            checkTimer?.invalidate()
        }
    }
}
