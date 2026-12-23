// Draws the README banner (1280x400, written at twice that), the repository's social preview card
// and the site's Open Graph picture (both 1280x640).
// Run from the repository root on a Mac: swift src/assets/make-images.swift
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let assets = URL(fileURLWithPath: #filePath).deletingLastPathComponent()

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ hex: UInt32) -> CGColor {
    let parts = [16, 8, 0].map { CGFloat((hex >> $0) & 0xff) / 255 }
    return CGColor(colorSpace: space, components: parts + [1])!
}
let white = color(0xffffff)
let green = color(0x009b49)
let purple = color(0x662482)
let orange = color(0xf7931a)

struct Layout {
    var width: CGFloat, height: CGFloat, scale: Int
    var left: CGFloat, nameSize: CGFloat, nameBaseline: CGFloat, nameOnOneLine: Bool
    var bandTop: CGFloat, textSize: CGFloat
}

func draw(_ layout: Layout, lines: [String], to file: String) throws {
    let context = CGContext(
        data: nil, width: Int(layout.width) * layout.scale, height: Int(layout.height) * layout.scale,
        bitsPerComponent: 8, bytesPerRow: 0, space: space,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.scaleBy(x: CGFloat(layout.scale), y: CGFloat(layout.scale))

    /// Draws the text with the ink of its first letter at `x` and returns where the ink ends.
    @discardableResult
    func text(_ string: String, font: String, size: CGFloat, color: CGColor, x: CGFloat, baseline: CGFloat) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName(font as CFString, size, nil),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: attributes))
        let ink = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        context.textPosition = CGPoint(x: x - ink.minX, y: layout.height - baseline)
        CTLineDraw(line, context)
        return x + ink.width
    }

    context.setFillColor(white)
    context.fill(CGRect(x: 0, y: 0, width: layout.width, height: layout.height))
    let bandHeight = layout.height - layout.bandTop
    context.setFillColor(purple)
    context.fill(CGRect(x: 0, y: 0, width: layout.width, height: bandHeight))

    let firstEnd = text("Taitoa", font: "AvenirNext-Bold", size: layout.nameSize, color: green,
                        x: layout.left, baseline: layout.nameBaseline)
    text("Kaikille ry", font: "AvenirNext-Bold", size: layout.nameSize, color: purple,
         x: layout.nameOnOneLine ? firstEnd + layout.nameSize * 0.3 : layout.left,
         baseline: layout.nameOnOneLine ? layout.nameBaseline : layout.nameBaseline + layout.nameSize)

    let lineHeight = layout.textSize * 1.35
    let blockHeight = lineHeight * CGFloat(lines.count)
    let blockTop = layout.bandTop + (bandHeight - blockHeight) / 2
    let bar = layout.textSize * 0.25
    context.setFillColor(orange)
    context.fill(CGRect(x: layout.left, y: layout.height - blockTop - blockHeight, width: bar, height: blockHeight))
    for (index, string) in lines.enumerated() {
        text(string, font: "AvenirNext-Medium", size: layout.textSize, color: white,
             x: layout.left + bar * 4, baseline: blockTop + lineHeight * CGFloat(index) + layout.textSize)
    }

    let url = assets.appendingPathComponent(file)
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { throw CocoaError(.fileWriteUnknown) }
    CGImageDestinationAddImage(destination, context.makeImage()!, nil)
    guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
    print("Wrote \(url.path)")
}

let banner = Layout(
    width: 1280, height: 400, scale: 2,
    left: 80, nameSize: 141, nameBaseline: 186, nameOnOneLine: true, bandTop: 264, textSize: 44)
let card = Layout(
    width: 1280, height: 640, scale: 1,
    left: 90, nameSize: 204, nameBaseline: 206, nameOnOneLine: false, bandTop: 474, textSize: 42)

try draw(banner, lines: ["The association's website"], to: "readme-banner.png")
try draw(card, lines: ["The association's website", "github.com/kaikille/verkkosivut"], to: "social-preview.png")
try draw(card, lines: ["Avointa lähdekoodia, yksityisyyttä suojaavaa", "tekniikkaa ja tietoteknistä osaamista"], to: "og-image.png")
