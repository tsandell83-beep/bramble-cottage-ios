import SwiftUI
import WebKit

/// Hosts the bundled game page. localStorage is mirrored into UserDefaults so
/// saves survive even if iOS clears web data for the bundled file origin.
struct GameWebView: UIViewRepresentable {
    static let saveKey = "bramble.localStorage"

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let saved = UserDefaults.standard.string(forKey: Self.saveKey) ?? "{}"
        let js = """
        (function(){
          try {
            var saved = \(saved);
            for (var k in saved) { if (localStorage.getItem(k) === null) localStorage.setItem(k, saved[k]); }
          } catch(e) {}
          function sync(){
            try {
              var o = {};
              for (var i = 0; i < localStorage.length; i++) { var k = localStorage.key(i); o[k] = localStorage.getItem(k); }
              window.webkit.messageHandlers.save.postMessage(JSON.stringify(o));
            } catch(e) {}
          }
          var P = Storage.prototype, s = P.setItem, r = P.removeItem, c = P.clear;
          P.setItem = function(){ s.apply(this, arguments); sync(); };
          P.removeItem = function(){ r.apply(this, arguments); sync(); };
          P.clear = function(){ c.apply(this, arguments); sync(); };
        })();
        """
        config.userContentController.addUserScript(
            WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(context.coordinator, name: "save")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsBackForwardNavigationGestures = false

        if let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
            if let json = message.body as? String {
                UserDefaults.standard.set(json, forKey: GameWebView.saveKey)
            }
        }
    }
}
