import AppKit
import CoreText
// banner.swift MODE OUT [PICTURE]   MODE: brand | battle | game
let a = CommandLine.arguments
let mode = a[1], out = a[2]
let root = "/Users/shadrachbiggs/Developer/RallyTheRealm/RallyTheRealm/Fonts/"
for f in ["Orbitron.ttf", "JetBrainsMono.ttf"] { CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: root + f) as CFURL, .process, nil) }
let W = 2256.0, H = 382.0
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.interpolationQuality = .high
func col(_ hex: UInt32, _ al: Double = 1) -> CGColor { CGColor(red: Double(hex >> 16 & 255)/255, green: Double(hex >> 8 & 255)/255, blue: Double(hex & 255)/255, alpha: al) }
let purple = col(0x1b1220), gold = col(0xffb547), orange = col(0xff7a4d)
func img(_ p: String) -> CGImage { NSImage(contentsOfFile: p)!.cgImage(forProposedRect: nil, context: nil, hints: nil)! }
func fill(_ im: CGImage, in r: CGRect, focusY: Double = 0.5) {
    let s = max(r.width / Double(im.width), r.height / Double(im.height))
    let w = Double(im.width) * s, h = Double(im.height) * s
    ctx.saveGState(); ctx.clip(to: r)
    ctx.draw(im, in: CGRect(x: r.midX - w/2, y: r.minY - (h - r.height) * (1 - focusY), width: w, height: h))
    ctx.restoreGState()
}
func linear(_ colors: [CGColor], _ locs: [CGFloat], from: CGPoint, to: CGPoint) {
    ctx.drawLinearGradient(CGGradient(colorsSpace: cs, colors: colors as CFArray, locations: locs)!, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
}
// Text drawn with a gold-to-orange gradient (top to bottom) or a flat color.
func text(_ s: String, font: String, size: Double, x: Double, baseline: Double, gradient: Bool, color: CGColor = .white, kern: Double = 0, center: Bool = false) -> Double {
    let f = CTFontCreateWithName(font as CFString, size, nil)
    let attr = NSAttributedString(string: s, attributes: [.font: f, .kern: kern, .foregroundColor: color])
    let line = CTLineCreateWithAttributedString(attr)
    let w = CTLineGetTypographicBounds(line, nil, nil, nil)
    let x0 = center ? x - w/2 : x
    if gradient {
        ctx.saveGState()
        ctx.textPosition = CGPoint(x: x0, y: baseline)
        ctx.setTextDrawingMode(.clip)
        CTLineDraw(line, ctx)
        linear([gold, orange], [0, 1], from: CGPoint(x: 0, y: baseline + size * 0.75), to: CGPoint(x: 0, y: baseline))
        ctx.restoreGState()
    } else {
        ctx.textPosition = CGPoint(x: x0, y: baseline); CTLineDraw(line, ctx)
    }
    return w
}
func shadow(_ on: Bool) { if on { ctx.setShadow(offset: CGSize(width: 0, height: -3), blur: 14, color: col(0, 0.85)) } else { ctx.setShadow(offset: .zero, blur: 0, color: nil) } }
let logo = img("/Users/shadrachbiggs/Developer/FunstonGamesSite/brand/official/funston_games_logo_no_background_1024.png")
let full = CGRect(x: 0, y: 0, width: W, height: H)
// Lockup: gamepad mark, then FUNSTON GAMES and the tagline, centered as a group at cx.
func lockup(cx: Double, cy: Double, scale: Double = 1, shadowed: Bool) {
    let m = 210 * scale, ts = 92 * scale, tag = 34 * scale
    let fT = CTFontCreateWithName("Orbitron-Black" as CFString, ts, nil)
    let tw = CTLineGetTypographicBounds(CTLineCreateWithAttributedString(NSAttributedString(string: "FUNSTON GAMES", attributes: [.font: fT, .kern: ts * 0.06])), nil, nil, nil)
    let gap = 34 * scale, total = m + gap + tw, x0 = cx - total / 2
    shadow(shadowed)
    ctx.draw(logo, in: CGRect(x: x0, y: cy - m/2, width: m, height: m))
    _ = text("FUNSTON GAMES", font: "Orbitron-Black", size: ts, x: x0 + m + gap, baseline: cy + 4 * scale, gradient: true, kern: ts * 0.06)
    _ = text("for the love of the game", font: "JetBrainsMono-Regular", size: tag, x: x0 + m + gap + 4, baseline: cy - 58 * scale, gradient: false, color: col(0xffffff, 0.92))
    shadow(false)
}
switch mode {
case "brand":
    ctx.setFillColor(purple); ctx.fill(full)
    // Painted strip fading in at both ends, the brand in the middle.
    let pic = img(a[3])
    fill(pic, in: full, focusY: 0.55)
    linear([col(0x1b1220, 0.55), col(0x1b1220, 0.97), col(0x1b1220, 0.97), col(0x1b1220, 0.55)], [0, 0.3, 0.7, 1], from: .zero, to: CGPoint(x: W, y: 0))
    lockup(cx: W * 0.55, cy: H * 0.52, shadowed: false)
case "battle":
    fill(img(a[3]), in: full, focusY: Double(a.count > 4 ? a[4] : "0.5")!)
    let g = CGGradient(colorsSpace: cs, colors: [col(0x1b1220, 0.93), col(0x1b1220, 0.75), col(0x1b1220, 0)] as CFArray, locations: [0, 0.55, 1])!
    let c = CGPoint(x: W * 0.55, y: H * 0.5)
    ctx.saveGState(); ctx.scaleBy(x: 2.6, y: 1); ctx.drawRadialGradient(g, startCenter: CGPoint(x: c.x/2.6, y: c.y), startRadius: 0, endCenter: CGPoint(x: c.x/2.6, y: c.y), endRadius: H * 1.15, options: [.drawsBeforeStartLocation]); ctx.restoreGState()
    lockup(cx: W * 0.55, cy: H * 0.52, shadowed: true)
case "game":
    // Purple left, painting on the right, game launch message.
    ctx.setFillColor(purple); ctx.fill(full)
    let r = CGRect(x: W * 0.56, y: 0, width: W * 0.44, height: H)
    fill(img(a[3]), in: r, focusY: 0.5)
    linear([purple, col(0x1b1220, 0)], [0, 1], from: CGPoint(x: W * 0.56, y: 0), to: CGPoint(x: W * 0.72, y: 0))
    let m = 150.0
    ctx.draw(logo, in: CGRect(x: W * 0.235, y: H/2 - 10, width: m * 0.62, height: m * 0.62))
    _ = text("FUNSTON GAMES", font: "Orbitron-Black", size: 40, x: W * 0.235 + m * 0.62 + 18, baseline: H/2 + 22, gradient: true, kern: 2.4)
    _ = text("Rally the Realm", font: "Orbitron-Black", size: 78, x: W * 0.235, baseline: H/2 - 92, gradient: false, color: .white)
    _ = text("Out now on iPhone and iPad", font: "JetBrainsMono-Regular", size: 32, x: W * 0.235 + 2, baseline: H/2 - 148, gradient: false, color: col(0xffb547))
default: fatalError()
}
let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
