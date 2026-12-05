import SwiftUI

struct SeededRNG: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

/// زخرفة إسلامية: نجمة ثمانية (مربعان متداخلان) تتكرر على الشاشة
func drawIslamicPattern(_ ctx: GraphicsContext, size: CGSize, cell: CGFloat, alpha: Double) {
    let r = cell * 0.46
    var y = cell / 2
    while y < size.height + cell {
        var x = cell / 2
        while x < size.width + cell {
            for rot in [45.0, 0.0] {
                var p = Path()
                for i in 0..<4 {
                    let a = (rot + 90.0 * Double(i)) * Double.pi / 180
                    let pt = CGPoint(x: x + r * CGFloat(cos(a)), y: y + r * CGFloat(sin(a)))
                    if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                }
                p.closeSubpath()
                ctx.stroke(p, with: .color(Gold.opacity(alpha)), lineWidth: 0.8)
            }
            let c = r * 0.28
            ctx.stroke(Path(ellipseIn: CGRect(x: x - c, y: y - c, width: 2 * c, height: 2 * c)),
                       with: .color(Gold.opacity(alpha * 0.7)), lineWidth: 0.8)
            x += cell
        }
        y += cell
    }
}

private func circle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path {
    Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r))
}

private func polygon(_ pts: [CGPoint]) -> Path {
    var p = Path()
    p.move(to: pts[0])
    for pt in pts.dropFirst() { p.addLine(to: pt) }
    p.closeSubpath()
    return p
}

private func verticalGradient(_ colors: [Color], from y0: CGFloat, to y1: CGFloat) -> GraphicsContext.Shading {
    .linearGradient(Gradient(colors: colors), startPoint: CGPoint(x: 0, y: y0), endPoint: CGPoint(x: 0, y: y1))
}

/// الكعبة المشرفة بشكل مبسط
func drawKaaba(_ ctx: GraphicsContext, cx: CGFloat, baseY: CGFloat, s: CGFloat) {
    ctx.fill(Path(CGRect(x: cx - s / 2, y: baseY - s, width: s, height: s)), with: .color(Color(hex: 0x0B0B0B)))
    ctx.fill(Path(CGRect(x: cx - s / 2, y: baseY - s * 0.78, width: s, height: s * 0.09)), with: .color(Gold))
    ctx.fill(Path(CGRect(x: cx + s * 0.08, y: baseY - s * 0.5, width: s * 0.2, height: s * 0.5)), with: .color(Gold))
    ctx.fill(Path(CGRect(x: cx - s / 2, y: baseY - s, width: s, height: 1)), with: .color(Gold.opacity(0.6)))
}

/// مخيمات منى: صفوف من الخيام البيضاء بين الجبال تحت سماء ليلية
func drawMinaScene(_ ctx: GraphicsContext, size: CGSize) {
    let w = size.width
    let h = size.height

    // السماء
    ctx.fill(Path(CGRect(origin: .zero, size: size)),
             with: verticalGradient([NightGreen, DeepGreen, Color(hex: 0x0D4A38)], from: 0, to: h))

    // النجوم
    var rng = SeededRNG(seed: 7)
    for _ in 0..<70 {
        let a = 0.3 + Double.random(in: 0...0.6, using: &rng)
        let r = (0.6 + CGFloat.random(in: 0...1.8, using: &rng)) * 0.6
        let x = CGFloat.random(in: 0...w, using: &rng)
        let y = CGFloat.random(in: 0...(h * 0.5), using: &rng)
        ctx.fill(circle(x, y, r), with: .color(Color.white.opacity(a)))
    }

    drawIslamicPattern(ctx, size: size, cell: w / 5, alpha: 0.10)

    // الهلال
    let cr = w * 0.07
    let cx = w * 0.78
    let cy = h * 0.14
    ctx.fill(circle(cx, cy, cr), with: .color(Gold))
    ctx.fill(circle(cx + cr * 0.38, cy - cr * 0.1, cr * 0.85), with: .color(NightGreen))

    // جبال منى
    ctx.fill(polygon([
        CGPoint(x: 0, y: h * 0.62), CGPoint(x: w * 0.18, y: h * 0.48), CGPoint(x: w * 0.32, y: h * 0.58),
        CGPoint(x: w * 0.52, y: h * 0.44), CGPoint(x: w * 0.70, y: h * 0.57), CGPoint(x: w * 0.88, y: h * 0.46),
        CGPoint(x: w, y: h * 0.56), CGPoint(x: w, y: h), CGPoint(x: 0, y: h)
    ]), with: .color(Color(hex: 0x0A2A21)))
    ctx.fill(polygon([
        CGPoint(x: 0, y: h * 0.68), CGPoint(x: w * 0.25, y: h * 0.56), CGPoint(x: w * 0.45, y: h * 0.66),
        CGPoint(x: w * 0.65, y: h * 0.55), CGPoint(x: w * 0.85, y: h * 0.65), CGPoint(x: w, y: h * 0.60),
        CGPoint(x: w, y: h), CGPoint(x: 0, y: h)
    ]), with: .color(Color(hex: 0x071E17)))

    // صفوف الخيام
    let rows = 6
    for row in 0..<rows {
        let t = CGFloat(row) / CGFloat(rows - 1)
        let tw = w * (0.075 + 0.075 * t)
        let th = tw * 0.95
        let baseY = h * (0.70 + 0.045 * CGFloat(row)) + tw * 0.3
        let gap = tw * 1.12
        let count = Int(w / gap) + 2
        let offset: CGFloat = row % 2 == 0 ? 0 : gap / 2
        let shade = 0.82 + 0.18 * Double(t)
        let body = Color(red: 0.957 * shade, green: 0.933 * shade, blue: 0.863 * shade)
        for i in 0..<count {
            let x = -gap / 2 + offset + CGFloat(i) * gap
            ctx.fill(polygon([
                CGPoint(x: x - tw / 2, y: baseY), CGPoint(x: x + tw / 2, y: baseY),
                CGPoint(x: x + tw / 2, y: baseY - th * 0.55), CGPoint(x: x, y: baseY - th),
                CGPoint(x: x - tw / 2, y: baseY - th * 0.55)
            ]), with: .color(body))
            var seam = Path()
            seam.move(to: CGPoint(x: x, y: baseY - th))
            seam.addLine(to: CGPoint(x: x, y: baseY))
            ctx.stroke(seam, with: .color(Color.black.opacity(0.2)), lineWidth: 0.6)
            ctx.fill(Path(CGRect(x: x - tw * 0.12, y: baseY - th * 0.32, width: tw * 0.24, height: th * 0.32)),
                     with: .color(Color(hex: 0xB8860B, opacity: 0.33)))
        }
    }

    // وهج سفلي
    ctx.fill(Path(CGRect(x: 0, y: h * 0.75, width: w, height: h * 0.25)),
             with: verticalGradient([Color.clear, Color(hex: 0x021510, opacity: 0.8)], from: h * 0.75, to: h))
}

/// خلفية شاشة الحساب
struct CalcBackground: View {
    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)),
                     with: verticalGradient([NightGreen, DeepGreen, Color(hex: 0x0A3B2C)], from: 0, to: size.height))
            drawIslamicPattern(ctx, size: size, cell: size.width / 4.5, alpha: 0.09)
            drawKaaba(ctx, cx: size.width / 2, baseY: size.height - 40, s: 70)
            ctx.fill(Path(CGRect(x: 0, y: size.height * 0.8, width: size.width, height: size.height * 0.2)),
                     with: verticalGradient([Color.clear, Color.black.opacity(0.6)],
                                            from: size.height * 0.8, to: size.height))
        }
    }
}
