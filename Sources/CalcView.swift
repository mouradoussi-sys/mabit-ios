import SwiftUI

private let DAY = 24 * 60

func fmt(_ totalMin: Int) -> String {
    let m = ((totalMin % DAY) + DAY) % DAY
    return String(format: "%02d:%02d", m / 60, m % 60)
}

private enum PickerKind { case maghrib, fajr }

struct CalcView: View {
    let lang: Lang
    let setLang: (Lang) -> Void

    @State private var maghrib: Int? = nil
    @State private var fajr: Int? = nil
    @State private var extra: Double = 30          // يبدأ التطبيق بـ 30 دقيقة
    @State private var activePicker: PickerKind? = nil
    @State private var showAbout = false

    private var s: Str { strings(lang) }

    var body: some View {
        ZStack {
            CalcBackground().ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 10) {
                    topBar

                    Text(s.title)
                        .font(appFont(lang, size: lang == .ar ? 34 : 22, bold: true))
                        .foregroundColor(Gold)
                        .multilineTextAlignment(.center)
                    Text(s.subtitle)
                        .font(appFont(lang, size: lang == .ar ? 20 : 14))
                        .foregroundColor(Ivory)
                        .multilineTextAlignment(.center)
                    Rectangle().fill(Gold).frame(width: 120, height: 1)

                    GoldButton(text: s.maghribBtn + (maghrib.map(fmt) ?? s.choose), lang: lang) {
                        activePicker = .maghrib
                    }
                    GoldButton(text: s.fajrBtn + (fajr.map(fmt) ?? s.choose), lang: lang) {
                        activePicker = .fajr
                    }

                    Text(s.extra(Int(extra)))
                        .font(appFont(lang, size: 20))
                        .foregroundColor(Ivory)

                    GoldSlider(value: $extra, range: 30...60, reversed: lang.rtl)
                    HStack {
                        Text("30 \(s.minShort)")
                        Spacer()
                        Text("60 \(s.minShort)")
                    }
                    .font(appFont(lang, size: 14))
                    .foregroundColor(Ivory.opacity(0.85))
                    .padding(.horizontal, 4)

                    if let m = maghrib, let f = fajr {
                        let night = (((f - m) % DAY) + DAY) % DAY
                        let result = f - (night / 2 + Int(extra))
                        Text(fmt(result))
                            .font(appFont(lang, size: 68, bold: true))
                            .foregroundColor(RedResult)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Ivory, in: RoundedRectangle(cornerRadius: 28))
                            .overlay(RoundedRectangle(cornerRadius: 28).stroke(RedResult, lineWidth: 4))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 16)
            }

            if let kind = activePicker {
                let isMaghrib = kind == .maghrib
                TimeDialog(
                    lang: lang,
                    title: isMaghrib ? s.maghribTitle : s.fajrTitle,
                    hours: isMaghrib ? Array(12...23) : Array(1...12),
                    initial: isMaghrib ? maghrib : fajr,
                    onCancel: { activePicker = nil },
                    onOK: { value in
                        if isMaghrib { maghrib = value } else { fajr = value }
                        activePicker = nil
                    }
                )
            }

            if showAbout {
                AboutDialog(lang: lang) { showAbout = false }
            }
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 10) {
                ForEach(Lang.allCases, id: \.self) { l in
                    Button { setLang(l) } label: {
                        Text(l.rawValue.uppercased())
                            .font(.system(size: 13))
                            .foregroundColor(l == lang ? Gold : Ivory.opacity(0.55))
                            .underline(l == lang)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 6)
                    }
                }
            }
            Spacer()
            Button { showAbout = true } label: {
                Text("i")
                    .font(.system(size: 15, design: .serif))
                    .foregroundColor(Gold)
                    .frame(width: 28, height: 28)
                    .overlay(Circle().stroke(Gold.opacity(0.8), lineWidth: 1))
            }
        }
    }
}

struct GoldButton: View {
    let text: String
    let lang: Lang
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(appFont(lang, size: lang == .ar ? 20 : 16))
                .foregroundColor(Gold)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .padding(.horizontal, 8)
                .background(Color.black.opacity(0.2), in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Gold, lineWidth: 1.5))
        }
    }
}

/// منزلق ذهبي بمؤشر دائري؛ يبدأ من اليمين في العربية
struct GoldSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let reversed: Bool

    var body: some View {
        GeometryReader { g in
            let thumb: CGFloat = 24
            let w = max(g.size.width - thumb, 1)
            let frac = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
            let pos = (reversed ? 1 - frac : frac) * w          // الحافة اليسرى للمؤشر
            let activeWidth = reversed ? g.size.width - pos - thumb / 2 : pos + thumb / 2
            let activeX = reversed ? pos + thumb / 2 : 0

            ZStack(alignment: .topLeading) {
                Capsule().fill(Gold.opacity(0.3))
                    .frame(height: 4)
                    .offset(y: (thumb - 4) / 2)
                Capsule().fill(Gold)
                    .frame(width: activeWidth, height: 4)
                    .offset(x: activeX, y: (thumb - 4) / 2)
                Circle().fill(Gold)
                    .frame(width: thumb, height: thumb)
                    .offset(x: pos)
            }
            .frame(height: thumb)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { drag in
                    var f = (drag.location.x - thumb / 2) / w
                    f = min(max(f, 0), 1)
                    if reversed { f = 1 - f }
                    let v = range.lowerBound + Double(f) * (range.upperBound - range.lowerBound)
                    value = v.rounded()
                }
            )
        }
        .frame(height: 24)
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// إطار نافذة حوارية بنفس ألوان التطبيق
struct DialogCard<Content: View>: View {
    let onDismiss: () -> Void
    let content: Content

    init(onDismiss: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.onDismiss = onDismiss
        self.content = content()
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            content
                .padding(24)
                .background(DeepGreen, in: RoundedRectangle(cornerRadius: 28))
                .overlay(RoundedRectangle(cornerRadius: 28).stroke(Gold.opacity(0.4), lineWidth: 1))
                .padding(.horizontal, 28)
        }
    }
}

struct AboutDialog: View {
    let lang: Lang
    let onClose: () -> Void

    var body: some View {
        let s = strings(lang)
        DialogCard(onDismiss: onClose) {
            VStack(alignment: .leading, spacing: 12) {
                Text(s.about)
                    .font(appFont(lang, size: 26, bold: true))
                    .foregroundColor(Gold)
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.aboutText)
                            .font(.system(size: 16))
                            .foregroundColor(Ivory)
                            .lineSpacing(6)
                            .multilineTextAlignment(.leading)
                        Text(s.version)
                            .font(.system(size: 13))
                            .foregroundColor(Gold.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 360)
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Text(s.close).font(appFont(lang, size: 20)).foregroundColor(Gold)
                    }
                }
            }
        }
    }
}

struct TimeDialog: View {
    let lang: Lang
    let title: String
    let hours: [Int]
    let onCancel: () -> Void
    let onOK: (Int) -> Void

    @State private var h: Int
    @State private var m: Int

    init(lang: Lang, title: String, hours: [Int], initial: Int?,
         onCancel: @escaping () -> Void, onOK: @escaping (Int) -> Void) {
        self.lang = lang
        self.title = title
        self.hours = hours
        self.onCancel = onCancel
        self.onOK = onOK
        var startHour = hours[0]
        if let i = initial, hours.contains(i / 60) { startHour = i / 60 }
        _h = State(initialValue: startHour)
        _m = State(initialValue: initial.map { $0 % 60 } ?? 0)
    }

    var body: some View {
        let s = strings(lang)
        DialogCard(onDismiss: onCancel) {
            VStack(alignment: .leading, spacing: 16) {
                Text(title)
                    .font(appFont(lang, size: 26, bold: true))
                    .foregroundColor(Gold)
                // الساعة على اليسار والدقائق على اليمين (HH:MM)
                HStack(spacing: 12) {
                    PickColumn(items: hours, selected: $h)
                    PickColumn(items: Array(0...59), selected: $m)
                }
                .frame(height: 230)
                .environment(\.layoutDirection, .leftToRight)
                HStack(spacing: 20) {
                    Spacer()
                    Button(action: onCancel) {
                        Text(s.cancel).font(appFont(lang, size: 20)).foregroundColor(Ivory)
                    }
                    Button { onOK(h * 60 + m) } label: {
                        Text(s.ok).font(appFont(lang, size: 20)).foregroundColor(Gold)
                    }
                }
            }
        }
    }
}

struct PickColumn: View {
    let items: [Int]
    @Binding var selected: Int

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 4) {
                    ForEach(items, id: \.self) { v in
                        Text(String(format: "%02d", v))
                            .font(.system(size: 22))
                            .foregroundColor(v == selected ? NightGreen : Ivory)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(v == selected ? Gold : Color.clear,
                                        in: RoundedRectangle(cornerRadius: 10))
                            .contentShape(Rectangle())
                            .onTapGesture { selected = v }
                            .id(v)
                    }
                }
            }
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
        }
    }
}
