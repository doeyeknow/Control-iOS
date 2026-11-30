import SwiftUI
import WebKit

struct BrowserView: View {
    @State private var address = "https://launcher.eyeknow.app"
    @State private var url: URL? = URL(string: "https://launcher.eyeknow.app")

    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    TextField("Address", text: $address)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                    Button("Go") {
                        var text = address
                        if !text.hasPrefix("http") { text = "https://" + text }
                        url = URL(string: text)
                    }
                }
                .padding()
                if let url {
                    WebView(url: url)
                }
            }
            .navigationTitle("Browser")
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        return WKWebView(frame: .zero, configuration: config)
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url != url {
            webView.load(URLRequest(url: url))
        }
    }
}
