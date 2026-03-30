import SwiftUI
import WebKit

// MARK: - View

struct HotThisWeekView: View {
    @State private var isLoading = true
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Orange section header banner
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                    Text("HOT THIS WEEK")
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1.5)
                    Spacer()
                    Text("Powered by AEM")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.75))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.bpOrange)

                // AEM embed web component
                ZStack {
                    AEMEmbedWebView(isLoading: $isLoading, errorMessage: $errorMessage)

                    if isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Color.bpGreen))
                                .scaleEffect(1.4)
                            Text("Loading live content…")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.bpCream)
                    }

                    if let error = errorMessage {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 36))
                                .foregroundColor(Color.bpOrange)
                            Text("Could not load content")
                                .font(.headline)
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.bpCream)
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {}) {
                        Image(systemName: "line.3.horizontal")
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("BASS PRO SHOPS")
                        .font(.system(size: 17, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1.5)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "cart")
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
}

// MARK: - AEM Embed WebView

/// Renders the `<aem-embed>` web component inside a WKWebView.
/// Per https://www.aem.live/docs/aem-embed, the component fetches
/// `.plain.html` from the given URL, loads each block's CSS/JS,
/// and renders content in an isolated Shadow DOM.
struct AEMEmbedWebView: UIViewRepresentable {
    @Binding var isLoading: Bool
    @Binding var errorMessage: String?

    // Fragment to embed
    static let fragmentURL = "https://main--basspro--adobedevxsc.aem.page/fragments/hot-this-week/"

    // jsDelivr CDN: serves the correct Content-Type (application/javascript)
    // so WebKit will execute it as an ES module.
    // raw.githubusercontent.com sends text/plain, which browsers refuse to run as a module.
    static let embedScriptURL = "https://cdn.jsdelivr.net/gh/adobe/aem-embed@main/scripts/aem-embed.js"

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()

        // ── Console log forwarding ──────────────────────────────────────────
        // Bridge JS console.log / warn / error → Xcode debug console.
        // View output in Xcode under: View > Debug Area > Activate Console
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "consoleLog")
        contentController.add(context.coordinator, name: "consoleError")
        contentController.add(context.coordinator, name: "consoleWarn")

        let consoleScript = WKUserScript(source: """
            (function() {
                function fwd(level, handler) {
                    const orig = console[level].bind(console);
                    console[level] = function(...args) {
                        orig(...args);
                        try {
                            window.webkit.messageHandlers[handler].postMessage(
                                args.map(a => {
                                    try { return typeof a === 'object' ? JSON.stringify(a) : String(a); }
                                    catch(e) { return '[unserializable]'; }
                                }).join(' ')
                            );
                        } catch(_) {}
                    };
                }
                fwd('log',   'consoleLog');
                fwd('warn',  'consoleWarn');
                fwd('error', 'consoleError');

                // Also capture unhandled JS errors
                window.addEventListener('error', function(e) {
                    window.webkit.messageHandlers.consoleError.postMessage(
                        '[JS ERROR] ' + e.message + ' @ ' + e.filename + ':' + e.lineno
                    );
                });

                // Capture unhandled promise rejections
                window.addEventListener('unhandledrejection', function(e) {
                    window.webkit.messageHandlers.consoleError.postMessage(
                        '[PROMISE REJECTION] ' + (e.reason ? String(e.reason) : 'unknown')
                    );
                });
            })();
        """, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        contentController.addUserScript(consoleScript)
        config.userContentController = contentController
        // ────────────────────────────────────────────────────────────────────

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.bounces = true

        // Load the HTML with the AEM origin as baseURL so the web component's
        // relative fetches resolve correctly.
        webView.loadHTMLString(Self.makeHTML(), baseURL: URL(string: "https://main--basspro--adobedevxsc.aem.page/"))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    // MARK: HTML payload

    static func makeHTML() -> String {
        """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">

            <!-- aem-embed web component — https://www.aem.live/docs/aem-embed        -->
            <!-- jsDelivr CDN is required: raw.githubusercontent.com sends text/plain  -->
            <!-- which WebKit refuses to execute as an ES module.                      -->
            <script type="module" src="\(embedScriptURL)"></script>

            <style>
                *, *::before, *::after { box-sizing: border-box; }
                html {
                    /* Prevent horizontal scroll — content must stay within the WKWebView width */
                    overflow-x: hidden;
                }
                body {
                    margin: 0;
                    padding: 0;
                    overflow-x: hidden;
                    background: #F5F0EB;
                    font-family: -apple-system, BlinkMacSystemFont, 'Helvetica Neue', sans-serif;
                    -webkit-text-size-adjust: 100%;
                    /* Prevent the body from being wider than the viewport */
                    max-width: 100vw;
                }
                aem-embed {
                    display: block;
                    width: 100%;
                    max-width: 100vw;
                    overflow-x: hidden;
                }
            </style>
        </head>
        <body>
            <!--
                <aem-embed> fetches \(fragmentURL).plain.html,
                discovers EDS blocks, loads their CSS/JS, and renders
                everything inside an isolated Shadow DOM.
            -->
            <aem-embed url="\(fragmentURL)"></aem-embed>

            <script type="module">
                // Log when the custom element upgrades so we know the script loaded
                customElements.whenDefined('aem-embed').then(() => {
                    console.log('[aem-embed] custom element defined ✓');
                }).catch(err => {
                    console.error('[aem-embed] custom element failed to define:', err);
                });
            </script>
        </body>
        </html>
        """
    }

    // MARK: Coordinator — navigation + console bridge

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        let parent: AEMEmbedWebView

        init(_ parent: AEMEmbedWebView) {
            self.parent = parent
        }

        // ── WKScriptMessageHandler ─────────────────────────────────────────

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            let body = message.body as? String ?? "(empty)"
            switch message.name {
            case "consoleLog":   print("🌐 [WebView LOG]   \(body)")
            case "consoleWarn":  print("🌐 [WebView WARN]  \(body)")
            case "consoleError": print("🌐 [WebView ERROR] \(body)")
            default: break
            }
        }

        // ── WKNavigationDelegate ───────────────────────────────────────────

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.isLoading = true
                self.parent.errorMessage = nil
            }
            print("🌐 [WebView] Navigation started")
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("🌐 [WebView] HTML shell loaded — waiting for aem-embed to fetch content…")
            // aem-embed fetches content asynchronously after the HTML shell loads.
            // Poll the DOM height to detect when real content has rendered.
            pollForContent(webView: webView, attempts: 0)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("🌐 [WebView ERROR] Navigation failed: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.parent.isLoading = false
                self.parent.errorMessage = error.localizedDescription
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("🌐 [WebView ERROR] Provisional navigation failed: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.parent.isLoading = false
                self.parent.errorMessage = error.localizedDescription
            }
        }

        // Poll the shadow DOM height — once it grows beyond the shell height
        // we know the aem-embed component has rendered real content.
        private func pollForContent(webView: WKWebView, attempts: Int) {
            guard attempts < 20 else {
                print("🌐 [WebView] Timed out waiting for aem-embed content (20 attempts)")
                DispatchQueue.main.async { self.parent.isLoading = false }
                return
            }
            let js = """
                (function() {
                    const el = document.querySelector('aem-embed');
                    if (!el) return 0;
                    const sh = el.shadowRoot;
                    return sh ? sh.querySelector('main, div, section')?.offsetHeight ?? 0 : 0;
                })()
            """
            webView.evaluateJavaScript(js) { result, error in
                let height = (result as? CGFloat) ?? 0
                print("🌐 [WebView] aem-embed shadow height: \(height)px (attempt \(attempts + 1))")
                if height > 50 {
                    DispatchQueue.main.async { self.parent.isLoading = false }
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                        self.pollForContent(webView: webView, attempts: attempts + 1)
                    }
                }
            }
        }
    }
}

#Preview {
    HotThisWeekView()
}
