import SwiftUI
import WebKit
import UIKit

// Trident IPA shell v7:
// - WKWebView loads the live site full-screen (no black bars, see build.yml plist patch)
// - a NATIVE floating Liquid Glass pill floats over the page with
//   Back / Forward / Reload / Home. On iOS 26+ it uses the real system
//   .glassEffect() Liquid Glass material (refraction + specular edge sampled
//   from the page behind it); older systems fall back to ultraThinMaterial.
//   This bar is drawn by the app itself, so it gets Apple's real glass -
//   the page inside stays web content.
// NOTE: glassEffect() needs the iOS 26 SDK to compile, so build.yml runs
// on macos-26 / macos-latest (Xcode 26) only.

final class WebCoordinator: NSObject, ObservableObject, WKNavigationDelegate {
    @Published var canGoBack = false
    @Published var canGoForward = false

    let homeURL = URL(string: "https://claudebutbetter.apps.bot-hosting.cloud")!
    weak var webView: WKWebView?
    private var backObs: NSKeyValueObservation?
    private var forwardObs: NSKeyValueObservation?

    func attach(_ webView: WKWebView) {
        self.webView = webView
        webView.navigationDelegate = self
        backObs = webView.observe(\.canGoBack, options: [.initial, .new]) { [weak self] wv, _ in
            DispatchQueue.main.async { self?.canGoBack = wv.canGoBack }
        }
        forwardObs = webView.observe(\.canGoForward, options: [.initial, .new]) { [weak self] wv, _ in
            DispatchQueue.main.async { self?.canGoForward = wv.canGoForward }
        }
    }

    func goHome() {
        webView?.load(URLRequest(url: homeURL))
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.targetFrame == nil {
            if let url = navigationAction.request.url {
                UIApplication.shared.open(url)
            }
            decisionHandler(.cancel)
        } else {
            decisionHandler(.allow)
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    @ObservedObject var coordinator: WebCoordinator

    func makeCoordinator() -> WebCoordinator {
        coordinator
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.underPageBackgroundColor = .black
        coordinator.attach(webView)
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
    }
}

// The floating native-glass pill: real Liquid Glass blurring/refracting
// the web page behind it, like the floating bars in Apple's own apps.
struct GlassBar: View {
    @ObservedObject var coordinator: WebCoordinator

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                pillContent
                    .glassEffect(.regular, in: Capsule())
            } else {
                pillContent
                    .background(Capsule().fill(.ultraThinMaterial))
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.35), lineWidth: 0.75))
                    .shadow(color: Color.black.opacity(0.35), radius: 14, x: 0, y: 5)
            }
        }
    }

    private var pillContent: some View {
        HStack(spacing: 24) {
            glassButton(systemName: "chevron.backward", enabled: coordinator.canGoBack) {
                coordinator.webView?.goBack()
            }
            glassButton(systemName: "chevron.forward", enabled: coordinator.canGoForward) {
                coordinator.webView?.goForward()
            }
            glassButton(systemName: "arrow.clockwise", enabled: true) {
                coordinator.webView?.reload()
            }
            glassButton(systemName: "house.fill", enabled: true) {
                coordinator.goHome()
            }
        }
        .font(.system(size: 15, weight: .semibold))
        .foregroundColor(.white)
        .padding(.horizontal, 22)
        .padding(.vertical, 11)
    }

    private func glassButton(systemName: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .frame(width: 30, height: 24)
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1.0 : 0.35)
        .disabled(!enabled)
    }
}

struct ContentView: View {
    @StateObject private var coordinator = WebCoordinator()

    var body: some View {
        ZStack(alignment: .top) {
            WebView(url: coordinator.homeURL, coordinator: coordinator)
                .ignoresSafeArea()
            // Sits in the safe area at the top-centre: empty space on both the
            // home screen (toggle left, snow pill right) and chat header
            // (title left, Share right), so it covers nothing.
            GlassBar(coordinator: coordinator)
                .padding(.top, 6)
        }
        .preferredColorScheme(.dark)
    }
}
