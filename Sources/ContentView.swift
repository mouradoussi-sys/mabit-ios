import SwiftUI

struct ContentView: View {
    @AppStorage("lang") private var langCode: String = Lang.deviceDefault
    @State private var showSplash = true

    private var lang: Lang { Lang(rawValue: langCode) ?? .ar }

    var body: some View {
        ZStack {
            if showSplash {
                SplashView(lang: lang) {
                    withAnimation(.easeInOut(duration: 0.9)) { showSplash = false }
                }
                .transition(.opacity)
            } else {
                CalcView(lang: lang) { langCode = $0.rawValue }
                    .transition(.opacity)
            }
        }
        .environment(\.layoutDirection, lang.rtl ? .rightToLeft : .leftToRight)
        .preferredColorScheme(.dark)
    }
}

/// واجهة الافتتاح: مخيمات منى
struct SplashView: View {
    let lang: Lang
    let onDone: () -> Void

    var body: some View {
        let s = strings(lang)
        ZStack {
            Canvas { ctx, size in drawMinaScene(ctx, size: size) }
                .ignoresSafeArea()
            VStack {
                VStack(spacing: 4) {
                    Text(s.appName)
                        .font(appFont(lang, size: CGFloat(s.splashSize), bold: true))
                        .foregroundColor(Gold)
                        .multilineTextAlignment(.center)
                    Text(s.splashSub)
                        .font(appFont(lang, size: 22))
                        .foregroundColor(Ivory.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 70)
                Spacer()
                Text(s.tap)
                    .font(appFont(lang, size: 16))
                    .foregroundColor(Gold.opacity(0.8))
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 16)
        }
        .contentShape(Rectangle())
        .onTapGesture { onDone() }
        .task {
            try? await Task.sleep(nanoseconds: 3_500_000_000)
            onDone()
        }
    }
}
