import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

let Gold = Color(hex: 0xD4AF37)
let DeepGreen = Color(hex: 0x06281E)
let NightGreen = Color(hex: 0x021510)
let Ivory = Color(hex: 0xFFF8E7)
let RedResult = Color(hex: 0xD50000)

/// الرقعة للعربية، وخط Serif للفرنسية والإنجليزية
func appFont(_ lang: Lang, size: CGFloat, bold: Bool = false) -> Font {
    if lang == .ar {
        return .custom(bold ? "ArefRuqaa-Bold" : "ArefRuqaa-Regular", size: size)
    }
    return .system(size: size, weight: bold ? .bold : .regular, design: .serif)
}
