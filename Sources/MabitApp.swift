import SwiftUI
import CoreText

@main
struct MabitApp: App {
    init() { registerFonts() }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

/// تسجيل خط الرقعة (Aref Ruqaa) المضمَّن في التطبيق
func registerFonts() {
    for name in ["aref_ruqaa", "aref_ruqaa_bold"] {
        if let url = Bundle.main.url(forResource: name, withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
