// Draws the repository's social preview card and the site's Open Graph picture (both 1280x640).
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
    var width: CGFloat, height: CGFloat
    var left: CGFloat, nameSize: CGFloat, nameBaseline: CGFloat
    var bandTop: CGFloat, textSize: CGFloat
}

func draw(_ layout: Layout, lines: [String], to file: String) throws {
    let context = CGContext(
        data: nil, width: Int(layout.width), height: Int(layout.height),
        bitsPerComponent: 8, bytesPerRow: 0, space: space,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

    /// Draws the text with the ink of its first letter at `x`.
    func text(_ string: String, font: String, size: CGFloat, color: CGColor, x: CGFloat, baseline: CGFloat) {
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): CTFontCreateWithName(font as CFString, size, nil),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: attributes))
        let ink = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        context.textPosition = CGPoint(x: x - ink.minX, y: layout.height - baseline)
        CTLineDraw(line, context)
    }

    context.setFillColor(white)
    context.fill(CGRect(x: 0, y: 0, width: layout.width, height: layout.height))
    let bandHeight = layout.height - layout.bandTop
    context.setFillColor(purple)
    context.fill(CGRect(x: 0, y: 0, width: layout.width, height: bandHeight))

    text("Taitoa", font: "AvenirNext-Bold", size: layout.nameSize, color: green,
         x: layout.left, baseline: layout.nameBaseline)
    text("Kaikille ry", font: "AvenirNext-Bold", size: layout.nameSize, color: purple,
         x: layout.left, baseline: layout.nameBaseline + layout.nameSize)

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

let card = Layout(
    width: 1280, height: 640,
    left: 90, nameSize: 204, nameBaseline: 206, bandTop: 474, textSize: 42)

try draw(card, lines: ["The association's website", "github.com/kaikille/verkkosivut"], to: "social-preview.png")
try draw(card, lines: ["Avointa lähdekoodia, yksityisyyttä suojaavaa", "tekniikkaa ja tietoteknistä osaamista"], to: "og-image.png")
