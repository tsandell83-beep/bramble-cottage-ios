import SwiftUI

@main
struct BrambleCottageApp: App {
    var body: some Scene {
        WindowGroup {
            GameWebView()
                .ignoresSafeArea()
                .background(Color(red: 0.56, green: 0.82, blue: 0.95))
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
